# Cuarto 251

Juego de terror psicológico en primera persona para celular, hecho en Godot 4.8.

Luka, de 7 años, llega de noche con su mamá a una casita en medio del monte. Ella entra al cuarto 251 y desaparece.

Versión 0.28, en desarrollo.

## Cómo abrirlo

1. Instala [Godot 4.8](https://godotengine.org) (versión estándar).
2. `Import` y elige `project.godot`.
3. `F5` para jugar.

## Controles

| | Celular | Computadora |
|---|---|---|
| Caminar | pulgar izquierdo | WASD |
| Voltear | pulgar derecho | arrastrar el mouse |
| Agarrar o abrir | tocar el objeto | clic en el objeto |
| Linterna | botón | F |
| Pausa | botón | Esc |

## Carpetas

- `scripts/principal.gd`: junta todo; aquí está lo que comparten los cuartos
- `scripts/partes/`: la partida, un archivo por pedazo:
  - `menu.gd` y `llegada.gd`: el logo, el menú, la historia de mamá y el despertar
  - `manos.gd`: lo que se puede tocar, agarrar y abrir
  - `sala.gd` (249), `bano.gd` (247) y `vacio.gd` (246): lo que pasa en cada cuarto
  - `escalera.gd`: el oso y el techo que se abre
  - `escondites.gd` y `peligro.gd`: esconderse, la ronda y el desmayo
  - `sustos.gd`: cuándo toca un susto y cuál
- `scripts/casa.gd` y `scripts/cuartos.gd`: la casa y los muebles
- `scripts/reloj.gd` y `scripts/ente.gd`: el reloj de pie y lo que cruza el pasillo
- `scripts/nino.gd` y `scripts/desatado.gd`: el niño de la esquina y la casa que se sacude cuando llora
- `scripts/exterior.gd` y `scripts/mama.gd`: la llegada
- `scripts/hefe.gd` y `scripts/instrucciones.gd`: el logo y las instrucciones del menú
- `scripts/ritmo.gd`: cómo se mueve cada puerta con su rechinido
- `scripts/tele.gdshader`: la tele vieja y su estática
- `scripts/mareo.gdshader`: lo que ve Luka cuando se desmaya
- `scripts/destello.gdshader`: el brillito de lo que es de metal
- `scripts/jugador.gd` y `scripts/controles.gd`: Luka y los controles
- `arte/`: texturas, modelos, sonidos y letras
- `herramientas/`: programas de Python que generan el arte
- `docs/`: el juego ya armado para abrirlo en el navegador

Los créditos de terceros están en `CREDITOS.md`.
