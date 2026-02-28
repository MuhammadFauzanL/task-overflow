--membuat extension pgcrypto untuk menghasilkan uuid
CREATE EXTENSION IF NOT EXISTS pgcrypto;

--membuat tabel admin
CREATE TABLE admin (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email varchar(255) UNIQUE NOT NULL,
  password_hash varchar(255) NOT NULL,
  last_login timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
--constraint untuk memastikan email mengandung @ dan tidak mengandung spasi
ALTER TABLE admin
ADD CONSTRAINT chk_email_contains_at
CHECK (position('@' in email) > 1 AND position(' ' in email) = 0);

--membuat tabel services
CREATE TABLE services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug varchar(100) UNIQUE NOT NULL,
  name varchar(150) NOT NULL,
  base_price numeric(12,2) NOT NULL CHECK (base_price >= 0),
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

--membuat tabel pricing_modifiers
CREATE TABLE pricing_modifiers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  modifier_type varchar(50) NOT NULL,
  name varchar(100) NOT NULL,
  multiplier numeric(5,2) NOT NULL CHECK (multiplier > 0),
  rules jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

--membuat tabel testimonials
CREATE TABLE testimonials (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_identifier varchar(255),
  service_id uuid NOT NULL,
  review_text text NOT NULL,
  rating smallint NOT NULL CHECK (rating BETWEEN 1 AND 5),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT fk_testimonials_service
    FOREIGN KEY (service_id)
    REFERENCES services(id)
    ON DELETE RESTRICT
);

--membuat tabel lead_analytics
CREATE TABLE lead_analytics (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  calculated_price numeric(12,2) NOT NULL CHECK (calculated_price >= 0),
  user_agent text,
  service_id uuid NOT NULL,
  clicked_at timestamptz NOT NULL DEFAULT now(),

  CONSTRAINT fk_lead_analytics_service
    FOREIGN KEY (service_id)
    REFERENCES services(id)
    ON DELETE RESTRICT
);
--constraint untuk memastikan user_agent tidak lebih dari 500 karakter
ALTER TABLE lead_analytics
ADD CONSTRAINT chk_user_agent_length
CHECK (user_agent IS NULL OR length(user_agent) <= 500);


--index untuk mempercepat pencarian data
CREATE INDEX idx_services_deleted_at ON services (deleted_at);
CREATE INDEX idx_testimonials_service_id ON testimonials (service_id);
CREATE INDEX idx_testimonials_rating ON testimonials (rating);
CREATE INDEX idx_lead_analytics_clicked_at ON lead_analytics (clicked_at);
CREATE INDEX idx_lead_analytics_service_id ON lead_analytics (service_id);
CREATE INDEX idx_pricing_modifiers_rules ON pricing_modifiers USING GIN (rules);

--function untuk update data otomatis pada kolom updated_at  
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_admin_updated_at
BEFORE UPDATE ON admin
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_services_updated_at
BEFORE UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_pricing_modifiers_updated_at
BEFORE UPDATE ON pricing_modifiers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_testimonials_updated_at
BEFORE UPDATE ON testimonials
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

--function untuk mencegah data yang sudah di hapus di masukan lagi
CREATE OR REPLACE FUNCTION check_service_not_deleted()
RETURNS TRIGGER AS $$
DECLARE
  v_deleted_at timestamptz;
BEGIN
  SELECT deleted_at INTO v_deleted_at
  FROM services
  WHERE id = NEW.service_id;

  IF v_deleted_at IS NOT NULL THEN
    RAISE EXCEPTION 'Service sudah dihapus (soft delete)';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_testimonials_check_service
BEFORE INSERT OR UPDATE ON testimonials
FOR EACH ROW
EXECUTE FUNCTION check_service_not_deleted();

CREATE TRIGGER trg_lead_analytics_check_service
BEFORE INSERT OR UPDATE ON lead_analytics
FOR EACH ROW
EXECUTE FUNCTION check_service_not_deleted();

