-- LX_RasBodySplit: lee el ORIGINAL de ra's Body Mod instalado
-- (media/lua/shared/ManageBodyShared/RasBodyModManageBodyIG.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en console.txt con el prefijo [LXRB].
-- Generado por gen_gunworks_rasbody_split.py: no editar a mano.
require "LXRB_Core"

return LXRB.LoadPatched("media/lua/shared/ManageBodyShared/RasBodyModManageBodyIG.lua", {
    {
        id = "avatar_del_jugador",
        count = 1,
        find = [=[
            if ISCharacterInfoWindow and ISCharacterInfoWindow.instance and ISCharacterInfoWindow.instance.charScreen then
                ISCharacterInfoWindow.instance.charScreen.refreshNeeded = true 
            end 
]=],
        repl = [=[
            LXRB.refreshAvatar(player)
]=],
    },
    {
        id = "juntar_manchas",
        count = 1,
        find = [=[
Events.OnClothingUpdated.Add(manageBody.onClothingUpdate)]=],
        repl = [=[
Events.OnClothingUpdated.Add(LXRB.coalesce(manageBody.onClothingUpdate))]=],
    },
})
