-- =====================================================================
-- STEP 1: CREATE THE DATABASE AND USER
-- =====================================================================
-- IMPORTANT: Run this script ONLY while connected to the 'postgres' database.

CREATE USER doccanvas_user WITH PASSWORD 'admin@123';

CREATE DATABASE doccanvas;

GRANT ALL PRIVILEGES ON DATABASE doccanvas TO doccanvas_user;

-- STOP HERE! Do not run anything else in this window.
-- Proceed to Step 2 in the next script.
