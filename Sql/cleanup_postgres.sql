-- Run this script while connected to the 'postgres' database
-- to clean up the tables that were accidentally created there.

DROP TABLE IF EXISTS generated_pdfs CASCADE;
DROP TABLE IF EXISTS template_designs CASCADE;
DROP TABLE IF EXISTS templates CASCADE;
DROP TABLE IF EXISTS standardized_templates CASCADE;
DROP TABLE IF EXISTS users CASCADE;
