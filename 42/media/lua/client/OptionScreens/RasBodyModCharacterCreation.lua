-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/client/OptionScreens/RasBodyModCharacterCreation.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/client/OptionScreens/RasBodyModCharacterCreation.lua", {
    {
        id = "filas_del_panel_de_vello",
        group = "crear",
        count = 1,
        find = [=[
	for _,table1 in ipairs(self.parent.clothingWidgets) do
		self:insertNewLineOfButtons(table1[1], table1[2], table1[3], table1[4])
	end
]=],
        repl = [=[
	for _, combo in ipairs(LXRB.byHeight(self.parent.bodyHairCombo)) do self:insertNewLineOfButtons(combo) end
]=],
    },
    {
        id = "fila_que_exista",
        group = "crear",
        count = 1,
        find = [=[
		self.joypadIndexY = self.prevJoypadIndexY
]=],
        repl = [=[
		self.joypadIndexY = math.min(self.prevJoypadIndexY, #self.joypadButtonsY)
]=],
    },
    {
        id = "llegar_al_panel_de_vello",
        group = "crear",
        count = 1,
        find = [=[
local vanilla_create = CharacterCreationMain.create
]=],
        repl = [=[
local lxrbNavigate = CharacterCreationMain.onJoypadNavigateStart_Descendant
function CharacterCreationMain:onJoypadNavigateStart_Descendant(...)
    lxrbNavigate(self, ...)
    LXRB.linkCreationPanels(self)
end

local vanilla_create = CharacterCreationMain.create
]=],
    },
    {
        id = "quitar_todo_con_x",
        count = 1,
        find = [=[
     REMOVE_ALL = button
]=],
        repl = [=[
     REMOVE_ALL = button
     LXRB.removeAllWithX(self.clothingPanel, button)
]=],
    },
})
