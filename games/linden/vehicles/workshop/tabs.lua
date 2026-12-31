local Tuning = require("games.linden.vehicles.tuning")
local Tabs = {}
local pages = {
    {title = "Lack", page = "palette", fields = {"paint"}},
    {title = "Akzent", page = "palette", fields = {"accent"}},
    {title = "Details", page = "palette", fields = {"trim"}},
    {title = "Felgen", page = "catalogue", fields = {"rim"}},
    {title = "Folie", page = "catalogue", fields = {"wrap"}},
    {title = "Dienst", page = "catalogue", fields = {"service"}},
    {title = "Motor", page = "parts", fields = {"motor", "chip", "charger", "exhaust"}},
    {title = "Antrieb", page = "parts", fields = {"gearbox", "gearing", "nitro", "brakes"}},
    {title = "Fahrwerk", page = "parts", fields = {"tyres", "strut"}},
    {title = "Aero", page = "parts", fields = {"spoiler", "kit"}},
    {title = "Licht", page = "parts", fields = {"pulse", "glow"}},
    {title = "Leistung", page = "sliders", fields = {"power", "pace", "ratio", "delay", "stop"}},
    {title = "Grip", page = "sliders", fields = {"hold", "balance", "press", "wind"}},
    {title = "Masse", page = "sliders", fields = {"heft", "centre", "spring", "height"}},
}

-- Only offer what fits the model.
function Tabs.list(spec)
    local list = {}
    for _, tab in ipairs(pages) do
        local fields = {}
        for _, key in ipairs(tab.fields) do
            if Tuning.takes(spec, key) then fields[#fields+1] = key end
        end
        if #fields > 0 then list[#list+1] = {title = tab.title, page = tab.page, fields = fields} end
    end
    return list
end

function Tabs.titles(list)
    local titles = {}
    for i, tab in ipairs(list) do titles[i] = tab.title end
    return titles
end

-- Every field in the order of the review.
Tabs.fields = {}
for _, tab in ipairs(pages) do
    for _, key in ipairs(tab.fields) do Tabs.fields[#Tabs.fields+1] = key end
end

return Tabs
