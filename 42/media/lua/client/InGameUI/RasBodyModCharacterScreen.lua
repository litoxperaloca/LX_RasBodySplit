-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/InGameUI/RasBodyModCharacterScreen.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/InGameUI/RasBodyModCharacterScreen.lua", {
    {
        id = "vello_con_mando",
        count = 1,
        find = [=[
local vanilla_beardMenu = ISCharacterScreen.beardMenu
]=],
        repl = [=[
local lxrbInitJoypad = ISCharacterScreen.initJoypadButtons
function ISCharacterScreen:initJoypadButtons(...)
    lxrbInitJoypad(self, ...)
    LXRB.addBodyHairRow(self)
end

local vanilla_beardMenu = ISCharacterScreen.beardMenu
]=],
    },
    {
        id = "barba_corta_con_mando",
        count = 1,
        find = [=[
                      self:addTooltip(option, getText("UI_rasBodyMod_RequireRazor"))
                end
          end
     end
]=],
        repl = [=[
                      self:addTooltip(option, getText("UI_rasBodyMod_RequireRazor"))
                end
                LXRB.focusMenu(self, context)
          end
     end
]=],
    },
})
