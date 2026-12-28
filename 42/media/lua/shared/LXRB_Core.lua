--[[
    LX_RasBodySplit - nucleo (global LXRB)

    Los archivos de este mod que viven en la MISMA ruta que uno de ra's Body Mod leen el ORIGINAL
    instalado, le aplican reemplazos literales verificados y lo ejecutan en memoria (LXRB_Patch).
    Nada del autor se redistribuye ni se pisa en disco. Aca estan las ayudas de pantalla dividida y
    de mando que usan esos parches.
]]

LXRB = LXRB or {}

require("LXRB_Patch").install(LXRB, require("LXRB_Target"), "LoadPatched")

-- =====================================================================
-- Jugadores locales
-- =====================================================================

function LXRB.forEachPlayer(fn)
    for num = 0, 3 do
        local player = getSpecificPlayer(num)
        if player and not player:isDead() and player:getModData().RasBodyMod then fn(player) end
    end
end

-- Personajes que ya tienen el cuerpo puesto en esta sesion, por numero de jugador.
local ready = {}
local started = false
Events.OnGameStart.Add(function() started = true end)

function LXRB.markReady(player)
    ready[player:getPlayerNum()] = player
end

-- Un personaje guardado que entra con la partida empezada solo pasa por OnCreatePlayer. Los
-- nuevos ya pasaron por OnNewGame, y al jugador 1 lo carga el original en OnGameStart.
function LXRB.needsLoad(player)
    if not player or player:isDead() then return false end
    local num = player:getPlayerNum()
    if (num == 0 and not started) or ready[num] == player then return false end
    ready[num] = player
    return true
end

-- Los ajustes visuales son para personajes masculinos y sus eventos son comunes a todos: no
-- hay que apagarlos porque entre una jugadora si otro jugador los sigue usando.
function LXRB.otherMale(player)
    for num = 0, 3 do
        local other = num ~= player:getPlayerNum() and getSpecificPlayer(num) or nil
        if other and not other:isFemale() then return true end
    end
    return false
end

