# Sistema web para consultorios dentales — Base de datos

[![CI](https://github.com/durena-dev/clinica-dental-cloud/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/durena-dev/clinica-dental-cloud/actions/workflows/ci.yml)

Aplicación web para gestionar pacientes, odontólogos, servicios, citas, expediente clínico, notificaciones y reportes de una clínica dental.

**Curso:** Desarrollo de Aplicaciones para la Computación en la Nube (16-0550), ULACIT, III Cuatrimestre 2026, **Grupo 2**  
**Profesora:** Karol Leal  
**Estado:** entrega final.

## En producción

| Recurso | Dónde |
|---|---|
| Aplicación web | <https://purple-pebble-0511f9e10.6.azurestaticapps.net> |
| API (estado) | <https://ca-clinica-dental-api.delightfulplant-17665feb.eastus.azurecontainerapps.io/api/v1/health> |
| Documentación del API (Scalar) | <https://ca-clinica-dental-api.delightfulplant-17665feb.eastus.azurecontainerapps.io/api/scalar/v1> |
| Base de datos | Supabase, proyecto `clinica-dental` (East US). No es pública: solo el API se conecta a ella |

El API escala a cero cuando nadie lo usa: la primera solicitud después de un rato puede tardar unos segundos.

## Equipo

| Integrante | Rol principal |
|---|---|
| David Ureña Aguilar | Coordinación y producto |
| Daniel Cordero Calderón | Backend y seguridad |
| Axel Esteban Umaña Marín | Frontend y experiencia |
| Andrés Váquez Chavarría | Datos y calidad |
| Diego Rubí Salas | Automatización de despliegues (CI/CD) |

## Qué es este repositorio

Este repositorio es la **base de datos** del sistema. Contiene:

- Las migraciones SQL: cada cambio en la estructura es un archivo versionado.
- Los datos ficticios de desarrollo (`supabase/seed.sql`).
- Las pruebas pgTAP que verifican las reglas de negocio dentro de la base.

Las invitaciones al portal se almacenan en `app_private.patient_invitations`:
solo hay un enlace abierto por paciente, el token se guarda como hash y la
tabla no es visible a los roles `anon` y `authenticated`.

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

- **Frontend:** React + Vite en Azure Static Web Apps.
- **API:** .NET 10 en un contenedor de Azure Container Apps, que escala a cero cuando nadie lo usa. Es modular y sin
  estado; autentica con JWT y autoriza por rol.
- **Base de datos:** PostgreSQL administrado en Supabase (este repositorio), en la misma región que el API.
- **Recordatorios:** un Azure Container Apps Job corre cada 5 minutos la misma imagen del API y envía los recordatorios
  aunque el API esté apagado.
- **CI/CD:** GitHub Actions prueba cada pull request y, en cada push a `main`, publica la imagen en GitHub Container
  Registry y despliega en Azure.

Los correos de las citas salen de la tabla `notifications` por Gmail SMTP: el API envía la confirmación y la
cancelación al guardar la cita, y el job envía los recordatorios. Cada fila guarda el resultado del último intento
(`last_error`, `last_attempt_at`); un fallo transitorio sigue en `PENDING` con el próximo intento en `scheduled_for`, y
`FAILED` es definitivo. El detalle está en el [flujo de notificaciones](docs/flujo-notificaciones.png).

## Estructura del repositorio

```
.github/workflows/
└── ci.yml               CI: migraciones, seed y pruebas pgTAP en cada pull request
supabase/
├── config.toml          configuración de Supabase CLI
├── migrations/          migraciones SQL, una por cambio de estructura
├── seed.sql             datos ficticios de desarrollo
└── tests/
    └── database/        pruebas pgTAP (*.test.sql)
docs/                    DER, diagramas de flujo y arquitectura (PNG)
└── diagramas/           fuentes editables de los diagramas (.dot) y cómo regenerarlos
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

La región es la misma del API en Azure (East US), para que cada consulta viaje lo menos posible. El API se conecta por el
pooler de Supabase (ver el README del API).

## Integración continua

El workflow [`ci.yml`](.github/workflows/ci.yml) corre en cada pull request y en cada push a `main`:

1. Revisa que el PR no modifique, renombre ni borre migraciones que ya están en la rama base.
2. Levanta una base PostgreSQL de Supabase en el runner (`supabase db start`), que aplica todas las migraciones en
   orden y el seed.
3. Corre las pruebas pgTAP (`supabase test db`).
4. Revisa funciones y triggers del esquema `public` (`supabase db lint`).

No usa secretos ni se conecta a la base de la nube.

## Cómo se aplica una migración en la nube

Hay una sola base en la nube y la usa la aplicación en producción, así que las migraciones se aplican a mano, después de
revisarlas, y no desde GitHub Actions. Así la contraseña de la base tampoco se guarda en GitHub.

1. El PR con la migración nueva pasa el CI y lo aprueba otro integrante.
2. Si el comentario de la migración trae consultas de verificación (por ejemplo, que no haya datos que rompan un
   `CHECK` nuevo), se corren en el **SQL Editor** de Supabase y deben devolver lo que indica el comentario.
3. Se fusiona el PR y quien tiene acceso al proyecto aplica la migración:

   ```powershell
   git pull
   supabase db push --linked          # muestra las migraciones pendientes y pide confirmación
   supabase migration list --linked   # cada migración debe aparecer en Local y en Remote
   ```

4. Si el API necesita la migración, se aplica **antes** de fusionar a `main` la versión del API que la usa.

## Flujo de trabajo

Ver [CONTRIBUTING.md](CONTRIBUTING.md): ramas cortas, Conventional Commits y pull requests con revisión de otro integrante.

Los cambios de estructura se hacen siempre con una migración nueva (`supabase migration new <nombre>`). Nunca se edita una migración que ya está en `main`; el CI lo rechaza.

## Documentación

- [Diagrama entidad-relación](docs/DER.png) (fuente editable: [der.dbml](docs/der.dbml), se abre en dbdiagram.io).
  Incluye las 14 tablas, también `app_private.patient_invitations`; `(!)` marca las columnas obligatorias (`NOT NULL`).
  La imagen se genera desde `der.dbml` con `npx @softwaretechnik/dbml-renderer -i docs/der.dbml -o der.svg`.
- [Flujo de agendamiento](docs/flujo-agendamiento.png)
- [Flujo de atención y expediente](docs/flujo-atencion.png)
- [Flujo de notificaciones por correo](docs/flujo-notificaciones.png)
- [Arquitectura](docs/arquitectura.png)

Las fuentes editables de la arquitectura y de los flujos están en [docs/diagramas](docs/diagramas/README.md), con los
comandos para regenerar las imágenes.

## Uso de IA generativa

Durante el desarrollo del repositorio de base de datos el equipo utilizó herramientas de inteligencia artificial
generativa como apoyo técnico:

- **Herramientas utilizadas:** Claude (Anthropic).
- **Áreas en las que se utilizaron:**
  - Revisión de las migraciones y de las restricciones (`CHECK`, índices únicos, llaves foráneas) frente a las reglas
    de negocio.
  - Ampliación de las pruebas pgTAP y verificación de cada pull request en una base temporal antes de aprobarlo.
  - Configuración del workflow de integración continua en GitHub Actions.
  - Redacción y revisión de documentación técnica.
- **Declaración de comprensión y responsabilidad:** Todo el código, las configuraciones y la documentación generados
  con apoyo de IA fueron revisados, adaptados a las reglas de negocio del proyecto, probados y verificados por los
  integrantes del equipo. Cada integrante comprende el modelo de datos y el funcionamiento de las migraciones
  entregadas y asume la responsabilidad técnica del sistema para su defensa.
