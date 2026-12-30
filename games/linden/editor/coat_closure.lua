local Outfit = require("games.linden.character.outfit")
local Closure = {}

-- A slot or a shortcut can use the same choice. Nil means the worn layer has no control.
function Closure.choice(look)
    if Outfit.fastening(look) then return look.coatClosure == 2 and 1 or 2 end
end

function Closure.label(look)
    local choice = Closure.choice(look)
    if choice then return choice == 1 and "Jacke öffnen" or "Jacke schließen" end
end

-- Re-read the current draft at activation. The change takes part in undo, redo and saving.
function Closure.toggle(editor)
    local choice = Closure.choice(editor.draft)
    if choice then editor:set("coatClosure", choice) end
end

return Closure
