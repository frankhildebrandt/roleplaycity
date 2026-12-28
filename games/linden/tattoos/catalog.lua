local Layer = require("games.linden.tattoos.layer")
local Ink = require("games.linden.tattoos.codec")
local Nocturne = require("games.linden.tattoos.nocturne")
local Atelier = require("games.linden.tattoos.atelier")
local Abgrund = require("games.linden.tattoos.abgrund")
local Catalog = {groups = {}, bands = {}, names = {}, pages = {}, sizes = {}}

-- Keep the printed number of every released design, independent of the order of the buttons.
local function add(name, names, sizes)
    local group = {name = name, ids = {}}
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
for _, book in ipairs({Atelier, Abgrund}) do
    for _, group in ipairs(book) do add(group.name, group.motifs, group.sizes) end
end

return Catalog
