-- Furniture shared with Lindenholm stands in Klint with its English print. Each pair has the same size.
local twins = {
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

-- Return a view of the objects that swaps the models above wherever a shared layout names them.
return function(objects)
    local library = setmetatable({},{__index=function(_,id)
        local name = twins[id] or id
        return objects.library[name] or objects:define(name,{})
    end})
    return setmetatable({library=library},{__index=objects})
end
