-- Link template to a standardized format for validation (only allowed keys).
ALTER TABLE doccanvas.templates ADD COLUMN IF NOT EXISTS standardized_template_id UUID REFERENCES doccanvas.standardized_templates(id);
