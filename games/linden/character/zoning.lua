local Appliques = require("games.linden.character.appliques")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Palette = require("games.linden.palette")
local Underwear = require("games.linden.character.underwear")

-- Tell the renderer which zone every garment mesh shows and what the tailor made of it.
local Zoning = {}
-- Mesh name before its number, the slots it may belong to and the zone of its plain cloth.
local owners = {
    coat = {{"coat"}, "main"}, openCoat = {{"coat"}, "main"}, jacket = {{"jacket"}, "main"},
    vest = {{"vest"}, "main"}, dress = {{"dress"}, "main"}, dressBandeau = {{"dress"}, "main"},
    dressMandarin = {{"dress"}, "main"}, dressOrnament = {{"dress"}, "accent"},
    costume = {{"costume"}, "main"}, costumeAccent = {{"costume"}, "trim"},
    swim = {{"swim"}, "main"}, swimEdge = {{"swim"}, "trim"},
    swimTop = {{"swimTop"}, "main"}, swimTopEdge = {{"swimTop"}, "trim"},
    swimBottom = {{"swimBottom"}, "main"}, swimBottomEdge = {{"swimBottom"}, "trim"},
    top = {{"top"}, "main"}, streetLaceEyelets = {{"top"}, "metal"},
    bottom = {{"bottom"}, "main"}, shorts = {{"shorts", "bottom"}, "main"}, overShorts = {{"shorts"}, "main"},
    skirt = {{"skirt"}, "main"}, bra = {{"bra"}, "main"}, braTrim = {{"bra"}, "trim"},
    briefs = {{"briefs"}, "main"}, briefsTrim = {{"briefs"}, "trim"}, armwear = {{"armwear"}, "main"},
    streetLowBelt = {{"bottom"}, "trim"}, streetMiniBelt = {{"bottom"}, "trim"},
}
for _, name in ipairs({"Biker", "College", "Frill", "Hood", "Lace", "Race", "Vinyl"}) do
    owners["topStreet" .. name] = owners.top
end
for _, name in ipairs({"Jeans", "Low", "Mini", "Ripped", "Shorts"}) do owners["street" .. name] = owners.bottom end

local decoded = {}

-- Return the slots and the zone of the plain cloth, or nothing for a mesh the tailor never changes.
function Zoning.owner(name)
    local owner = owners[name:match("^%a+")]
    if owner then return owner[1], owner[2] end
end

local function decode(code)
    decoded[code] = decoded[code] or Finish.decode(code)
    return decoded[code]
end

-- Colour 0 follows the main cloth of the piece.
local function dye(look, slot, choice)
    return Palette.palette[choice.color > 0 and choice.color or look[Kinds.byField[slot][2]]]
end

-- List the changed zones as {index, dye, cloth}. The plain cloth of a separate edge takes its dye as a whole.
local function tailor(part, look, slot, base)
    local finish = decode(look[Finish.field[slot]])
    part.zones = {}
    for i, zone in ipairs(Finish.zones) do
        local choice = finish[i == 1 and base or zone[1]]
        if choice then
            local rgb = dye(look, slot, choice)
            part.zones[#part.zones + 1] = {i, rgb, choice.cloth}
            if i == 1 and base ~= "main" then part.color = rgb end
        end
    end
    for i, place in ipairs(base == "main" and Finish.places or {}) do
        local choice = finish[place[1]]
        if choice then part.zones[#part.zones + 1] = {#Finish.zones + i, dye(look, slot, choice), choice.cloth} end
    end
end

local function finished(look, name)
    if look.duty or look.studio then return end
    local slots, base = Zoning.owner(name)
    -- A bodysuit owns the exposed waistband and the lower half, even with other briefs underneath.
    if name:find("^bodywaist") then
        slots, base = owners.bra[1], "main"
    elseif slots and slots[1] == "briefs" and Underwear.body(look) then
        slots = owners.bra[1]
    end
    for _, slot in ipairs(slots or {}) do
        if look[Finish.field[slot]] then return slot, base end
    end
end

-- The appliques belong to the mesh itself. The tag keeps it apart from the untouched cut in the cache.
function Zoning.appliques(look, name)
    local slot, base = finished(look, name)
    if base ~= "main" then return end
    return Appliques.of(decode(look[Finish.field[slot]]), slot, look[slot], look.body)
end

-- Mark a garment part with the choices of the piece it belongs to.
function Zoning.apply(part, look, name)
    local slot, base = finished(look, name)
    if slot then tailor(part, look, slot, base) end
end

return Zoning
