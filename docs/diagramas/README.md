# Fuentes de los diagramas

Las imágenes de `docs/` se generan desde estos archivos. Para cambiar un diagrama se edita la fuente y se vuelve a
generar la imagen; no se editan los PNG a mano.

| Imagen | Fuente | Formato |
|---|---|---|
| `docs/DER.png` | `docs/der.dbml` | [DBML](https://dbml.dbdiagram.io/docs/) (también se abre en dbdiagram.io) |
| `docs/arquitectura.png` | `arquitectura.dot` | [Graphviz DOT](https://graphviz.org/doc/info/lang.html) |
| `docs/flujo-agendamiento.png` | `flujo-agendamiento.dot` | Graphviz DOT |
| `docs/flujo-atencion.png` | `flujo-atencion.dot` | Graphviz DOT |
| `docs/flujo-notificaciones.png` | `flujo-notificaciones.dot` | Graphviz DOT |

## Generar las imágenes

Con [Graphviz](https://graphviz.org/download/) instalado (`winget install --exact --id Graphviz.Graphviz`), desde la
carpeta del repositorio:

```powershell
dot -Tpng -Gdpi=150 docs/diagramas/arquitectura.dot -o docs/arquitectura.png
dot -Tpng -Gdpi=150 docs/diagramas/flujo-agendamiento.dot -o docs/flujo-agendamiento.png
dot -Tpng -Gdpi=150 docs/diagramas/flujo-atencion.dot -o docs/flujo-atencion.png
dot -Tpng -Gdpi=150 docs/diagramas/flujo-notificaciones.dot -o docs/flujo-notificaciones.png
```

Sin instalar nada, el texto de cualquier `.dot` se puede pegar en <https://dreampuf.github.io/GraphvizOnline> y
descargar la imagen.

El DER se genera desde `der.dbml`:

```powershell
npx @softwaretechnik/dbml-renderer -i docs/der.dbml -o der.svg
```

El SVG se convierte a PNG con fondo blanco (por ejemplo, abriéndolo en el navegador). También se puede pegar
`der.dbml` en <https://dbdiagram.io> (Import → DBML) y exportar la imagen.
