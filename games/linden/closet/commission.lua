local Clothing = require("games.linden.character.clothing")
local Fabrics = require("games.linden.character.fabrics")
local Finish = require("games.linden.closet.finish")
local Name = require("games.linden.closet.name")
local Harness = require("games.linden.character.harness")
local Materials = require("games.linden.character.materials")
local Piece = require("games.linden.closet.piece")
local Prices = require("games.linden.closet.catalog.prices")
local Underwear = require("games.linden.character.underwear")
local Zones = require("games.linden.closet.zones")

-- The tailor sews one new piece at a time. The same rules guide the drawing board and the server.
local Commission = {limit = 200}

local bought = {eyewear = true, glasses = true, mask = true, neck = true, wristL = true, earL = true, ringL1 = true}

-- Glasses, masks and jewellery are not sewn. They come from the shops.
function Commission.sews(kind)
    return not bought[kind.key]
end

-- Offer a plain first name such as "Kurzblazer in Nachtblau".
function Commission.suggest(content)
    local kind, fields = Piece.decode(content)
    local cut = Name.cut(kind, fields):match("([^·]+)$"):match("^%s*(.-)%s*$")
    local field = kind[2]
    local custom = Clothing.labels[field] == Fabrics.colors and 0 or 1
    local dye = field and field:find("Color$") and Fabrics.colors[(fields[field] or 1) - custom]
    local name = dye and not cut:find(" in ", 1, true) and cut .. " in " .. dye or cut
    return Name.clean(name) and name or cut
end

-- The main cloth, its sheerness and both lining choices share one surcharge.
local function material(kind, fields)
    if not kind.fabric then return false end
    for i = kind.fabric, #kind do
        if fields[kind[i]] ~= 1 then return true end
    end
    return false
end

-- Compare with the shop's design. Strap colour and finish share one area, fittings are separate.
local function harnessChanges(fields)
    local original = Harness.cuts[fields.harness]
    local straps = fields.harnessColor ~= original.color or fields.harnessFinish ~= original.finish
    local fittings = fields.harnessMetal ~= original.metal
    return (straps and 1 or 0) + (fittings and 1 or 0)
end

-- Return the price and kind, or nil when the cut cannot carry these choices.
function Commission.price(content)
    local kind, fields = Piece.decode(content)
    if not kind or not Commission.sews(kind) then return end
    if kind.key == "harness" then return Prices.tailor(kind, fields.harness, harnessChanges(fields)), kind end
    local code, count = fields[Finish.field[kind.key]], 0
    local finish = code and Finish.decode(code) or {}
    if (fields.braHipCover or 1) > 1 and not Underwear.body(fields) then return end
    -- Read historical pieces but never sell an outer cover that has no visible effect.
    for i = kind.fabric or #kind + 1, #kind do
        local lining = Materials.lined[kind[i]]
        if lining and not Materials.foundation[lining.slot] and fields[kind[i]] > 1 then return end
    end
    if not finish.main and material(kind, fields) then count = count + 1 end
    for part, choice in pairs(finish) do
        if not Zones.allows(kind.key, fields[kind.key], part, choice) then return end
        count = count + 1
    end
    return Prices.tailor(kind, fields[kind.key], count), kind
end

function Commission.read(maker, subject)
    local content, name = subject:match("^(%S+) (.+)$")
    if not content or not Name.clean(name) then return end
    local price = Commission.price(content)
    if price then return {content = content, maker = maker, name = name}, price end
end

return Commission