-- Cola para calibrar de a un personaje. Devuelve true si hay que enganchar el evento.
local calibrateQueue = {}
function LXRB.calibrateLater(player)
    calibrateQueue[#calibrateQueue + 1] = player
    return #calibrateQueue == 1
end

function LXRB.calibrating()
    return calibrateQueue[1]
end

function LXRB.calibrationDone()
    table.remove(calibrateQueue, 1)
    return #calibrateQueue == 0
end

-- El original refresca ISCharacterInfoWindow.instance, que es la ultima ventana creada.
function LXRB.refreshAvatar(player)
    local panel = getPlayerInfoPanel and getPlayerInfoPanel(player:getPlayerNum())
    if panel and panel.charScreen then panel.charScreen.refreshNeeded = true end
end

-- =====================================================================
-- Recalculo del cuerpo por mancha
-- =====================================================================

-- OnClothingUpdated salta con cada mancha de sangre o suciedad. El primer aviso se atiende en
-- el acto, igual que el original; los que lleguen dentro de la ventana se juntan en uno solo al
-- final. Asi un cambio de ropa se ve enseguida y una pelea no recalcula por golpe.
LXRB.COALESCE_MS = 250

function LXRB.coalesce(update)
    local lastRun, pending, hooked = {}, {}, false

    local function run(num, player)
        lastRun[num] = getTimestampMs()
        update(player)
    end

    -- El ajuste puede volver a avisar OnClothingUpdated y anotar otro pendiente mientras corre. Por
    -- eso el evento se suelta al final y solo si no quedo nadie: sacarlo antes y volver a ponerlo
    -- dentro del mismo OnTick hacia que el juego se saltara al siguiente de la lista.
    local function flush()
        local now, left = getTimestampMs(), false
        for num = 0, 3 do
            local player = pending[num]
            if player and now - lastRun[num] >= LXRB.COALESCE_MS then
                pending[num] = nil
                if getSpecificPlayer(num) == player and not player:isDead() then run(num, player) end
            end
        end
        for num = 0, 3 do left = left or pending[num] ~= nil end
        if not left then
            hooked = false
            Events.OnTick.Remove(flush)
        end
    end

    return function(player)
        -- sin datos todavia no hay cuerpo que ajustar: initBody lo arma completo al entrar
        if not player:getModData().RasBodyMod then return end
        if isClient() or isServer() or not player:isLocalPlayer() then return update(player) end
        local num = player:getPlayerNum()
        if not lastRun[num] or getTimestampMs() - lastRun[num] >= LXRB.COALESCE_MS then
            pending[num] = nil
            return run(num, player)
        end
        pending[num] = player
        if not hooked then
            hooked = true
            Events.OnTick.Add(flush)
        end
    end
end

-- =====================================================================
-- Sentarse, ejercicio y giro, por jugador
-- =====================================================================

-- El original se entera de que alguien se sienta solo por la opcion del menu contextual. Con mando
-- uno se sienta desde el menu radial del stick, que no pasa por ahi, y al levantarse miraba siempre
-- al jugador 1. Esto mira a cada uno: sirve para cualquier forma de sentarse.
local seated = {}
function LXRB.trackSitting(onStart, onEnd)
    Events.OnPlayerUpdate.Add(function(player)
        if player:isFemale() or not player:isLocalPlayer() then return end
        local num = player:getPlayerNum()
        -- al empezar a pararse el juego todavia lo da por sentado un momento
        local sits = player:isSitOnGround() and player:getAnimationStateName() ~= "getup"
        if sits == (seated[num] == player) then return end
        if sits then
            if not player:getModData().RasBodyMod then return end
            seated[num] = player
            onStart(player)
        else
            seated[num] = nil
            onEnd(player)
        end
    end)
end

-- Estado del ejercicio de cada uno. owner: la accion (character) o la ventana de ejercicios (player).
local exercises = {}
function LXRB.exercise(owner)
    local num = (owner.character or owner.player):getPlayerNum()
    exercises[num] = exercises[num] or { ending = false, stopped = false }
    return exercises[num]
end

-- El teclado es de quien no tiene mando. nil si todos juegan con mando.
function LXRB.keyboardPlayer()
    for num = 0, 3 do
        local player = getSpecificPlayer(num)
        if player and player:getJoypadBind() == -1 then return player end
    end
    return nil
end

-- Girar en el lugar con un toque corto. El original lo deduce de las teclas WASD; con mando se mira
-- si el personaje esta girando quieto. No cuenta el giro que queda al frenar despues de caminar.
LXRB.TAP_MS = 200
LXRB.TURN_MS = 655 -- lo que dura el giro, el mismo tiempo que usa el original
local turns = {}
function LXRB.trackTurning(isValid, equip)
    Events.OnPlayerUpdate.Add(function(player)
        if player:isFemale() or not player:isLocalPlayer() or player:getJoypadBind() == -1 then return end
        if SandboxVars.RasBodyMod.PerformanceMode then return end
        local data = player:getModData().RasBodyMod
        if not data then return end
        local num, now = player:getPlayerNum(), getTimestampMs()
        local t = turns[num]
        if not t then t = {}; turns[num] = t end
        local moving = player:isPlayerMoving()
        if moving then
            t.since = t.since or now
            if now - t.since >= LXRB.TAP_MS then t.walked = true end
        else
            t.since = nil
        end
        local turning = not moving and player:isTurning()
        if turning and not t.walked and not player:isAiming() and not player:isSneaking()
            and not player:isSitOnGround() and not player:getVehicle() then
            if t.untilMs then
                t.untilMs = now + LXRB.TURN_MS
            elseif data.PlayerMode == "default" and isValid(player) then
                t.untilMs = now + LXRB.TURN_MS
                data.PlayerMode = "turn"
                equip(player)
            end
        elseif not turning and not moving then
            t.walked = false
        end
        if t.untilMs and (now >= t.untilMs or t.walked) then
            t.untilMs = nil
            if data.PlayerMode == "turn" then
                data.PlayerMode = "default"
                equip(player)
            end
        end
    end)
end

-- =====================================================================
-- Menus con mando
-- =====================================================================

-- Le da el mando de ese jugador al menu que abrio `panel`, igual que hace el juego en los suyos.
function LXRB.focusMenu(panel, context)
    if not JoypadState.players[panel.playerNum + 1] or context.numOptions <= 1 then return end
    context.origin = panel
    context.mouseOver = 1
    setJoypadFocus(panel.playerNum, context)
end

-- El boton de vello va entre la barba y los libros, como se lo ve en la ficha.
function LXRB.addBodyHairRow(screen)
    if not screen.bodyHairButton then return end
    local rows, current = screen.joypadButtonsY, screen.joypadButtons
    screen:insertNewLineOfButtons(screen.bodyHairButton)
    local last = #rows
    if last > 1 then rows[last], rows[last - 1] = rows[last - 1], rows[last] end
    screen.joypadButtons = current
end

-- Los selectores del panel de vello, de arriba hacia abajo.
function LXRB.byHeight(combos)
    local list = {}
    for _, combo in pairs(combos or {}) do list[#list + 1] = combo end
    table.sort(list, function(a, b) return a:getY() < b:getY() end)
    return list
end

-- Con ra's Body la pantalla queda: avatar, personaje, vello, ropa. El juego no sabe del panel de vello.
function LXRB.linkCreationPanels(main)
    local hair = main.bodyHairPanel
    if not hair then return end
    local avatar, character, clothing, preset = main.avatarPanel, main.characterPanel, main.clothingPanel, main.presetPanel
    avatar.joypadNavigate = { right = character, down = preset, parent = main }
    character.joypadNavigate = { left = avatar, right = hair, down = preset, parent = main }
    hair.joypadNavigate = { left = character, right = clothing, down = preset, parent = main }
    clothing.joypadNavigate = { left = hair, down = preset, parent = main }
end

-- "Quitar todo" con X mientras el mando esta en la ropa.
function LXRB.removeAllWithX(panel, button)
    local gain, lose = panel.onGainJoypadFocus, panel.onLoseJoypadFocus
    button.joypadTextureWH = 20 -- el boton del autor es angosto: con el dibujo normal el texto se sale
    panel.onGainJoypadFocus = function(self, joypadData)
        gain(self, joypadData)
        self:setISButtonForX(button)
    end
    panel.onLoseJoypadFocus = function(self, joypadData)
        self:clearISButtonX()
        lose(self, joypadData)
    end
end
