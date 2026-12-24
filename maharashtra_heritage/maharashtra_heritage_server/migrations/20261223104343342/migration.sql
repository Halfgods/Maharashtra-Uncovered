BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "story_cache" (
    "id" bigserial PRIMARY KEY,
    "siteId" bigint NOT NULL,
    "lang" text NOT NULL,
    "audioUrl" text NOT NULL,
    "text" text,
    "engine" text,
    "createdAt" timestamp without time zone NOT NULL
);


--
-- MIGRATION VERSION FOR maharashtra_heritage
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('maharashtra_heritage', '20261223104343342', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261223104343342', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
