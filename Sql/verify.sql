-- Detailed Verification Script for the 'doccanvas' database and schema

-- 1. Verify the 'doccanvas' schema exists
SELECT schema_name 
FROM information_schema.schemata 
WHERE schema_name = 'doccanvas';

-- 2. Verify all tables were created in the 'doccanvas' schema
SELECT table_schema, table_name 
FROM information_schema.tables 
WHERE table_schema = 'doccanvas' 
ORDER BY table_name;

-- 3. Verify columns and data types for each table
SELECT table_name, column_name, data_type, is_nullable, column_default
FROM information_schema.columns 
WHERE table_schema = 'doccanvas'
ORDER BY table_name, ordinal_position;

-- 4. Verify Foreign Key Relationships
SELECT
    tc.table_name AS table_name, 
    kcu.column_name AS foreign_key_column, 
    ccu.table_name AS references_table,
    ccu.column_name AS references_column 
FROM 
    information_schema.table_constraints AS tc 
    JOIN information_schema.key_column_usage AS kcu
      ON tc.constraint_name = kcu.constraint_name
      AND tc.table_schema = kcu.table_schema
    JOIN information_schema.constraint_column_usage AS ccu
      ON ccu.constraint_name = tc.constraint_name
      AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY' AND tc.table_schema = 'doccanvas';

-- 5. Check if the default user was inserted successfully
SELECT id, email, created_at FROM doccanvas.users;
