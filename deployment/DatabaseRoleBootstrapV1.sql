BEGIN;

DO $PoSg$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = 'posg_app') THEN
        CREATE ROLE posg_app NOLOGIN;
    END IF;
EXCEPTION
    WHEN unique_violation OR duplicate_object THEN
        NULL;
END $PoSg$;

COMMIT;