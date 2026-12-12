BEGIN;
SELECT plan(11);

INSERT INTO roles (name) VALUES ('DENTIST') ON CONFLICT (name) DO NOTHING;
INSERT INTO users (id_role, full_name, email, password_hash)
SELECT id_role, 'Test Dentist A', 'test.dentist.a@example.test', 'hash' FROM roles WHERE name = 'DENTIST';
INSERT INTO specialties (name) VALUES ('TEST-General');
INSERT INTO dentists (id_user, id_specialty, license_number)
SELECT (SELECT id_user FROM users WHERE email = 'test.dentist.a@example.test'),
       (SELECT id_specialty FROM specialties WHERE name = 'TEST-General'), 'TEST-LIC-A';
INSERT INTO patients (full_name, identification) VALUES ('Test Patient One', 'TEST-ID-001');
INSERT INTO services (name, duration_minutes, price) VALUES ('TEST-Cleaning', 60, 50);
INSERT INTO dentist_services (id_dentist, id_service)
SELECT (SELECT id_dentist FROM dentists WHERE license_number = 'TEST-LIC-A'),
       (SELECT id_service FROM services WHERE name = 'TEST-Cleaning');
INSERT INTO appointments (id_patient, id_dentist, id_service, starts_at, ends_at, price_snapshot)
SELECT (SELECT id_patient FROM patients WHERE identification = 'TEST-ID-001'),
       (SELECT id_dentist FROM dentists WHERE license_number = 'TEST-LIC-A'),
       (SELECT id_service FROM services WHERE name = 'TEST-Cleaning'),
       '2030-01-07 09:00+00', '2030-01-07 10:00+00', 50;

CREATE FUNCTION pg_temp.add_delivery(p_type text, p_status text, p_sent_at timestamptz DEFAULT NULL,
  p_last_error text DEFAULT NULL, p_previous_starts_at timestamptz DEFAULT NULL)
RETURNS void LANGUAGE sql AS $fn$
  INSERT INTO notifications (id_appointment, type, recipient, status, scheduled_for, sent_at, last_error,
                             last_attempt_at, previous_starts_at)
  SELECT a.id_appointment, p_type, 'test.patient@example.test', p_status, '2030-01-06 09:00+00', p_sent_at,
         p_last_error, COALESCE(p_sent_at, '2030-01-06 09:00+00'), p_previous_starts_at
  FROM appointments a
  WHERE a.id_patient = (SELECT id_patient FROM patients WHERE identification = 'TEST-ID-001');
$fn$;

SELECT col_type_is('public', 'notifications', 'last_error', 'character varying(30)',
  'last_error holds a short error code');
SELECT col_type_is('public', 'notifications', 'last_attempt_at', 'timestamp with time zone',
  'last_attempt_at is a timestamptz');
SELECT col_type_is('public', 'notifications', 'previous_starts_at', 'timestamp with time zone',
  'previous_starts_at is a timestamptz');

SELECT lives_ok(
  $$SELECT pg_temp.add_delivery('CONFIRMATION', 'SENT', '2030-01-06 09:01+00')$$,
  'a SENT notification records when it was sent'
);

SELECT throws_ok(
  $$SELECT pg_temp.add_delivery('CONFIRMATION', 'SENT')$$,
  '23514',
  'new row for relation "notifications" violates check constraint "notifications_sent_at_check"',
  'a SENT notification without sent_at is rejected'
);

SELECT throws_ok(
  $$SELECT pg_temp.add_delivery('REMINDER', 'PENDING', '2030-01-06 09:01+00')$$,
  '23514',
  'new row for relation "notifications" violates check constraint "notifications_sent_at_check"',
  'only a SENT notification can have sent_at'
);

SELECT lives_ok(
  $$SELECT pg_temp.add_delivery('REMINDER', 'PENDING', NULL, 'SMTP_ERROR')$$,
  'a notification waiting for a retry keeps its error code'
);

SELECT throws_ok(
  $$SELECT pg_temp.add_delivery('REMINDER', 'FAILED', NULL, 'BOGUS')$$,
  '23514',
  'new row for relation "notifications" violates check constraint "notifications_last_error_check"',
  'an unknown error code is rejected'
);

SELECT lives_ok(
  $$SELECT pg_temp.add_delivery('CONFIRMATION', 'PENDING', NULL, NULL, '2030-01-05 09:00+00')$$,
  'a rescheduling CONFIRMATION keeps the previous start'
);

SELECT throws_ok(
  $$SELECT pg_temp.add_delivery('REMINDER', 'PENDING', NULL, NULL, '2030-01-05 09:00+00')$$,
  '23514',
  'new row for relation "notifications" violates check constraint "notifications_previous_starts_at_check"',
  'only a CONFIRMATION can carry the previous start'
);

SELECT has_index('public', 'notifications', 'idx_notifications_appointment', ARRAY['id_appointment'],
  'notifications are indexed by appointment');

SELECT * FROM finish();
ROLLBACK;
