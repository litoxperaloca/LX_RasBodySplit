-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/RasBodyModCreatePlayer.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXRB].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/RasBodyModCreatePlayer.lua", {
    {
        id = "calibrar_a_quien_toca",
        group = "calibrar",
        count = 1,
        find = [=[
    else
        if tick >= calibrateTick + 1 then

            local player = getPlayer()]=],
        repl = [=[
    else
        if tick >= calibrateTick + 1 then

            local player = LXRB.calibrating()]=],
    },
    {
        id = "calibrar_al_siguiente",
        group = "calibrar",
        count = 1,
        find = [=[
            bodyCommands.calibrateMale(player, queue) -- execute the queue

            Events.OnTick.Remove(calibrateMale) -- remove from events
]=],
        repl = [=[
            bodyCommands.calibrateMale(player, queue) -- execute the queue

            if LXRB.calibrationDone() then Events.OnTick.Remove(calibrateMale) end
]=],
    },
    {
        id = "calibrar_a_cada_uno",
        group = "calibrar",
        count = 1,
        find = [=[
        if (not player:isFemale()) and (not ADDED_TO_EVENTS) then -- enable graphical enhancements for male characters
            if not isClient() then
                Events.OnTick.Add(calibrateMale)
            end
]=],
        repl = [=[
        if (not player:isFemale()) and (not isClient()) and LXRB.calibrateLater(player) then
            Events.OnTick.Add(calibrateMale)
        end
        if (not player:isFemale()) and (not ADDED_TO_EVENTS) then
]=],
    },
    {
        id = "no_apagar_los_del_otro",
        group = "calibrar",
        count = 1,
        find = [=[
        elseif player:isFemale() and ADDED_TO_EVENTS then]=],
        repl = [=[
        elseif player:isFemale() and ADDED_TO_EVENTS and (not LXRB.otherMale(player)) then]=],
    },
    {
        id = "marcar_nuevo",
        group = "guardado",
        count = 1,
        find = [=[
    PLAYER_INIT = true
]=],
        repl = [=[
    PLAYER_INIT = true
    LXRB.markReady(player)
]=],
    },
    {
        id = "marcar_cargado",
        group = "guardado",
        count = 1,
        find = [=[
    else -- for SP        
        setUpModData(player)
]=],
        repl = [=[
    else -- for SP        
        LXRB.markReady(player)
        setUpModData(player)
]=],
    },
    {
        id = "cargar_al_que_entra_despues",
        group = "guardado",
        count = 1,
        find = [=[
Events.OnGameStart.Add(mainStartFunction)]=],
        repl = [=[
Events.OnCreatePlayer.Add(function(_, player)
    if isClient() or not LXRB.needsLoad(player) then return end
    setUpModData(player)
    initBody(player)
    graphicalEnhance(player)
end)

Events.OnGameStart.Add(mainStartFunction)]=],
    },
})
