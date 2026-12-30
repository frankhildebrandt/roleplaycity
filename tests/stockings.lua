local Stockings = require("games.linden.character.stockings")
local Fabrics = require("games.linden.character.fabrics")

local texture = {}
local function skin(mesh)
    return {mesh = mesh, texture = texture, color = 0xe9c5af, kind = 1, variant = 0, transparent = false}
end

local function checkPart(part, name, look)
    assert(part.mesh == name and part.texture == texture and part.color == 0xe9c5af)
    assert(part.transparent == false and part.kind == 16)
    assert(part.accent == Fabrics.palette[look.stockingsColor])
    assert(part.variant < 0 and part.variant % 64 == 0)
    local fields = -part.variant / 64
    assert(fields % 32 + 32 * math.floor(fields / 1048576) + 1 == look.stockings)
    assert(math.floor(fields / 32) % 16 + 16 * (math.floor(fields / 131072) % 8) + 1 == look.stockingsPrint)
    assert(math.floor(fields / 512) % 2 + 1 == look.body)
    assert(math.floor(fields / 1024) % 8 + 1 == (look.stockingsWeave or 1))
    assert(math.floor(fields / 8192) % 16 + 1 == (look.stockingsCuff or 1))
end

-- A saved look with no stocking fields must be indistinguishable from an explicit opt-out.
for _, look in ipairs({{}, {stockings = 1}, {stockings = 0}, {stockings = 38}}) do
    local part = skin("legs")
    Stockings.fit(look, part, nil)
    assert(part.kind == 1 and part.accent == nil and part.variant == 0)
end

assert(Stockings.names[1] == "Keine Strümpfe" and #Stockings.names == 37 and #Stockings.cuffs == 16)
assert(#Stockings.weaves == 6 and #Fabrics.colors == 128 and #Fabrics.palette == 128 and #Fabrics.prints == 128)

local function checkWeaves(look, name)
    for weave = 1, #Stockings.weaves do
        look.stockingsWeave = weave
        local legs, feet = skin("legs"), skin(name)
        Stockings.fit(look, legs, feet)
        checkPart(legs, "legs", look)
        checkPart(feet, name, look)
    end
    return #Stockings.weaves
end

local count = 0
for body = 1, 2 do
    for _, cut in ipairs({36, 37}) do
        local look = {body = body, stockings = cut, stockingsColor = 3, stockingsPrint = 1}
        local legs, feet = skin("dressLegs"), skin("stockingFeet27")
        assert(Stockings.closedToe(cut) and not Stockings.tights(look))
        Stockings.fit(look, legs, feet, function() error("Unexpected relief on fitted knit") end, "dress")
        checkPart(legs, "dressLegs", look)
        checkPart(feet, "stockingFeet27", look)
    end
    for cut = 2, #Stockings.names do
        local look = {body = body, stockings = cut}
        -- The dye is a second shader input, independent of the weave, cuff and pattern bits.
        for color = 1, cut == 2 and #Fabrics.colors or 16 do
            for pattern = 1, #Fabrics.prints do
                look.stockingsColor, look.stockingsPrint = color, pattern
                for cuff = 1, #Stockings.cuffs do
                    look.stockingsCuff = cuff
                    count = count + checkWeaves(look, pattern % 2 == 0 and "ankles" or "feet")
                end
            end
        end
        local legs, feet = skin("legs"), skin("ankles")
        Stockings.fit(look, nil, nil)
        Stockings.fit(look, nil, feet)
        Stockings.fit(look, legs, nil)
        checkPart(legs, "legs", look)
        checkPart(feet, "ankles", look)
    end
end

-- Only stockings sewn for suspenders follow a belt, and only while it is worn.
local belt = {bra = 263, briefs = 283, stockings = 9, stockingsCuff = 15, stockingsColor = 4}
local held = Stockings.held(belt)
assert(held.stockings == 21 and held.stockingsCuff == 7 and held.stockingsColor == 4 and belt.stockings == 9)
for field, value in pairs({briefs = 5, bra = 338, stockings = 2, stockingsCuff = 6, duty = 1}) do
    local other = setmetatable({[field] = value}, {__index = belt})
    assert(Stockings.held(other) == other, field)
end

local shoe = {kind = 14, variant = 12}
local foot = skin("feet")
Stockings.fit({stockings = 3}, shoe, foot)
assert(shoe.kind == 14 and shoe.variant == 12 and shoe.accent == nil)
checkPart(foot, "feet", {body = 1, stockings = 3, stockingsColor = 1, stockingsPrint = 1})
print("PASS stockings | " .. count .. " fits, missing layers and original skin data")
