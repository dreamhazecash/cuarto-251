# Cuarto 251

Juego de terror psicológico en primera persona para celular, hecho en Godot 4.8.

Luka, de 6 años, entra con su mamá a una mansión para taparse de la lluvia. Ella entra al cuarto 251 y desaparece.

Versión 0.11, en desarrollo.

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

- `scripts/principal.gd`: la historia y lo que se puede tocar
- `scripts/casa.gd` y `scripts/cuartos.gd`: la casa y los muebles
- `scripts/reloj.gd` y `scripts/nino.gd`: el reloj de pie y el niño que corre
- `scripts/exterior.gd` y `scripts/mama.gd`: la llegada
- `scripts/instrucciones.gd`: el cuadro del inicio
- `scripts/jugador.gd` y `scripts/controles.gd`: Luka y los controles
- `arte/`: texturas, modelos, sonidos y letras
- `herramientas/`: programas de Python que generan el arte
- `docs/`: el juego ya armado para abrirlo en el navegador

Los créditos de terceros están en `CREDITOS.md`.
