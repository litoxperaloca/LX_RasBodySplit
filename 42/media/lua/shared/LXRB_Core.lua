--[[
    LX_RasBodySplit - nucleo (global LXRB)

    1) Cargador de parches: cada archivo de este mod que vive en la MISMA ruta que uno
       de ra's Body Mod lee el ORIGINAL instalado, aplica reemplazos literales
       verificados y ejecuta el resultado en memoria. Nada del autor se redistribuye ni
       se pisa en disco. Si el original cambia y un parche no encaja, ese parche se omite,
       se avisa en console.txt y el resto sigue andando. Si no esta activo, no hace nada.
    2) Ayudas de pantalla dividida que usan esos parches.
]]

LXRB = LXRB or {}
LXRB.TARGET_MOD = "rasBodyMod"
LXRB.VERSION = "1.0.0"
LXRB.report = LXRB.report or {}

local function log(text)
    print("[LXRB] " .. tostring(text))
end
LXRB.log = log

-- =====================================================================
-- Cargador de parches de texto
-- =====================================================================

-- El original instalado pero apagado tambien se puede leer: hay que mirar la lista de activos.
function LXRB.isTargetActive()
    local mods = getActivatedMods()
    return mods ~= nil and (mods:contains(LXRB.TARGET_MOD) or mods:contains("\\" .. LXRB.TARGET_MOD))
end

local function readModFile(modId, rel)
    local ok, reader = pcall(getModFileReader, modId, rel, false)
    if not ok or not reader then return nil end
    local lines = {}
    local line = reader:readLine()
    while line ~= nil do
        lines[#lines + 1] = line
        line = reader:readLine()
    end
    reader:close()
    return table.concat(lines, "\n") .. "\n"
end

local function escapePattern(s)
    return (string.gsub(s, "[%^%$%(%)%%%.%[%]%*%+%-%?]", function(c) return "%" .. c end))
end

-- Reemplazo literal (sin patrones). Devuelve texto nuevo y cantidad de reemplazos.
local function plainReplace(src, find, repl)
    local pat = escapePattern(find)
    local parts, pos, count = {}, 1, 0
    while true do
        local s, e = string.find(src, pat, pos)
        if not s then break end
        parts[#parts + 1] = string.sub(src, pos, s - 1)
        parts[#parts + 1] = repl
        pos = e + 1
        count = count + 1
    end
    parts[#parts + 1] = string.sub(src, pos)
    return table.concat(parts), count
end

-- Los parches con el mismo `group` dependen entre si: entran todos o ninguno.
local function applyPatches(src, patches)
    local text, applied, skipped, done = src, {}, {}, {}
    for index, p in ipairs(patches) do
        if not done[index] then
            local batch = { index }
            if p.group then
                for other = index + 1, #patches do
                    if patches[other].group == p.group then batch[#batch + 1] = other end
                end
            end
            local trial, problem = text, nil
            for _, i in ipairs(batch) do
                local q = patches[i]
                local changed, n = plainReplace(trial, q.find, q.repl)
                if n ~= (q.count or 1) then
                    problem = q.id .. " (encontrado " .. n .. ", esperado " .. (q.count or 1) .. ")"
                    break
                end
                trial = changed
            end
            for _, i in ipairs(batch) do
                done[i] = true
                if problem == nil then applied[#applied + 1] = patches[i].id end
            end
            if problem == nil then
                text = trial
            else
                skipped[#skipped + 1] = (p.group and ("grupo " .. p.group .. ": ") or "") .. problem
            end
        end
    end
    return text, applied, skipped
end
LXRB._applyPatches = applyPatches -- expuesto para las pruebas

-- rel: ruta dentro del original. Devuelve lo mismo que el original (sus modulos usan require).
function LXRB.LoadPatched(rel, patches)
    if not LXRB.isTargetActive() then return nil end
    local src = readModFile(LXRB.TARGET_MOD, rel)
    if not src then
        log("ERROR: no pude leer " .. rel .. " de " .. LXRB.TARGET_MOD .. " (archivo NO cargado)")
        return nil
    end
    local patched, applied, skipped = applyPatches(src, patches)
    local chunk, err = loadstring(patched, "@" .. LXRB.TARGET_MOD .. "/" .. rel)
    if not chunk then
        log("ERROR compilando " .. rel .. " parcheado: " .. tostring(err) .. " -> uso el ORIGINAL sin parches")
        applied = {}
        chunk, err = loadstring(src, "@" .. LXRB.TARGET_MOD .. "/" .. rel)
        if not chunk then
            log("ERROR compilando el original " .. rel .. ": " .. tostring(err))
            return nil
        end
    end
    LXRB.report[rel] = { applied = applied, skipped = skipped, total = #patches }
    log(rel .. ": " .. #applied .. "/" .. #patches .. " parches OK"
        .. (#skipped > 0 and (", OMITIDOS: " .. table.concat(skipped, "; ")) or ""))
    if LXRB.DRY_RUN then return nil end -- solo lo usan las pruebas offline
    return chunk()
end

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
    local lastRun, pending, waiting = {}, {}, 0

    local function run(num, player)
        lastRun[num] = getTimestampMs()
        update(player)
    end

    local function flush()
        local now = getTimestampMs()
        for num = 0, 3 do
            local player = pending[num]
            if player and now - lastRun[num] >= LXRB.COALESCE_MS then
                pending[num] = nil
                waiting = waiting - 1
                if waiting == 0 then Events.OnTick.Remove(flush) end
                if getSpecificPlayer(num) == player and not player:isDead() then run(num, player) end
            end
        end
    end

    return function(player)
        -- sin datos todavia no hay cuerpo que ajustar: initBody lo arma completo al entrar
        if not player:getModData().RasBodyMod then return end
        if isClient() or isServer() or not player:isLocalPlayer() then return update(player) end
        local num = player:getPlayerNum()
        if not lastRun[num] or getTimestampMs() - lastRun[num] >= LXRB.COALESCE_MS then
            if pending[num] then
                pending[num] = nil
                waiting = waiting - 1
                if waiting == 0 then Events.OnTick.Remove(flush) end
            end
            return run(num, player)
        end
        if not pending[num] then
            waiting = waiting + 1
            if waiting == 1 then Events.OnTick.Add(flush) end
        end
        pending[num] = player
    end
end
