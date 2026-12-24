-- SIT on Supabase: a no-op anywhere else.
--
-- Supabase publishes the public schema through its Data API (PostgREST), and
-- gives the roles that API uses, anon and authenticated, every privilege on
-- each table created in public. The anon key that goes with them is public by
-- design. Without this migration anyone holding it could read and change every
-- table here, users and their password hashes included. This app never uses
-- the Data API: the server connects as the tables' owner.
--
-- So, only where those roles exist (Supabase):
--   1. take every privilege on public's tables, sequences and functions away
--      from anon and authenticated, now and for anything created later;
--   2. switch on row level security on every table, with no policies, so
--      those roles would see nothing even if a grant came back. The tables'
--      owner, which the server connects as, isn't affected. Not on
--      flyway_schema_history: Flyway holds a lock on it while this runs, and
--      enabling RLS needs an exclusive one, so the start would hang forever
--      (seen in the rehearsal on 25 Dec 2026). Step 1 covers it.
-- On Railway, locally and in tests the roles don't exist and nothing happens.

DO $$
DECLARE
    t record;
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon')
       AND EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN

        REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
        REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;
        REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public FROM anon, authenticated;

        ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES FROM anon, authenticated;
        ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;
        ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON FUNCTIONS FROM anon, authenticated;

        FOR t IN SELECT tablename FROM pg_tables
                 WHERE schemaname = 'public' AND tablename <> 'flyway_schema_history' LOOP
            EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t.tablename);
        END LOOP;
    END IF;
END
$$;
