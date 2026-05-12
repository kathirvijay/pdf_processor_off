-- =====================================================================
-- STEP 2: CREATE SCHEMA AND TABLES
-- =====================================================================
-- IMPORTANT: You MUST right-click the 'doccanvas' database and open a 
-- NEW Query Tool there before running this script!

-- 1. Create Schema and Set Search Path
CREATE SCHEMA IF NOT EXISTS doccanvas;

-- Ensure the user defaults to using this schema
ALTER USER doccanvas_user SET search_path TO doccanvas, public;

-- Grant permissions on the schema so the user can access it
GRANT ALL ON SCHEMA doccanvas TO doccanvas_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA doccanvas TO doccanvas_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA doccanvas GRANT ALL ON TABLES TO doccanvas_user;

-- 2. Enable UUID extension inside the doccanvas schema
CREATE EXTENSION IF NOT EXISTS "uuid-ossp" SCHEMA doccanvas;

-- 3. Create Users table
CREATE TABLE IF NOT EXISTS doccanvas.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Create Standardized Templates table
CREATE TABLE IF NOT EXISTS doccanvas.standardized_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE,
    description TEXT,
    key_value_pairs JSONB NOT NULL DEFAULT '[]',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 5. Create Template Designs table
CREATE TABLE IF NOT EXISTS doccanvas.template_designs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    user_id UUID NOT NULL REFERENCES doccanvas.users(id) ON DELETE CASCADE,
    standardized_template_id UUID REFERENCES doccanvas.standardized_templates(id) ON DELETE SET NULL,
    design JSONB NOT NULL DEFAULT '{"pages": [{"boxes": []}]}',
    settings JSONB DEFAULT '{"pageSize": "A4", "orientation": "portrait"}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 6. Create Templates table
CREATE TABLE IF NOT EXISTS doccanvas.templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    document_name VARCHAR(255),
    description TEXT,
    user_id UUID NOT NULL REFERENCES doccanvas.users(id) ON DELETE CASCADE,
    is_public BOOLEAN DEFAULT false,
    category VARCHAR(255),
    standardized_template_id UUID REFERENCES doccanvas.standardized_templates(id) ON DELETE SET NULL,
    settings JSONB NOT NULL DEFAULT '{"orientation": "portrait", "pageSize": "A4", "margins": {"top": 20, "bottom": 20, "left": 20, "right": 20}, "title": ""}',
    pages JSONB NOT NULL DEFAULT '[]',
    template_key_value JSONB,
    version VARCHAR(50) DEFAULT '1.0',
    parent_template_id UUID REFERENCES doccanvas.templates(id) ON DELETE SET NULL,
    is_active BOOLEAN DEFAULT true,
    version_notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 7. Create Generated PDFs table
CREATE TABLE IF NOT EXISTS doccanvas.generated_pdfs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    template_id UUID NOT NULL REFERENCES doccanvas.templates(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES doccanvas.users(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_path TEXT NOT NULL,
    file_size BIGINT,
    data_used JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 8. Insert a default user for testing (Optional)
INSERT INTO doccanvas.users (id, email) VALUES ('00000000-0000-0000-0000-000000000001', 'system@doccanvas.local') ON CONFLICT DO NOTHING;
