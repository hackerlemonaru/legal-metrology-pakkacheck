-- =============================================================================
-- SIH26034: Legal Metrology Packaging Auditor Database Schema
-- Version: 7.0 (Audited & Corrected 2026 Edition)
-- =============================================================================

-- Enable PostGIS and UUID extension if available
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. PROFILES TABLE (RBAC: CONTROLLER, ASSISTANT_CONTROLLER, INSPECTOR)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    official_email TEXT NOT NULL,
    mobile TEXT NOT NULL,
    employee_id TEXT NOT NULL,
    state TEXT NOT NULL,
    district TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'INSPECTOR' CHECK (role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER', 'INSPECTOR')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. PRODUCTS REGISTRY (Reference products with legal specifications)
CREATE TABLE IF NOT EXISTS public.products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gtin TEXT UNIQUE NOT NULL,
    product_name TEXT NOT NULL,
    generic_name TEXT NOT NULL,
    sku TEXT NOT NULL,
    category TEXT NOT NULL,
    declared_net_quantity_value NUMERIC NOT NULL,
    declared_net_quantity_unit TEXT NOT NULL,
    nominal_pdp_area_cm2 NUMERIC NOT NULL,
    mrp_inr NUMERIC NOT NULL,
    manufacturer_name TEXT NOT NULL,
    manufacturer_address TEXT NOT NULL,
    pin_code TEXT NOT NULL,
    is_imported BOOLEAN NOT NULL DEFAULT FALSE,
    country_of_origin TEXT,
    has_previous_violations BOOLEAN NOT NULL DEFAULT FALSE,
    previous_violation_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. INSPECTION TASKS (Assigned work for inspectors)
CREATE TABLE IF NOT EXISTS public.inspection_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    task_number TEXT UNIQUE NOT NULL,
    product_id UUID REFERENCES public.products(id) ON DELETE RESTRICT,
    assigned_to UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    location_name TEXT NOT NULL,
    location_address TEXT NOT NULL,
    district TEXT NOT NULL,
    state TEXT NOT NULL,
    priority TEXT NOT NULL DEFAULT 'ROUTINE' CHECK (priority IN ('LOW', 'ROUTINE', 'HIGH', 'URGENT')),
    due_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    assigned_by TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. AUDITS TABLE (Central immutable audit records)
CREATE TABLE IF NOT EXISTS public.audits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    audit_number TEXT UNIQUE NOT NULL,
    task_id UUID REFERENCES public.inspection_tasks(id) ON DELETE SET NULL,
    inspector_id UUID REFERENCES public.profiles(id) ON DELETE RESTRICT NOT NULL,
    created_from TEXT NOT NULL CHECK (created_from IN ('ASSIGNED_TASK', 'UNSCHEDULED_CHECK', 'IMAGE_UPLOAD', 'LISTING_URL', 'LABEL_FILE')),
    status TEXT NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'IN_PROGRESS', 'COMPLETED', 'LOCKED')),
    overall_verdict TEXT CHECK (overall_verdict IN ('COMPLIANT', 'NON_COMPLIANT', 'REVIEW_REQUIRED', 'CANNOT_MEASURE')),
    
    -- Product details
    product_id UUID REFERENCES public.products(id) ON DELETE SET NULL,
    gtin TEXT,
    product_name TEXT,
    generic_name TEXT,
    
    -- Location & Calibration
    lat DOUBLE PRECISION,
    lon DOUBLE PRECISION,
    location_accuracy NUMERIC,
    pdp_area_cm2 NUMERIC,
    pdp_source TEXT,
    coin_major_axis_px NUMERIC,
    coin_scale_mm_per_px NUMERIC,
    coin_ring_ratio NUMERIC,
    coin_confidence NUMERIC,
    
    -- Quantity Checks
    declared_quantity_str TEXT,
    observed_quantity_str TEXT,
    mpe_str TEXT,
    quantity_deviation_str TEXT,
    quantity_verdict TEXT,
    
    -- Price Discipline
    rule18_listing_price NUMERIC,
    rule18_pack_mrp NUMERIC,
    
    -- Statistical summaries
    passed_checks_count INT NOT NULL DEFAULT 0,
    failed_checks_count INT NOT NULL DEFAULT 0,
    warning_checks_count INT NOT NULL DEFAULT 0,
    review_checks_count INT NOT NULL DEFAULT 0,
    undetected_checks_count INT NOT NULL DEFAULT 0,
    not_applicable_checks_count INT NOT NULL DEFAULT 0,
    not_measured_checks_count INT NOT NULL DEFAULT 0,
    
    -- Legal Compounding Estimate
    indicative_compounding_band TEXT,
    
    -- Cryptographic Immutability & Evidence Lock
    photo_front_sha256 TEXT,
    photo_back_sha256 TEXT,
    evidence_locked_at TIMESTAMPTZ,
    device_info TEXT,
    model_version TEXT DEFAULT 'yolo11n-rdd-v1-fp16',
    rule_config_version TEXT DEFAULT '2026-09-07-v7',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. AUDIT EVIDENCE PHOTOS (Dynamic photo attachments: Min 2, no max)
