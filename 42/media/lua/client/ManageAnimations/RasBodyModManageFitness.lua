-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/ManageAnimations/RasBodyModManageFitness.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/ManageAnimations/RasBodyModManageFitness.lua", {
    {
        id = "sin_banderas_compartidas",
        group = "ejercicio",
        count = 1,
        find = [=[
local ADDED_EQUIPDEFAULTPENIS_TO_EVENTS = false 
local FITNESS_STOPPED = false -- will be true in case fitness has stopped
]=],
        repl = [=[
]=],
    },
    {
        id = "terminando_por_jugador",
        group = "ejercicio",
        count = "*",
        find = [=[
ADDED_EQUIPDEFAULTPENIS_TO_EVENTS]=],
        repl = [=[
LXRB.exercise(self).ending]=],
    },
    {
        id = "cortado_por_jugador",
        group = "ejercicio",
        count = "*",
        find = [=[
FITNESS_STOPPED]=],
        repl = [=[
LXRB.exercise(self).stopped]=],
    },
    {
        id = "cancela_el_de_la_ventana",
        group = "ejercicio",
        count = 1,
        find = [=[
            local player = getPlayer()
]=],
        repl = [=[
            local player = self.player
]=],
    },
})
