-- Run this script while connected to the 'postgres' database
-- It will safely remove the accidentally created 'doccanvas' schema and all tables inside it.

DROP SCHEMA IF EXISTS doccanvas CASCADE;
