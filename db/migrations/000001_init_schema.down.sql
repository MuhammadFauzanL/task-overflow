
-- Hapus trigger dari tabel
DROP TRIGGER IF EXISTS trg_lead_analytics_check_service ON lead_analytics;
DROP TRIGGER IF EXISTS trg_testimonials_check_service ON testimonials;
DROP TRIGGER IF EXISTS trg_testimonials_updated_at ON testimonials;
DROP TRIGGER IF EXISTS trg_pricing_modifiers_updated_at ON pricing_modifiers;
DROP TRIGGER IF EXISTS trg_services_updated_at ON services;
DROP TRIGGER IF EXISTS trg_admin_updated_at ON admin;

-- Hapus function
DROP FUNCTION IF EXISTS check_service_not_deleted();
DROP FUNCTION IF EXISTS set_updated_at();

-- Hapus semua tabel 
DROP TABLE IF EXISTS lead_analytics CASCADE;
DROP TABLE IF EXISTS testimonials CASCADE;
DROP TABLE IF EXISTS pricing_modifiers CASCADE;
DROP TABLE IF EXISTS services CASCADE;
DROP TABLE IF EXISTS admin CASCADE;

