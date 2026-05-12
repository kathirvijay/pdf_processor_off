-- =====================================================================
-- COMPLETE CLEANUP SCRIPT
-- =====================================================================
-- IMPORTANT: Run this script while connected to the default 'postgres' database.
-- WARNING: This will completely delete the database, schema, tables, users, and all data!

-- 1. Drop the accidental schema (if it was created in the current database by mistake)
DROP SCHEMA IF EXISTS doccanvas CASCADE;

-- 2. Drop the accidental tables (if they were created in the 'public' schema by mistake)
DROP TABLE IF EXISTS generated_pdfs CASCADE;
DROP TABLE IF EXISTS template_designs CASCADE;
DROP TABLE IF EXISTS templates CASCADE;
DROP TABLE IF EXISTS standardized_templates CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 3. Force disconnect any active connections to the 'doccanvas' database
-- (PostgreSQL will not let you drop a database if someone, like your backend, is connected to it)
SELECT pg_terminate_backend(pid) 
FROM pg_stat_activity 
WHERE datname = 'doccanvas' AND pid <> pg_backend_pid();

-- 4. Drop the entire doccanvas database
DROP DATABASE IF EXISTS doccanvas;

-- 5. Drop the database user/role
-- (We must remove their ownership of any objects first before dropping them)
DO $$ 
BEGIN
  IF EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'doccanvas_user') THEN
    REASSIGN OWNED BY doccanvas_user TO postgres;
    DROP OWNED BY doccanvas_user;
    DROP ROLE doccanvas_user;
  END IF;
END
$$;
