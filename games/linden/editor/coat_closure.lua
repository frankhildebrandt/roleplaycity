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

-- Re-read the current draft at activation. Inventory changes use the owner's wear path,
-- while a fitting in the editor participates in undo, redo and the normal save action.
function Closure.toggle(editor)
    local choice = Closure.choice(editor.draft)
    if not choice then return end
    if editor.sheet then return editor.sheet:wear(choice, "coatClosure") end
    editor:set("coatClosure", choice)
end

return Closure
