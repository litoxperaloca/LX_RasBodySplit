-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/shared/ManageBodyShared/RasBodyModHairGrowth.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXRB].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/shared/ManageBodyShared/RasBodyModHairGrowth.lua", {
    {
        id = "crece_en_todos",
        count = 1,
        find = [=[
        local player = getPlayer()
        growBodyHair(player)
]=],
        repl = [=[
        LXRB.forEachPlayer(growBodyHair)
]=],
    },
})
