-- No puede haber dos servicios ni dos especialidades con el mismo nombre, sin distinguir mayúsculas. El UNIQUE de la
-- columna sí las distingue: dos altas simultáneas de "Carrera" y "CARRERA" pasaban la revisión del API y se guardaban.
--
-- Antes de aplicarla en una base con datos, estas consultas no deben devolver filas (si devuelven, la migración falla
-- y no cambia nada):
--   SELECT lower(name), count(*) FROM services    GROUP BY 1 HAVING count(*) > 1;
--   SELECT lower(name), count(*) FROM specialties GROUP BY 1 HAVING count(*) > 1;
CREATE UNIQUE INDEX services_name_lower_key ON services (lower(name));
CREATE UNIQUE INDEX specialties_name_lower_key ON specialties (lower(name));
