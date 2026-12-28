# LX ra's Body Mod Split-Screen Fix [B42]

`Project Zomboid B42.21+` · `v1.1.0` · `CC0`

## English

Split-screen and gamepad fixes for [ra's Body Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=2832911317), two players with a controller each.

- **Player 2 comes back complete.** The original only rebuilds player 1's body when a save is loaded. Any saved character that joins later now gets theirs, with the skin and hair they had.
- **Hair and beard grow on everyone.** Daily growth only ran for one player.
- **Sitting, sit-ups and turning, per player.** The visual adjustments for those poses shared one state and looked at player 1. Sitting down with the stick menu never triggered them at all, and turning in place only worked with the keyboard.
- **Menus with a gamepad.** Body hair can be shaved from the character screen and chosen when creating a character. In character creation, X removes all clothes while you are in the clothing panel.
- **Crouching and start-up.** A female player joining switched off the crouch adjustments of the other one, and the start-up calibration always ran on player 1.
- **Lighter fights.** The whole body was recalculated on every blood or dirt stain. The first one is still shown at once; the rest are grouped, four times per second at most.

Nothing of ra's Body Mod is redistributed: its files are read from your installed copy and patched in memory. If an update changes a snippet, that patch is skipped and you are told on screen when the game starts. Must load AFTER it.

**Known limits.** The fixes are for single player and local split-screen; in online multiplayer the original behaviour is kept. Not play-tested yet: verified offline with the game's Lua engine.

## Español

Arreglos de pantalla dividida y mando para [ra's Body Mod](https://steamcommunity.com/sharedfiles/filedetails/?id=2832911317), dos jugadores con un mando cada uno.

- **El jugador 2 vuelve completo.** El original solo rearma el cuerpo del jugador 1 al cargar la partida. Ahora todo personaje guardado que entra después recibe el suyo, con la piel y el vello que tenía.
- **El vello y la barba les crecen a todos.** El crecimiento diario corría para un solo jugador.
- **Sentarse, abdominales y girar, por jugador.** Los ajustes visuales de esas poses compartían un solo estado y miraban al jugador 1. Sentarse desde el menú del stick no los activaba nunca, y girar en el lugar solo funcionaba con teclado.
- **Menús con mando.** El vello se puede afeitar desde la ficha del personaje y elegir al crearlo. En la creación, X quita toda la ropa mientras estás en el panel de ropa.
- **Agacharse y arranque.** Que entrara una jugadora apagaba los ajustes de agacharse del otro, y la calibración inicial corría siempre sobre el jugador 1.
- **Peleas más livianas.** El cuerpo entero se recalculaba con cada mancha de sangre o suciedad. La primera se sigue viendo en el acto; las demás se juntan, cuatro veces por segundo como máximo.

No se redistribuye nada de ra's Body Mod: sus archivos se leen de tu copia instalada y se parchean en memoria. Si una actualización cambia un fragmento, ese parche se omite y se avisa en pantalla al empezar la partida. Debe cargar DESPUÉS.

**Límites conocidos.** Los arreglos son para un jugador y pantalla dividida local; en multijugador en línea queda el comportamiento original. Todavía sin probar en partida: verificado fuera del juego con su motor de Lua.

## Desarrollo

Los archivos de `42/media/lua` que coinciden con los del original los genera `_claude_work/scripts/gen_rasbody_split.py`; `LXRB_Patch.lua`, `LXRB_Notice.lua` y `LXRB_Target.lua` también son generados. No se editan a mano. Las pruebas corren con `_claude_work/scripts/test_rasbody.sh`, que también verifica que el original sin parches falle donde corresponde.
