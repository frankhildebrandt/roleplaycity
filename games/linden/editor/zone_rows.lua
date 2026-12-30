local Cloths = require("games.linden.character.cloths")
local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Fields = require("games.linden.editor.zone_fields")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Motifs = require("games.linden.closet.motifs")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local Zones = require("games.linden.closet.zones")

-- The drawing board of the tailor: the rows of a style, seen through one of the zones of its cut.
local Rows = {}
local names = {main = "Stoff", trim = "Besatz", accent = "Akzent", metal = "Beschläge",
               chestL = "Brust links", chestR = "Brust rechts", front = "Vorderkante", back = "Rücken"}
local original, bare = {"Original"}, {"Nichts"}
for i, motif in ipairs(Motifs) do original[i + 1], bare[i + 1] = motif[2], motif[2] end
Rows.names = names
local matching = {"Passend zum Hauptstoff", unpack(Fabrics.colors)}
local entries = {}

-- Rows are compared and reused between frames, so each one is built only once.
local function entry(id, create)
    entries[id] = entries[id] or create(id)
    return entries[id]
end

local function cloth(slot, zone)
    return entry(Fields.id(slot, zone, "cloth"), function(id)
        local labels = zone == "main" and Kinds.byField[slot].fabric and Fields.main or Cloths.names
        return {id, "Material", "stepper", labels, title = names[zone] .. " · Material", view = Motifs.places[zone] and zone,
                allows = function(value)
                    return labels[value] ~= nil and (value > #Cloths.names or Cloths.suits(zone, value))
                end}
    end)
end

local function color(slot, zone)
    return entry(Fields.id(slot, zone, "color"), function(id)
        return {id, "Farbe", "swatches", Fabrics.custom, matching, title = names[zone] .. " · Farbe", view = Motifs.places[zone] and zone}
    end)
end

local function pattern(slot)
    return entry(Fields.id(slot, "main", "print"), function(id)
        return {id, "Muster", "stepper", Fabrics.prints, title = "Stoff · Muster", fabric = {slot, "Print"},
                allows = function(value) return not Cloths.prints[value] end}
    end)
end

-- What the place offers depends on the cut, so every cut gets its own row.
local function motif(slot, cut, place)
    local key = Fields.id(slot, place, "motif")
    entries[key .. cut] = entries[key .. cut] or {
        key, "Motiv", "stepper", Zones.takes(slot, cut, place, Motifs.index.none) and original or bare,
        title = names[place] .. " · Motiv", view = place,
        allows = function(value) return value == 1 or Zones.takes(slot, cut, place, value - 1) end,
    }
    return entries[key .. cut]
end

local function plain(rows, count)
    local list = {title = rows.title, view = rows.view, pieces = rows.pieces, reset = rows.reset}
    for i = 1, count do list[i] = rows[i] end
    return list
end

-- The sewn slot and cut behind a section, or nil while nothing of it is worn.
local function sewn(look, section)
    local rows = Style[section]
    if rows.pieces or Slots.empty(look, rows[1][1]) then return end
    local slot, cut = Dressing.slot(rows[1][1], Dressing.value(look, rows[1][1]))
    if Finish.field[slot] then return slot, cut end
end

-- List the zones the worn cut offers. A single one needs no switch.
function Rows.zones(look, section)
    local slot, cut = sewn(look, section)
    local zones = {}
    for _, zone in ipairs(slot and Finish.zones or {}) do
        if zone[1] == "main" or Zones.has(slot, cut, zone[1]) then zones[#zones + 1] = zone[1] end
    end
    return zones
end

-- List the places for appliques the worn cut offers.
function Rows.places(look, section)
    local slot, cut = sewn(look, section)
    local places = {}
    for _, place in ipairs(slot and Finish.places or {}) do
        if Zones.has(slot, cut, place[1]) then places[#places + 1] = place[1] end
    end
    return places
end

-- Dye and cloth of an applique only matter once the tailor sews one on.
local function applique(rows, look, slot, cut, place)
    local list = plain(rows, 1)
    list[2] = motif(slot, cut, place)
    if Fields.value(look, list[2][1]) > 2 then list[3], list[4] = color(slot, place), cloth(slot, place) end
    return list
end

function Rows.of(look, section, zone)
    local rows, slot, cut = Style[section], sewn(look, section)
    local list = Slots.visible(look, section)
    if not slot then return list end
    -- Physical fabrics share one selector with the original main finish.
    for i = #list, 2, -1 do
        if list[i][1] == slot .. "Cloth" then table.remove(list, i) end
    end
    if Motifs.places[zone] and Zones.has(slot, cut, zone) then return applique(rows, look, slot, cut, zone) end
    if zone ~= "main" and Zones.has(slot, cut, zone) then
        list = plain(rows, 1)
        list[2], list[3] = color(slot, zone), cloth(slot, zone)
        return list
    end
    local kind = Kinds.byField[slot]
    for i = #list, 1, -1 do
        if list[i][1] == kind[3] then list[i] = pattern(slot) end
        if list[i][1] == kind[2] then table.insert(list, i + 1, cloth(slot, "main")) end
    end
    return list
end

return Rows
