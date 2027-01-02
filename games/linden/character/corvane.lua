local Torso = require("games.linden.character.torso")

-- Corvane sells underwear, bodies and nightwear in Klint. Each series file lists its cuts per wardrobe slot as
-- {cut, name, category, occasion, color = 1, print = 1, price = cents, opening = metres or "cups",
-- suspenders = true, hem = millimetres}. "suspenders" joins stockings with a suspender cuff to the clips.
-- "hem" is the lowest point of a long leg on the taller rig.
local series = {"bras", "soft", "slips", "shorts", "active", "bodies", "nightgowns", "lounge",
                "lace", "garters", "corsages", "negligees", "underboob", "cutouts", "crops"}
local packs = 5
local Corvane = {cuts = {bra = {}, briefs = {}, dress = {}, top = {}, bottom = {}, coat = {}}}

-- scripts/characters/corvane/build.py spreads the consecutive cuts of each slot evenly over five libraries.
for _, name in ipairs(series) do
    for slot, rows in pairs(require("games.linden.character.corvane." .. name)) do
        for i, row in ipairs(rows) do
            local cut = row[1]
            assert(row.price and row.price % 1 == 0, row[2])
            assert(cut == rows[1][1] + i - 1 and not Corvane.cuts[slot][cut], name .. " " .. cut)
            row.series, row.name, row.category, row.occasion = name, row[2], row[3], row[4]
            if row.opening == "cups" then row.opening = Torso.cups end
            row.pack = "corvane-" .. name .. "-" .. (1 + math.floor((i - 1) * packs / #rows))
            Corvane.cuts[slot][cut] = row
        end
    end
end

-- These cuts carry the same bust morphs as torsoBare.
function Corvane.sculpted(body, slot, cut)
    local row = Corvane.cuts[slot][cut]
    if body == 2 and row and (row.series == "underboob" or row.series == "cutouts" or row.series == "crops") then return 1 end
end

-- A one-piece fills the bra slot and brings its own lower half.
function Corvane.body(cut)
    local row = Corvane.cuts.bra[cut]
    return row ~= nil and (row.series == "bodies" or row.series == "corsages")
end

-- Tell whether a visible belt or bodice offers clips for stockings.
function Corvane.suspenders(look)
    if look.duty or (look.swim or 1) > 1 or (look.swimBottom or 1) > 1 then return false end
    local slot = Corvane.body(look.bra) and "bra" or "briefs"
    local row = Corvane.cuts[slot][look[slot]]
    return row ~= nil and row.suspenders == true
end

-- Report the hem of the cut that covers the legs, either as underwear or as pyjamas.
function Corvane.hem(look, slot)
    if slot == "briefs" and Corvane.body(look.bra) then slot = "bra" end
    local row = Corvane.cuts[slot] and Corvane.cuts[slot][look[slot]]
    return row and row.hem
end

-- A short top uses the matching trim for the waistband of the trousers below it.
function Corvane.midriff(cut)
    local row = Corvane.cuts.top[cut]
    return row ~= nil and row.midriff == true
end

-- Some tops have a lining that stays opaque for every fabric.
function Corvane.cups(cut)
    local row = Corvane.cuts.top[cut]
    return row ~= nil and row.cups == true
end

-- Copy one property of every cut into the table of its slot.
function Corvane.extend(slot, property, target)
    for cut, row in pairs(Corvane.cuts[slot]) do
        assert(target[cut] == nil, slot .. cut)
        target[cut] = row[property]
    end
end

return Corvane
