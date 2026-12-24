BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "contribution" (
    "id" bigserial PRIMARY KEY,
    "siteId" bigint NOT NULL,
    "siteName" text NOT NULL,
    "type" text NOT NULL,
    "mediaUrl" text NOT NULL,
    "mediaPublicId" text,
    "text" text NOT NULL,
    "contributorName" text NOT NULL,
    "contributorEmail" text NOT NULL,
    "status" text NOT NULL,
    "checksJson" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "generation_job" (
    "id" bigserial PRIMARY KEY,
    "siteId" bigint NOT NULL,
    "status" text NOT NULL,
    "error" text,
    "resultUrl" text,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "heritage_site" (
    "id" bigserial PRIMARY KEY,
    "mongoId" text,
    "name" text NOT NULL,
    "lat" double precision NOT NULL,
    "lon" double precision NOT NULL,
    "category" text NOT NULL,
    "imageUrl" text,
    "ytVideo" text,
    "pastImg" text,
    "sketchfabModel" text,
    "generated3dModel" text
);

-- Indexes
CREATE UNIQUE INDEX "heritage_site_name_idx" ON "heritage_site" USING btree ("name");
CREATE UNIQUE INDEX "heritage_site_mongo_id_idx" ON "heritage_site" USING btree ("mongoId");


--
-- MIGRATION VERSION FOR maharashtra_heritage
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('maharashtra_heritage', '20261223104047709', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261223104047709', "timestamp" = now();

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
