local Layer = require("games.linden.tattoos.layer")
local Ink = require("games.linden.tattoos.codec")
local Nocturne = require("games.linden.tattoos.nocturne")
local Catalog = {groups = {}, bands = {}, names = {}, pages = {}, sizes = {}}

-- Keep the printed number of every released design, independent of the order of the buttons.
local function add(name, names, sizes, sheet)
    local group = {name = name, ids = {}, sheet = sheet}
    local page = #Catalog.groups + 1
    Catalog.groups[page] = group
    for i, label in ipairs(names) do
        local id = #Catalog.names + 1
        group.ids[i], Catalog.names[id], Catalog.pages[id] = id, label, page
        if Layer.canWrap(id) then Catalog.bands[#Catalog.bands+1] = id end
        if sizes then Catalog.sizes[id] = sizes[i] end
    end
end

local classic = {"Seefahrt", "Hafen", "Botanik", "Natur", "Punk", "Gothic", "Realismus", "Blackout"}
for page, name in ipairs(classic) do
    local book = page <= 4 and Ink.motifs or Nocturne
    local first = ((page-1)%4)*8+1
    add(name, {unpack(book, first, first+7)})
end
-- Each sheet packs ten consecutive runs of previews in catalogue order.
for _, name in ipairs({"atelier", "abgrund", "schicht", "betrieb", "revier", "kupferstille"}) do
    local sheet = {name = name, offset = #Catalog.names}
    for _, group in ipairs(require("games.linden.tattoos." .. name)) do
        add(group.name, group.motifs, group.sizes, sheet)
    end
    sheet.count = #Catalog.names - sheet.offset
end

return Catalog
