-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/ManageAnimations/RasBodyModManageTurnAround.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/ManageAnimations/RasBodyModManageTurnAround.lua", {
    {
        id = "teclas_del_que_usa_teclado",
        count = 3,
        find = [=[
    local player = getPlayer()]=],
        repl = [=[
    local player = LXRB.keyboardPlayer()
    if not player then return end]=],
    },
    {
        id = "giro_con_mando",
        count = 1,
        find = [=[
return manageTurnAround
]=],
        repl = [=[
LXRB.trackTurning(isValid, util.equipNow)

return manageTurnAround
]=],
    },
})
