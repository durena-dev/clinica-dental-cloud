-- Las invitaciones son internas al API. La tabla no se publica en la Data API de Supabase.
CREATE SCHEMA IF NOT EXISTS app_private;
REVOKE ALL ON SCHEMA app_private FROM PUBLIC;

CREATE TABLE app_private.patient_invitations (
  id_invitation    bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_patient       bigint NOT NULL REFERENCES public.patients (id_patient) ON DELETE CASCADE,
  token_hash       char(64) NOT NULL UNIQUE,
  created_by_user  bigint NOT NULL REFERENCES public.users (id_user) ON DELETE RESTRICT,
  created_at       timestamptz NOT NULL DEFAULT now(),
  expires_at       timestamptz NOT NULL,
  used_at          timestamptz,
  revoked_at       timestamptz,
  CONSTRAINT patient_invitations_expiry_check CHECK (expires_at > created_at),
  CONSTRAINT patient_invitations_terminal_check CHECK (used_at IS NULL OR revoked_at IS NULL)
);

-- Solo puede existir un enlace vigente o vencido aún no revocado por ficha.
CREATE UNIQUE INDEX patient_invitations_one_open_per_patient
  ON app_private.patient_invitations (id_patient)
  WHERE used_at IS NULL AND revoked_at IS NULL;

CREATE INDEX patient_invitations_patient_idx
  ON app_private.patient_invitations (id_patient);

CREATE INDEX patient_invitations_creator_idx
  ON app_private.patient_invitations (created_by_user);

ALTER TABLE app_private.patient_invitations ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON app_private.patient_invitations FROM anon, authenticated;
REVOKE ALL ON SEQUENCE app_private.patient_invitations_id_invitation_seq FROM anon, authenticated;
