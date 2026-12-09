BEGIN;
SELECT plan(4);

INSERT INTO roles (name) VALUES ('RECEPTIONIST') ON CONFLICT (name) DO NOTHING;
INSERT INTO users (id_role, full_name, email, password_hash)
SELECT id_role, 'Invitations Test Staff', 'test.invitation.staff@example.test', 'hash'
FROM roles WHERE name = 'RECEPTIONIST';
INSERT INTO patients (full_name, identification)
VALUES ('Invitations Test Patient', 'TEST-INVITATION-001');

SELECT is(to_regclass('app_private.patient_invitations')::text,
  'app_private.patient_invitations', 'invitations are stored outside the public schema');

INSERT INTO app_private.patient_invitations (id_patient, token_hash, created_by_user, expires_at)
SELECT p.id_patient, repeat('a', 64), u.id_user, now() + interval '24 hours'
FROM patients p, users u
WHERE p.identification = 'TEST-INVITATION-001' AND u.email = 'test.invitation.staff@example.test';

SELECT throws_ok(
  $$INSERT INTO app_private.patient_invitations (id_patient, token_hash, created_by_user, expires_at)
    SELECT p.id_patient, repeat('b', 64), u.id_user, now() + interval '24 hours'
    FROM patients p, users u
    WHERE p.identification = 'TEST-INVITATION-001' AND u.email = 'test.invitation.staff@example.test'$$,
  '23505',
  'duplicate key value violates unique constraint "patient_invitations_one_open_per_patient"',
  'only one open invitation is allowed for a patient'
);

UPDATE app_private.patient_invitations SET revoked_at = now() WHERE token_hash = repeat('a', 64);

SELECT lives_ok(
  $$INSERT INTO app_private.patient_invitations (id_patient, token_hash, created_by_user, expires_at)
    SELECT p.id_patient, repeat('b', 64), u.id_user, now() + interval '24 hours'
    FROM patients p, users u
    WHERE p.identification = 'TEST-INVITATION-001' AND u.email = 'test.invitation.staff@example.test'$$,
  'a revoked invitation can be replaced'
);

SELECT ok(
  (SELECT c.relrowsecurity FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'app_private' AND c.relname = 'patient_invitations')
  AND NOT has_table_privilege('anon', 'app_private.patient_invitations', 'SELECT')
  AND NOT has_table_privilege('authenticated', 'app_private.patient_invitations', 'SELECT'),
  'RLS is enabled and client roles cannot read invitation hashes'
);

SELECT * FROM finish();
ROLLBACK;