CREATE TABLE IF NOT EXISTS public.audit_evidence_photos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    audit_id UUID NOT NULL REFERENCES public.audits(id) ON DELETE CASCADE,
    photo_type TEXT NOT NULL CHECK (photo_type IN ('BACK_BARCODE', 'FRONT_DECLARATIONS', 'SIDE_PANEL', 'NUTRITION_PANEL', 'SCALE_DISPLAY', 'VIOLATION_CLOSEUP', 'ADDITIONAL_EVIDENCE')),
    photo_url TEXT NOT NULL,
    sha256_hash TEXT NOT NULL,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. AUDIT CHECK RESULTS (Individual line-item checks across all 16 legal sections)
CREATE TABLE IF NOT EXISTS public.audit_check_results (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    audit_id UUID NOT NULL REFERENCES public.audits(id) ON DELETE CASCADE,
    section_number INT NOT NULL,
    section_title TEXT NOT NULL,
    check_id TEXT NOT NULL,
    check_name TEXT NOT NULL,
    rule_reference TEXT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('PASS', 'FAIL', 'WARNING', 'REVIEW_REQUIRED', 'UNDETECTED', 'NOT_APPLICABLE', 'NOT_MEASURED', 'CANNOT_MEASURE')),
    observed_value TEXT,
    required_value TEXT,
    measured_px NUMERIC,
    measured_mm NUMERIC,
    uncertainty_mm NUMERIC DEFAULT 0.30,
    why_explanation TEXT,
    source TEXT,
    confidence NUMERIC,
    is_violation BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_evidence_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_check_results ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
CREATE POLICY "Users can view all active profiles" 
    ON public.profiles FOR SELECT TO authenticated USING (true);

CREATE POLICY "Users can create their own inspector profile" 
    ON public.profiles FOR INSERT TO authenticated 
    WITH CHECK (auth.uid() = id AND role = 'INSPECTOR');

CREATE POLICY "Users can update their own profile details (non-role)" 
    ON public.profiles FOR UPDATE TO authenticated 
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Products Policies
CREATE POLICY "Authenticated users can view products" 
    ON public.products FOR SELECT TO authenticated USING (true);

-- Tasks Policies
CREATE POLICY "Inspectors view assigned tasks" 
    ON public.inspection_tasks FOR SELECT TO authenticated 
    USING (
        assigned_to = auth.uid() 
        OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER'))
    );

