-- Furniture shared with Lindenholm stands in Klint with its English print. Each pair has the same size.
local Prints = {}
local police = {
    polizei_akten="kcpd_files",
    polizei_formular="kcpd_report",
    polizei_funkgeraet="kcpd_radio",
    polizei_lagebild="kcpd_board",
    polizei_notebook="kcpd_laptop",
    polizei_pinnwand="kcpd_notices",
    polizei_revierkarte="kcpd_map",
    polizei_schalter="kcpd_counter",
    polizei_wanduhr="kcpd_clock",
    polizei_empfang="restaurant_klingel",
}
-- Other offices get papers without a crest and flowers in place of the radio.
local office = {
    polizei_akten="klint_files",
    polizei_formular="klint_form",
    polizei_funkgeraet="krankenhaus_blumen",
    polizei_notebook="klint_laptop",
}

-- Return a view of the objects that swaps the given models wherever a shared layout names them.
local function view(objects,twins)
    local library = setmetatable({},{__index=function(_,id)
        local name = twins[id] or id
        return objects.library[name] or objects:define(name,{})
    end})
    return setmetatable({library=library},{__index=objects})
end

function Prints.police(objects) return view(objects,police) end
function Prints.office(objects) return view(objects,office) end

return Prints
