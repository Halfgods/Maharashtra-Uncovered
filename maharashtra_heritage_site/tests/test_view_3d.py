import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

from fastapi import FastAPI
from fastapi.testclient import TestClient

from main.app import routes


class View3DTest(unittest.TestCase):
    def setUp(self):
        app = FastAPI()
        app.include_router(routes.router)
        self.client = self.enterContext(TestClient(app))
        self.site = {"id": "1234567890abcdef12345678", "name_of_heritage_site": "Test Fort"}
        self.query = f"?id={self.site['id']}"
        self.enterContext(patch.object(routes, "resolve_site", return_value=self.site))
        self.trigger = self.enterContext(patch.object(routes, "trigger_generation"))
        folder = Path(self.enterContext(TemporaryDirectory()))
        self.enterContext(patch.object(routes.settings, "generated_dir", folder / "stories"))
        self.model = folder / "models" / "test-fort.glb"
        self.model.parent.mkdir()

    def socket_result(self):
        with self.client.websocket_connect("/view-3d/ws" + self.query) as socket:
            return socket.receive_json()

    def test_saved_file_is_only_a_fallback_for_the_cloudinary_url(self):
        self.site["generated_3d_model"] = "https://res.cloudinary.com/example/test.glb"
        self.model.write_bytes(b"glTF-test")
        info = self.client.get("/view-3d" + self.query).json()
        self.assertEqual(info, self.socket_result())
        self.assertEqual(info["url"], self.site["generated_3d_model"])
        file = self.client.get("/" + info["fallback_url"])
        self.assertEqual(file.headers["content-type"], "model/gltf-binary")
        self.assertEqual(file.content, self.model.read_bytes())
        self.trigger.assert_not_called()

    def test_cached_request_never_starts_generation_or_serves_unfinished_files(self):
        url = "/view-3d" + self.query + "&cached=true"
        self.model.write_bytes(b"unfinished")
        self.assertEqual(self.client.get(url).status_code, 404)
        self.site["generated_3d_model"] = "https://example.org/old.glb"
        self.model.unlink()
        self.assertNotIn("fallback_url", self.socket_result())
        self.assertEqual(self.client.get(url).status_code, 404)
        self.trigger.assert_not_called()

    def test_sketchfab_keeps_priority(self):
        self.site["generated_3d_model"] = "https://example.org/old.glb"
        self.site["3d_model"] = "https://sketchfab.com/models/" + "a" * 32
        info = self.socket_result()
        self.assertEqual(info["model_type"], "sketchfab")
        self.assertEqual(info["embed_url"], self.site["3d_model"] + "/embed")
        self.assertEqual(info, self.client.get("/view-3d" + self.query).json())
        self.trigger.assert_not_called()

    def test_worker_offline_has_a_terminal_status_in_both_transports(self):
        with patch.object(routes, "opencode_available", return_value=False):
            response = self.client.get("/view-3d" + self.query)
            self.assertEqual(response.status_code, 503)
            self.assertEqual(response.json()["model_type"], "unavailable")
            self.assertEqual(self.socket_result(), response.json())
            self.trigger.assert_not_called()

    def test_http_reuses_job_started_over_websocket(self):
        self.trigger.return_value = "one-job"
        running = {"id": "one-job", "status": "generating"}
        with patch.object(routes, "opencode_available", return_value=True), \
             patch.object(routes, "latest_job", side_effect=[None, running]):
            initial = self.socket_result()
            response = self.client.get("/view-3d" + self.query)
        self.assertEqual(response.status_code, 202)
        self.assertEqual(initial["model_type"], "generating")
        self.assertEqual(initial["job_id"], response.json()["job_id"])
        self.trigger.assert_called_once_with(self.site)

    def test_failed_job_observes_utc_cooldown_and_keeps_worker_details_private(self):
        # Mongo returns aware-UTC writes back as naive datetimes; those must
        # still be read as UTC, not laptop-local IST.
        job = {"id": "failed-job", "status": "failed", "error": "/private/worker secret",
               "updated_at": datetime.now(timezone.utc).replace(tzinfo=None)}
        self.trigger.return_value = "new-job"
        with (
            patch.object(routes, "opencode_available", return_value=True),
            patch.object(routes, "latest_job", return_value=job),
        ):
            result = self.socket_result()
            self.assertEqual(result["model_type"], "failed")
            self.assertNotIn("/private/worker", result["detail"])
            response = self.client.get("/view-3d" + self.query)
            self.assertEqual(response.status_code, 503)
            self.assertEqual(result, response.json())
            self.trigger.assert_not_called()
            job["updated_at"] -= timedelta(minutes=3)
            retry = self.client.get("/view-3d" + self.query)
            self.assertEqual(retry.status_code, 202)
            self.assertEqual(retry.json()["job_id"], "new-job")
            self.trigger.assert_called_once_with(self.site)

    def test_done_job_that_raced_the_first_lookup_returns_the_ready_model(self):
        ready_site = {**self.site, "generated_3d_model": "https://example.org/done.glb"}
        done = {"id": "done-job", "status": "done"}
        with (
            patch.object(routes, "opencode_available", return_value=True),
            patch.object(routes, "latest_job", return_value=done),
            patch.object(routes, "resolve_site", side_effect=[self.site, ready_site]),
        ):
            result = self.socket_result()
        self.assertEqual(result["model_type"], "glb")
        self.assertEqual(result["url"], ready_site["generated_3d_model"])
        self.trigger.assert_not_called()
