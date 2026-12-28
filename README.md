# LX ra's Body Mod Split-Screen Fix [B42]

`Project Zomboid B42.21+` · `v1.0.0` · `CC0`

## English

Split-screen and gamepad fixes for [ra's Body Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=2832911317), two players with a controller each.

- **Player 2 comes back complete** — The original only rebuilds player 1's body when a save is loaded. Any saved character that joins later now gets theirs, with the skin and hair they had.
- **Hair and beard grow on everyone** — Daily growth only ran for one player.
- **Visual adjustments per player** — A female player joining switched off the crouch adjustments of the other one, and the start-up calibration always ran on player 1.
- **Lighter fights** — The whole body was recalculated on every blood or dirt stain. The first one is still shown at once; the rest are grouped, four times per second at most.

Nothing of ra's Body Mod is redistributed: its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped with a note in console.txt. Must load AFTER it.

**Known limits.** Shaving and choosing body hair still need a mouse. The sitting adjustment still shares state between players. The original is single-player only, and so is this. Not play-tested yet: verified offline with the game's Lua engine.

## Español

Arreglos de pantalla dividida y mando para [ra's Body Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=2832911317), dos jugadores con un mando cada uno.

- **El jugador 2 vuelve completo** — El original solo rearma el cuerpo del jugador 1 al cargar la partida. Ahora todo personaje guardado que entra después recibe el suyo, con la piel y el vello que tenía.
- **El vello y la barba les crecen a todos** — El crecimiento diario corría para un solo jugador.
- **Ajustes visuales por jugador** — Que entrara una jugadora apagaba los ajustes de agacharse del otro, y la calibración inicial corría siempre sobre el jugador 1.
- **Peleas más livianas** — El cuerpo entero se recalculaba con cada mancha de sangre o suciedad. La primera se sigue viendo en el acto; las demás se juntan, cuatro veces por segundo como máximo.

No se redistribuye nada de ra's Body Mod: sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en console.txt. Debe cargar DESPUÉS.

**Límites conocidos.** Afeitarse y elegir el vello siguen pidiendo mouse. El ajuste al sentarse todavía comparte estado entre jugadores. El original es solo para un jugador o pantalla dividida, y este también. Todavía sin probar en partida: verificado fuera del juego con su motor de Lua.

## Desarrollo

Los archivos de `42/media/lua` que coinciden con los del original los genera `_claude_work/scripts/gen_gunworks_rasbody_split.py`; no se editan a mano. Las pruebas corren con `_claude_work/scripts/test_gunworks_split.sh`, que también verifica que el original sin parches falle donde corresponde.
