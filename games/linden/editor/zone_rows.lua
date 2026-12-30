local Cloths = require("games.linden.character.cloths")
local Dressing = require("games.linden.editor.dressing")
local Fabrics = require("games.linden.character.fabrics")
local Fields = require("games.linden.editor.zone_fields")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local Zones = require("games.linden.closet.zones")

-- The drawing board of the tailor: the rows of a style, seen through one of the zones of its cut.
local Rows = {}
local names = {main = "Stoff", trim = "Besatz", accent = "Akzent", metal = "Beschläge"}
local matching = {"Passend zum Hauptstoff", unpack(Fabrics.colors)}
local entries = {}

-- Rows are compared and reused between frames, so each one is built only once.
local function entry(id, create)
    entries[id] = entries[id] or create(id)
    return entries[id]
end

local function cloth(slot, zone)
    return entry(Fields.id(slot, zone, "cloth"), function(id)
        return {id, "Material", "stepper", Cloths.names, title = names[zone] .. " · Material",
                allows = function(value) return Cloths.suits(zone, value) end}
    end)
end

local function color(slot, zone)
    return entry(Fields.id(slot, zone, "color"), function(id)
        return {id, "Farbe", "swatches", Fabrics.custom, matching, title = names[zone] .. " · Farbe"}
    end)
end

local function pattern(slot)
    return entry(Fields.id(slot, "main", "print"), function(id)
        return {id, "Muster", "stepper", Fabrics.prints, title = "Stoff · Muster", fabric = {slot, "Print"},
                allows = function(value) return not Cloths.prints[value] end}
    end)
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

function Rows.of(look, section, zone)
    local rows, slot, cut = Style[section], sewn(look, section)
    local list = plain(rows, Slots.rows(look, section))
    if not slot then return list end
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
