-- DigitalSlate Least-Privilege Database Role Setup
-- Run as a PostgreSQL admin role AFTER running migrations.
-- Replace <STRONG_RANDOM_PASSWORD> with a secret stored only in ENV / Rails credentials.
--
-- Usage:
--   psql -v app_password="'<STRONG_RANDOM_PASSWORD>'" -d digital_slate_studio_production -f db/setup_roles.sql

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'digitalslate_app') THEN
    CREATE ROLE digitalslate_app WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION;
  END IF;
END
$$;

-- Allow connection to the database (run per database: dev, test, production)
-- ALTER ROLE digitalslate_app WITH PASSWORD '<STRONG_RANDOM_PASSWORD>';
-- GRANT CONNECT ON DATABASE digital_slate_studio_production TO digitalslate_app;

-- Least-privilege runtime permissions: SELECT, INSERT, UPDATE, DELETE only (no DDL / TRUNCATE / DROP)
GRANT USAGE ON SCHEMA public TO digitalslate_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO digitalslate_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO digitalslate_app;

-- Ensure future additive migrations automatically grant least-privilege DML access
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO digitalslate_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO digitalslate_app;
