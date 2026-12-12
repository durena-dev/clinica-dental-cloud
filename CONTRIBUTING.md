# Guía de contribución

## Ramas

Usamos GitHub Flow. La rama `main` está protegida: no se hace push directo; todo cambio entra por pull request.

Cada tarea se trabaja en una rama corta con nombre descriptivo:

- `feature/agenda-disponibilidad`
- `fix/validacion-fecha`
- `docs/readme-instalacion`
- `chore/configurar-ci`

## Commits (Conventional Commits)

Formato: `tipo: descripción corta en minúsculas`

| Tipo | Uso |
|---|---|
| `feat` | Nueva funcionalidad |
| `fix` | Corrección de un error |
| `docs` | Documentación |
| `chore` | Configuración, dependencias, tareas de mantenimiento |
| `test` | Pruebas |
| `refactor` | Cambio de código sin cambiar el comportamiento |

Ejemplos: `feat: agregar endpoint de citas`, `fix: validar traslape de horarios`, `docs: actualizar instrucciones de instalación`.

## Pull requests

1. Crear la rama desde `main` actualizada.
2. Abrir el pull request hacia `main` y explicar en la descripción qué cambia y cómo se probó.
3. Necesita al menos una aprobación de otro integrante (nadie aprueba su propio PR).
4. El CI (`.github/workflows/ci.yml`: migraciones, seed y pruebas pgTAP) debe pasar antes de hacer merge.
5. Hacer merge y borrar la rama. Si el PR trae una migración, se aplica en la nube como indica el README
   ("Cómo se aplica una migración en la nube").

## Secretos

Nunca se suben contraseñas, tokens ni cadenas de conexión reales. Este repositorio no necesita variables de entorno:
la base local usa `supabase/config.toml` y la conexión a la nube la guarda la CLI de Supabase en cada equipo
(`supabase link`), fuera del repositorio. `supabase/.gitignore` excluye los archivos locales de la CLI y los `.env`
locales.
