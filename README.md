# Sistema web para consultorios dentales — Base de datos

Aplicación web para gestionar pacientes, odontólogos, servicios, citas, expediente clínico, notificaciones y reportes de una clínica dental.

**Curso:** Desarrollo de Aplicaciones para la Computación en la Nube (16-0550), ULACIT, III Cuatrimestre 2026  
**Profesora:** Karol Leal  
**Estado:** en desarrollo.  
**Demo:** la base de datos está en Supabase (nube); el API y el frontend se ejecutan localmente según sus README.
## Qué es este repositorio

Este repositorio es la **base de datos** del sistema. Contiene:

- Las migraciones SQL: cada cambio en la estructura es un archivo versionado.
- Los datos ficticios de desarrollo (`supabase/seed.sql`).
- Las pruebas pgTAP que verifican las reglas de negocio dentro de la base.

Las invitaciones al portal se almacenan en `app_private.patient_invitations`:
solo hay un enlace abierto por paciente, el token se guarda como hash y la
tabla no es visible a los roles `anon` y `authenticated`. Esta migración debe
aplicarse antes de desplegar el flujo de activación de la API.

El API y el frontend viven en sus propios repositorios:

- API: https://github.com/Diegoalru/clinica-dental-api-cloud
- Frontend: https://github.com/Diegoalru/clinica-dental-web-cloud

## Stack tecnológico

| Capa | Tecnología |
|---|---|
| Base de datos | PostgreSQL administrado en Supabase |
| Herramientas de BD | Supabase CLI, pgTAP |
| API | ASP.NET Core 10 Web API, Entity Framework Core + Npgsql, JWT, OpenAPI (Scalar) |
| Frontend | React con Vite, React Router, Axios, Tailwind CSS |

## Arquitectura

![Arquitectura cloud](docs/arquitectura.png)

La API es un backend modular y sin estado. Los correos de las citas salen de la tabla `notifications`: la API envía la
confirmación y la cancelación al guardar la cita, y un job programado (Azure Container Apps) envía los recordatorios.
Cada fila guarda el resultado del último intento (`last_error`, `last_attempt_at`); un fallo transitorio sigue en
`PENDING` con el próximo intento en `scheduled_for`, y `FAILED` es definitivo. La migración
`20261212014252_notification_delivery.sql` debe aplicarse antes de desplegar esa versión de la API.

## Estructura del repositorio

```
supabase/
├── config.toml          configuración de Supabase CLI
├── migrations/          migraciones SQL, una por cambio de estructura
├── seed.sql             datos ficticios de desarrollo
└── tests/
    └── database/        pruebas pgTAP (*.test.sql)
docs/                    DER, diagramas de flujo y arquitectura
```

## Levantar la base de datos local

Requisitos en Windows:

1. **Docker Desktop**, abierto y en ejecución. Supabase local corre en contenedores.
2. **Supabase CLI**, instalada con Scoop:

   ```powershell
   scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
   scoop install supabase
   ```

3. Clonar el repositorio:

   ```powershell
   git clone https://github.com/durena-dev/clinica-dental-cloud.git
   cd clinica-dental-cloud
   ```

Comandos principales (PowerShell, desde la carpeta del repositorio):

```powershell
supabase start      # levanta el stack local (la primera vez descarga imágenes y tarda)
supabase db reset   # borra la BD local, aplica todas las migraciones y el seed
supabase test db    # corre las pruebas pgTAP
supabase stop       # apaga los contenedores al terminar
```

`supabase status` muestra las URLs locales (incluida la de Studio, el panel para ver tablas y datos) y las credenciales de la base local.

El stack local incluye un buzón de prueba (Mailpit): recibe por SMTP en `127.0.0.1:54325` y muestra los correos en
`http://127.0.0.1:54324`. La API local puede enviar ahí sus correos de citas sin que salgan a Internet.

## Credenciales de prueba

Las cuentas están en `supabase/seed.sql` y se crean al ejecutar `supabase db reset`. **Son datos ficticios de demostración**, no son credenciales reales.

Contraseña de todas las cuentas: `Clinica2026!`

La base de la demo en Supabase se cargó con este mismo `supabase/seed.sql`, así que estas cuentas funcionan allí con la misma contraseña, igual que en la base local.

| Rol | Correo |
|---|---|
| ADMIN | admin@clinica.example |
| RECEPTIONIST | recepcion@clinica.example |
| DENTIST | ana.mora@clinica.example |
| DENTIST | luis.rojas@clinica.example |
| DENTIST | marta.vega@clinica.example |
| PATIENT | sofia.castro@clinica.example |
| PATIENT | mateo.jimenez@clinica.example |

## Base de datos en la nube

La base de datos de la demo está en Supabase, en el proyecto `clinica-dental` (región East US). El esquema se aplicó con la CLI a partir de las migraciones de este repositorio, así que la nube tiene la misma estructura y los mismos datos de prueba que la base local. Las credenciales y la cadena de conexión no se publican en el repositorio.

Próximamente: un proyecto de staging y el despliegue automático de migraciones con GitHub Actions.

## Flujo de trabajo

Ver [CONTRIBUTING.md](CONTRIBUTING.md): ramas cortas, Conventional Commits y pull requests con revisión de otro integrante.

Los cambios de estructura se hacen siempre con una migración nueva (`supabase migration new <nombre>`). Nunca se edita una migración que ya está en `main`.

## Documentación

- [Diagrama entidad-relación](docs/DER.png) (fuente editable: [der.dbml](docs/der.dbml), se abre en dbdiagram.io)
- [Flujo de agendamiento](docs/flujo-agendamiento.png)
- [Flujo de atención y expediente](docs/flujo-atencion.png)
- [Arquitectura](docs/arquitectura.png)
