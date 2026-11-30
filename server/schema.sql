CREATE TABLE IF NOT EXISTS app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom TEXT NOT NULL,
  email TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'etudiant'
    CHECK (role IN ('etudiant', 'admin')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS app_users_email_lower_unique
  ON app_users (LOWER(email));

CREATE TABLE IF NOT EXISTS menus (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom TEXT NOT NULL,
  description TEXT NOT NULL,
  regime TEXT NOT NULL
    CHECK (regime IN ('Standard', 'Vegan', 'Sans gluten')),
  type TEXT NOT NULL
    CHECK (type IN ('Menu du jour', 'Menu semaine')),
  date DATE NOT NULL,
  disponible BOOLEAN NOT NULL DEFAULT TRUE,
  image TEXT
);

CREATE INDEX IF NOT EXISTS menus_date_idx ON menus (date);

CREATE TABLE IF NOT EXISTS utilisateurs (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  nom TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  mot_de_passe_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'etudiant'
    CHECK (role IN ('etudiant', 'admin')),
  cree_le TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS restaurants (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  nom TEXT NOT NULL,
  capacite INTEGER NOT NULL CHECK (capacite > 0)
);

INSERT INTO restaurants (id, nom, capacite)
VALUES ('1', 'Resto U Central', 500)
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS reservations (
  id TEXT PRIMARY KEY DEFAULT gen_random_uuid()::text,
  code TEXT NOT NULL UNIQUE CHECK (code ~ '^SRU-[A-Z0-9]{6}$'),
  utilisateur_id TEXT NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE,
  restaurant_id TEXT NOT NULL REFERENCES restaurants(id) ON DELETE RESTRICT,
  date DATE NOT NULL,
  heure TEXT NOT NULL CHECK (heure ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  personnes INTEGER NOT NULL CHECK (personnes BETWEEN 1 AND 10),
  statut TEXT NOT NULL DEFAULT 'confirmee'
    CHECK (statut IN ('confirmee', 'terminee', 'annulee')),
  cree_le TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  app_user_id UUID REFERENCES app_users(id) ON DELETE CASCADE
);

ALTER TABLE reservations
  ADD COLUMN IF NOT EXISTS app_user_id UUID REFERENCES app_users(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS reservations_app_user_date_idx
  ON reservations (app_user_id, date DESC, heure DESC);
