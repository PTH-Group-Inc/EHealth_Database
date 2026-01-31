-- db/schema.sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- USERS
CREATE TABLE IF NOT EXISTS app_users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email varchar(255),
  phone varchar(32),
  password_hash varchar(255) NOT NULL,
  full_name varchar(255),
  status varchar(20) NOT NULL DEFAULT 'ACTIVE',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  deleted_by_user_id uuid REFERENCES app_users(id)
);

-- Unique only for active records (soft delete friendly)
CREATE UNIQUE INDEX IF NOT EXISTS ux_app_users_email_active
ON app_users(email) WHERE email IS NOT NULL AND deleted_at IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS ux_app_users_phone_active
ON app_users(phone) WHERE phone IS NOT NULL AND deleted_at IS NULL;

-- ROLES
CREATE TABLE IF NOT EXISTS app_roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code varchar(64) NOT NULL,
  name varchar(255) NOT NULL,
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  deleted_by_user_id uuid REFERENCES app_users(id)
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_app_roles_code_active
ON app_roles(code) WHERE deleted_at IS NULL;

-- PERMISSIONS
CREATE TABLE IF NOT EXISTS app_permissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code varchar(128) NOT NULL,
  name varchar(255) NOT NULL,
  module varchar(64),
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  deleted_by_user_id uuid REFERENCES app_users(id)
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_app_permissions_code_active
ON app_permissions(code) WHERE deleted_at IS NULL;

-- USER_ROLES (mapping)
CREATE TABLE IF NOT EXISTS app_user_roles (
  user_id uuid NOT NULL REFERENCES app_users(id),
  role_id uuid NOT NULL REFERENCES app_roles(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, role_id)
);

-- ROLE_PERMISSIONS (mapping)
CREATE TABLE IF NOT EXISTS app_role_permissions (
  role_id uuid NOT NULL REFERENCES app_roles(id),
  permission_id uuid NOT NULL REFERENCES app_permissions(id),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (role_id, permission_id)
);


-- Helper function update updated_at automatically (optional)
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_app_users_updated_at ON app_users;
CREATE TRIGGER trg_app_users_updated_at BEFORE UPDATE ON app_users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

DROP TRIGGER IF EXISTS trg_app_roles_updated_at ON app_roles;
CREATE TRIGGER trg_app_roles_updated_at BEFORE UPDATE ON app_roles
FOR EACH ROW EXECUTE FUNCTION set_updated_at();
    
