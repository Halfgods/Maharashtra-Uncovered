// Heritage 3D generation sidecar — official OpenCode TypeScript client
// (@opencode/client). Uses the local background OpenCode service via
// Service.ensure() + Service.headers() (the CLI-free, auth-handled path),
// creates a session in the project directory, prompts the agent, and waits
// until the session goes idle. The agent itself (with Sculta MCP tools)
// builds the GLB and runs scripts/finish_generation.py.
//
// Run:  node sidecar/opencode-sidecar.mjs     (after: cd sidecar && npm install)
// Listens on 127.0.0.1:4097 (SIDECAR_PORT override). Localhost only — do not
// expose this server publicly; the FastAPI app talks to it directly.
import http from "node:http";
import { OpenCode } from "@opencode/client";
import { Service } from "@opencode/client/service";

const PORT = Number(process.env.SIDECAR_PORT || 4097);

const endpoint = await Service.ensure();
const client = OpenCode.make({
  baseUrl: endpoint.url,
  headers: Service.headers(endpoint),
});
console.log(`[sidecar] opencode service: ${endpoint.url}`);

function send(res, code, obj) {
  res.writeHead(code, { "Content-Type": "application/json" });
  res.end(JSON.stringify(obj));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    req.on("data", (c) => chunks.push(c));
    req.on("end", () => {
      try { resolve(JSON.parse(Buffer.concat(chunks).toString() || "{}")); }
      catch (e) { reject(e); }
    });
    req.on("error", reject);
  });
}

const server = http.createServer(async (req, res) => {
  try {
    if (req.method === "GET" && req.url === "/health") {
      const info = await client.server.info();
      return send(res, 200, { ok: true, service: endpoint.url, version: info.version });
    }
    if (req.method === "POST" && req.url === "/generate") {
      const { title, directory, prompt } = await readBody(req);
      if (!prompt || !directory) {
        return send(res, 400, { ok: false, error: "prompt and directory are required" });
      }
      const session = await client.session.create({
        title: title || "heritage-3d-generation",
        location: { directory },
      });
      await client.session.prompt({ sessionID: session.id, text: prompt });
      await client.experimental.session.wait({ sessionID: session.id });
      return send(res, 200, { ok: true, session_id: session.id });
    }
    return send(res, 404, { ok: false, error: "not found" });
  } catch (e) {
    return send(res, 500, { ok: false, error: String(e?.message || e) });
  }
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`[sidecar] listening on http://127.0.0.1:${PORT}`);
});
