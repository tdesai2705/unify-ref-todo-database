-- V2: Add due_date column for feature flag FEATURE_DUE_DATE
ALTER TABLE todos ADD COLUMN IF NOT EXISTS due_date DATE;
