-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/ManageAnimations/RasBodyModManageSitting.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/ManageAnimations/RasBodyModManageSitting.lua", {
    {
        id = "aviso_por_jugador",
        group = "sentarse",
        count = 1,
        find = [=[
local MOVEMENT_PRESSED = false
]=],
        repl = [=[
local MOVEMENT_PRESSED = {} -- (LX) por numero de jugador
]=],
    },
    {
        id = "sigue_sentado_el_mismo",
        group = "sentarse",
        count = 1,
        find = [=[
if not MOVEMENT_PRESSED and player:isSitOnGround() then]=],
        repl = [=[
if not MOVEMENT_PRESSED[player:getPlayerNum()] and player:isSitOnGround() then]=],
    },
    {
        id = "se_levanta_el_mismo",
        group = "sentarse",
        count = 1,
        find = [=[
       MOVEMENT_PRESSED = true --]=],
        repl = [=[
       MOVEMENT_PRESSED[player:getPlayerNum()] = true --]=],
    },
    {
        id = "sin_el_menu_contextual",
        group = "sentarse",
        count = 1,
        find = [=[
           MOVEMENT_PRESSED = false

           onSittingStarted(playerObj) -- equip sitting penis model
           Events.OnTick.Add(checkForSittingEnded) -- check whether sitting animation ends
]=],
        repl = [=[
           -- (LX) lo hace LXRB.trackSitting, para cualquier forma de sentarse
]=],
    },
    {
        id = "mirar_a_cada_jugador",
        group = "sentarse",
        count = 1,
        find = [=[
local vanilla_onSitOnGround = ISWorldObjectContextMenu.onSitOnGround
]=],
        repl = [=[
LXRB.trackSitting(function(player)
    MOVEMENT_PRESSED[player:getPlayerNum()] = false
    onSittingStarted(player)
end, onSittingEnded)

local vanilla_onSitOnGround = ISWorldObjectContextMenu.onSitOnGround
]=],
    },
})
