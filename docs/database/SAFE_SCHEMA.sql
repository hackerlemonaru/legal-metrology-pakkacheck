-- Legal Metrology Packaging Auditor — Supabase Schema
-- WORKS ON FRESH DATABASE AND EXISTING DATABASE
-- Paste into Supabase SQL Editor and Run

-- ===== STEP 1: Drop everything safely (won't error if tables don't exist) =====
DO $$ BEGIN
  DROP TABLE IF EXISTS notifications CASCADE;
  DROP TABLE IF EXISTS audit_check_results CASCADE;
  DROP TABLE IF EXISTS audit_evidence_photos CASCADE;
  DROP TABLE IF EXISTS audits CASCADE;
  DROP TABLE IF EXISTS inspection_tasks CASCADE;
  DROP TABLE IF EXISTS products CASCADE;
  DROP TABLE IF EXISTS profiles CASCADE;
EXCEPTION WHEN undefined_table THEN
  NULL; -- Table doesn't exist yet, that's fine
END $$;

-- ===== STEP 2: Create tables =====

CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  official_email TEXT UNIQUE NOT NULL,
  mobile TEXT,
  employee_id TEXT UNIQUE,
  role TEXT NOT NULL DEFAULT 'INSPECTOR' CHECK (role IN ('CONTROLLER','ASSISTANT_CONTROLLER','INSPECTOR')),
  state TEXT DEFAULT 'Delhi',
  district TEXT DEFAULT 'New Delhi',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  gtin TEXT UNIQUE,
  product_name TEXT NOT NULL,
  generic_name TEXT,
  sku TEXT,
  category TEXT DEFAULT 'Retail FMCG',
  declared_net_quantity_value NUMERIC DEFAULT 1.0,
  declared_net_quantity_unit TEXT DEFAULT 'kg',
  nominal_pdp_area_cm2 NUMERIC DEFAULT 180.0,
  mrp_inr NUMERIC DEFAULT 0,
  manufacturer_name TEXT,
  manufacturer_address TEXT,
  pin_code TEXT,
  country_of_origin TEXT DEFAULT 'India',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS inspection_tasks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  task_number TEXT UNIQUE,
  product_name TEXT NOT NULL,
  gtin TEXT,
  assigned_to_id UUID,
  assigned_to_name TEXT,
  location_name TEXT,
  location_address TEXT,
  district TEXT DEFAULT 'New Delhi',
  state TEXT DEFAULT 'Delhi',
  priority TEXT DEFAULT 'ROUTINE',
  due_date DATE,
  status TEXT DEFAULT 'PENDING',
  task_type TEXT DEFAULT 'ROUTINE_COMPLIANCE',
  notes TEXT,
  created_by TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  audit_number TEXT UNIQUE NOT NULL,
  task_id UUID,
  inspector_id TEXT,
  created_from TEXT DEFAULT 'ASSIGNED_TASK',
  status TEXT DEFAULT 'DRAFT',
  overall_verdict TEXT,
  product_id UUID,
  gtin TEXT,
  product_name TEXT,
  generic_name TEXT,
  lat DOUBLE PRECISION,
  lon DOUBLE PRECISION,
  location_accuracy DOUBLE PRECISION,
  pdp_area_cm2 NUMERIC,
  pdp_source TEXT,
  coin_major_axis_px NUMERIC,
  coin_scale_mm_per_px NUMERIC,
  coin_ring_ratio NUMERIC,
  coin_confidence NUMERIC,
  declared_quantity_str TEXT,
  observed_quantity_str TEXT,
  mpe_str TEXT,
  quantity_deviation_str TEXT,
  quantity_verdict TEXT,
  rule18_listing_price NUMERIC,
  rule18_pack_mrp NUMERIC,
  passed_checks_count INTEGER DEFAULT 0,
  failed_checks_count INTEGER DEFAULT 0,
  warning_checks_count INTEGER DEFAULT 0,
  review_checks_count INTEGER DEFAULT 0,
  undetected_checks_count INTEGER DEFAULT 0,
  not_applicable_checks_count INTEGER DEFAULT 0,
  not_measured_checks_count INTEGER DEFAULT 0,
  indicative_compounding_band TEXT,
  photo_front_sha256 TEXT,
  photo_back_sha256 TEXT,
  evidence_photo_urls TEXT[],
  evidence_locked_at TIMESTAMPTZ,
  device_info TEXT,
  model_version TEXT,
  rule_config_version TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audit_evidence_photos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  audit_id UUID NOT NULL,
  photo_type TEXT DEFAULT 'ADDITIONAL',
  photo_url TEXT,
  sha256_hash TEXT,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audit_check_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  audit_id UUID NOT NULL,
  section_number INTEGER,
  section_title TEXT,
  check_id TEXT,
  check_name TEXT,
  rule_reference TEXT,
  status TEXT,
  observed_value TEXT,
  required_value TEXT,
  measured_px NUMERIC,
  measured_mm NUMERIC,
  uncertainty_mm NUMERIC DEFAULT 0.3,
  why_explanation TEXT,
  source TEXT,
  confidence NUMERIC,
  is_violation BOOLEAN DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  title TEXT,
  message TEXT,
  type TEXT DEFAULT 'INFO',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ===== STEP 3: Enable RLS =====
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE inspection_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE audits ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_evidence_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_check_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- ===== STEP 4: Policies (drop existing first, then create) =====
DO $$ BEGIN
  DROP POLICY IF EXISTS "sel_profiles" ON profiles;
  DROP POLICY IF EXISTS "ins_profiles" ON profiles;
  DROP POLICY IF EXISTS "upd_profiles" ON profiles;
EXCEPTION WHEN undefined_table THEN NULL; END $$;

CREATE POLICY "sel_profiles" ON profiles FOR SELECT USING (true);
CREATE POLICY "ins_profiles" ON profiles FOR INSERT WITH CHECK (true);
CREATE POLICY "upd_profiles" ON profiles FOR UPDATE USING (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_products" ON products;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_products" ON products FOR ALL USING (true) WITH CHECK (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_tasks" ON inspection_tasks;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_tasks" ON inspection_tasks FOR ALL USING (true) WITH CHECK (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_audits" ON audits;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_audits" ON audits FOR ALL USING (true) WITH CHECK (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_evidence" ON audit_evidence_photos;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_evidence" ON audit_evidence_photos FOR ALL USING (true) WITH CHECK (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_checks" ON audit_check_results;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_checks" ON audit_check_results FOR ALL USING (true) WITH CHECK (true);

DO $$ BEGIN
  DROP POLICY IF EXISTS "all_notifications" ON notifications;
EXCEPTION WHEN undefined_table THEN NULL; END $$;
CREATE POLICY "all_notifications" ON notifications FOR ALL USING (true) WITH CHECK (true);

-- ===== STEP 5: Immutability trigger =====
DROP TRIGGER IF EXISTS trg_block_locked_audit_delete ON audits;
DROP FUNCTION IF EXISTS block_locked_audit_delete();

CREATE OR REPLACE FUNCTION block_locked_audit_delete() RETURNS TRIGGER AS $$
BEGIN
  IF OLD.status = 'LOCKED' THEN
    RAISE EXCEPTION 'Cannot delete a LOCKED audit. Evidence is immutable.';
  END IF;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_block_locked_audit_delete
  BEFORE DELETE ON audits
  FOR EACH ROW EXECUTE FUNCTION block_locked_audit_delete();

-- ===== DONE =====
