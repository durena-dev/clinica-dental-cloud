-- Entrega de las notificaciones por correo. El API (al guardar una cita) y el job programado toman las filas PENDING
-- cuya hora ya llegó (idx_notifications_pending) y las envían por SMTP.
--
-- Un fallo transitorio deja la fila en PENDING: suma 1 a retry_count, mueve scheduled_for al próximo intento y guarda
-- el motivo en last_error. FAILED es definitivo. Así, cancelar o reprogramar una cita sigue anulando con un solo
-- cambio (status = 'PENDING') tanto lo que no ha salido como lo que estaba por reintentarse.
--
-- previous_starts_at marca la CONFIRMATION de una reprogramación y guarda el horario anterior, para que el correo diga
-- "su cita fue reprogramada". No hace falta otro tipo de notificación.
--
-- Antes de aplicarla en una base con datos, esta consulta no debe devolver filas (si devuelve, la migración falla y no
-- cambia nada):
--   SELECT id_notification FROM notifications WHERE (status = 'SENT') <> (sent_at IS NOT NULL);
ALTER TABLE notifications
  ADD COLUMN last_error         varchar(30),
  ADD COLUMN last_attempt_at    timestamptz,
  ADD COLUMN previous_starts_at timestamptz;

ALTER TABLE notifications
  ADD CONSTRAINT notifications_last_error_check CHECK (last_error IN (
    'NO_RECIPIENT', 'INVALID_RECIPIENT', 'RESERVED_DOMAIN', 'RECIPIENT_REJECTED', 'MESSAGE_REJECTED', 'SMTP_ERROR',
    'TIMEOUT')),
  -- sent_at es la hora en que el servidor de correo aceptó el mensaje: existe si y solo si la fila está SENT
  ADD CONSTRAINT notifications_sent_at_check CHECK ((status = 'SENT') = (sent_at IS NOT NULL)),
  ADD CONSTRAINT notifications_previous_starts_at_check CHECK (previous_starts_at IS NULL OR type = 'CONFIRMATION');

-- Cada flujo de citas y el detalle de una cita cargan sus notificaciones; la llave foránea no tenía índice
CREATE INDEX idx_notifications_appointment ON notifications (id_appointment);