CREATE POLICY "Inspectors update assigned task status" 
    ON public.inspection_tasks FOR UPDATE TO authenticated 
    USING (assigned_to = auth.uid() OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER')));

-- Audits Policies
CREATE POLICY "Users can view authorized audits" 
    ON public.audits FOR SELECT TO authenticated 
    USING (
        inspector_id = auth.uid()
        OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER'))
    );

CREATE POLICY "Inspectors create audits" 
    ON public.audits FOR INSERT TO authenticated 
    WITH CHECK (inspector_id = auth.uid());

CREATE POLICY "Inspectors update unlocked audits" 
    ON public.audits FOR UPDATE TO authenticated 
    USING (inspector_id = auth.uid() AND status != 'LOCKED')
    WITH CHECK (inspector_id = auth.uid());

-- Immutability trigger: Prevent deletion or tampering of LOCKED audits
CREATE OR REPLACE FUNCTION prevent_locked_audit_modification()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'LOCKED' THEN
        RAISE EXCEPTION 'Audit record % is locked and tamper-evident. Modification and deletion are prohibited by law.', OLD.audit_number;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_block_locked_audit_delete ON public.audits;
CREATE TRIGGER trg_block_locked_audit_delete
    BEFORE DELETE ON public.audits
    FOR EACH ROW
    EXECUTE FUNCTION prevent_locked_audit_modification();

-- 7. NOTIFICATIONS TABLE (Task assignments, status changes, violation alerts)
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_id TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    task_id UUID REFERENCES public.inspection_tasks(id) ON DELETE SET NULL,
    audit_id UUID REFERENCES public.audits(id) ON DELETE SET NULL,
    type TEXT NOT NULL CHECK (type IN ('TASK_ASSIGNED', 'TASK_UPDATED', 'AUDIT_LOCKED', 'VIOLATION_ALERT')),
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audits ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_evidence_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_check_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Profiles Policies
CREATE POLICY "Users can view all active profiles" 
    ON public.profiles FOR SELECT TO authenticated USING (true);

CREATE POLICY "Users can create their own inspector profile" 
    ON public.profiles FOR INSERT TO authenticated 
    WITH CHECK (auth.uid() = id AND role = 'INSPECTOR');

CREATE POLICY "Users can update their own profile details (non-role)" 
    ON public.profiles FOR UPDATE TO authenticated 
    USING (auth.uid() = id)
    WITH CHECK (auth.uid() = id);

-- Products Policies
CREATE POLICY "Authenticated users can view products" 
    ON public.products FOR SELECT TO authenticated USING (true);

-- Tasks Policies
CREATE POLICY "Inspectors view assigned tasks" 
    ON public.inspection_tasks FOR SELECT TO authenticated 
    USING (
        assigned_to = auth.uid() 
        OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER'))
    );

CREATE POLICY "Inspectors update assigned task status" 
    ON public.inspection_tasks FOR UPDATE TO authenticated 
    USING (assigned_to = auth.uid() OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER')));

CREATE POLICY "Controllers create tasks" 
    ON public.inspection_tasks FOR INSERT TO authenticated 
    WITH CHECK (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER')));

-- Audits Policies
CREATE POLICY "Users can view authorized audits" 
    ON public.audits FOR SELECT TO authenticated 
    USING (
        inspector_id = auth.uid()
        OR EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role IN ('CONTROLLER', 'ASSISTANT_CONTROLLER'))
    );

CREATE POLICY "Inspectors create audits" 
    ON public.audits FOR INSERT TO authenticated 
    WITH CHECK (inspector_id = auth.uid());

CREATE POLICY "Inspectors update unlocked audits" 
    ON public.audits FOR UPDATE TO authenticated 
    USING (inspector_id = auth.uid() AND status != 'LOCKED')
    WITH CHECK (inspector_id = auth.uid());

-- Immutability trigger: Prevent deletion or tampering of LOCKED audits
CREATE OR REPLACE FUNCTION prevent_locked_audit_modification()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'LOCKED' THEN
        RAISE EXCEPTION 'Audit record % is locked and tamper-evident. Modification and deletion are prohibited by law.', OLD.audit_number;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_block_locked_audit_delete ON public.audits;
CREATE TRIGGER trg_block_locked_audit_delete
    BEFORE DELETE ON public.audits
    FOR EACH ROW
    EXECUTE FUNCTION prevent_locked_audit_modification();

-- Evidence and Results Policies
CREATE POLICY "View audit evidence" ON public.audit_evidence_photos FOR SELECT TO authenticated USING (true);
CREATE POLICY "Insert audit evidence" ON public.audit_evidence_photos FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "View audit check results" ON public.audit_check_results FOR SELECT TO authenticated USING (true);
CREATE POLICY "Insert audit check results" ON public.audit_check_results FOR INSERT TO authenticated WITH CHECK (true);

CREATE POLICY "View notifications" ON public.notifications FOR SELECT TO authenticated USING (true);
CREATE POLICY "Insert notifications" ON public.notifications FOR INSERT TO authenticated WITH CHECK (true);

-- =============================================================================
-- SEED DATA (Aashirvaad Salt, Uttam Sugar, Tata Salt, Profiles, and Tasks)
-- =============================================================================

INSERT INTO public.products (
    id, gtin, product_name, generic_name, sku, category,
    declared_net_quantity_value, declared_net_quantity_unit,
    nominal_pdp_area_cm2, mrp_inr, manufacturer_name, manufacturer_address, pin_code,
    is_imported, country_of_origin, has_previous_violations, previous_violation_count
) VALUES 
(
    'a1b2c3d4-0001-4000-8000-000000000001',
    '8901725016838',
    'AASHIRVAAD IODIZED SALT',
    'Iodised Edible Salt',
    'AASH-SALT-1KG',
    'Food / Edible Salt',
    1.0,
    'kg',
    180.0,
    28.00,
    'ITC Limited (Foods Division)',
    'Virginia House, 37 J.L. Nehru Road, Kolkata, West Bengal',
    '700071',
    FALSE,
    'India',
    FALSE,
    0
),
(
    'a1b2c3d4-0002-4000-8000-000000000002',
    '8906008812190',
    'UTTAM SULPHURFREE SUGAR',
    'Refined White Sugar',
    'UTTAM-SUGAR-1KG',
    'Food / Sugar',
    1.0,
    'kg',
    190.0,
    60.00,
    'Uttam Sugar Mills Limited',
    'Village Libberheri, Roorkee, Haridwar, Uttarakhand',
    '247667',
    FALSE,
    'India',
    TRUE,
    2
),
(
    'a1b2c3d4-0003-4000-8000-000000000003',
    '8901030022180',
    'TATA SALT',
    'Vacuum Evaporated Iodised Salt',
    'TS-1000G-PKT',
    'Food / Edible Salt',
    1.0,
    'kg',
    180.0,
    28.00,
    'Tata Consumer Products Limited',
    '1, Bishop Lefroy Road, Kolkata, West Bengal',
    '700020',
    FALSE,
    'India',
    FALSE,
    0
) ON CONFLICT (gtin) DO NOTHING;

INSERT INTO public.inspection_tasks (
    id, task_number, product_id, assigned_to,
    location_name, location_address, district, state,
    priority, due_date, status, assigned_by
) VALUES 
(
    'b2c3d4e5-0001-4000-8000-000000000001',
    'TASK-2026-DEL-SALT01',
    'a1b2c3d4-0001-4000-8000-000000000001',
    NULL,
    'Apex Hypermarket',
    'Sector 14, Commercial Hub, New Delhi',
    'New Delhi',
    'Delhi',
    'ROUTINE',
    CURRENT_DATE + INTERVAL '5 days',
    'COMPLETED',
    'Controller General of Legal Metrology'
),
(
    'b2c3d4e5-0002-4000-8000-000000000002',
    'TASK-2026-DEL-SUG02',
    'a1b2c3d4-0002-4000-8000-000000000002',
    NULL,
    'City Mart Wholesale',
    'Plot 42, Industrial Area, New Delhi',
    'New Delhi',
    'Delhi',
    'HIGH',
    CURRENT_DATE + INTERVAL '2 days',
    'IN_PROGRESS',
    'Controller General of Legal Metrology'
) ON CONFLICT (task_number) DO NOTHING;
