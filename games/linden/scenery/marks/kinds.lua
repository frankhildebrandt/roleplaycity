local Terrain = require("games.linden.island.terrain")
local Underfoot = require("games.linden.island.underfoot")
local exposure = require("games.linden.island.exposure")

-- Keep the shape and matter numbers in step with shaders/tracks.vs and tracks.fs.
local Kinds = {
    shape = {sole = 0, foot = 1, tyre = 2},
    matter = {dent = 0, wet = 1, rubber = 2, dirt = 3},
}
local faint = 0.12
local soft = {
    sand = {step = 1, tyre = 0.9, life = 110, dust = 0.24, mud = 0.56},
    earth = {step = 0.55, tyre = 0.6, life = 90, stepLife = 70, dust = 0.36, mud = 0.92},
    lawn = {tyre = 0.45, life = 40, dust = 0, mud = 0.32},
    snow = {step = 1, tyre = 1, life = 240},
}

-- A tyre sends both the midpoint load and its falloff per metre so tracks.fs can recover the two ends.
function Kinds.transfer(mark, patch, open, wear)
    local amount = patch.amount or 0
    if amount < faint then return end
    local wet = patch.matter == Kinds.matter.wet
    local decay = wear * (wet and 0.20 or 0.42)
    patch.amount = amount * math.exp(-decay)
    if mark.shape == Kinds.shape.tyre then
        amount = math.sqrt(amount * patch.amount)
        if amount < faint then return end
        mark.falloff = decay / mark.length
    end
    local life = wet and (open and 45 or 70) or 95
    mark.matter, mark.strength, mark.life = patch.matter, amount, life * (0.4 + 0.6 * amount)
    mark.open = open and 1 or 0
end

-- A soaked road hides water prints but briefly shows the mud it rinses off.
local function rinse(mark, patch, moisture)
    if patch.matter == Kinds.matter.dirt then
        local distance = mark.shape == Kinds.shape.tyre and mark.length or 1
        Kinds.transfer(mark, patch, true, distance * (1 + 2 * moisture))
        if mark.matter then
            mark.strength = mark.strength * (1 - 0.4 * moisture)
            mark.life = mark.life * (1 - 0.75 * moisture)
            if patch.amount >= faint then return end
        end
    end
    patch.matter, patch.amount = Kinds.matter.wet, math.min(1, moisture * 1.4)
end

-- Snow on a pavement covers the stone. The swash wets a strip of beach even in sunshine.
local function surface(mark, snow)
    local x, y, z = mark.x, mark.y, mark.z
    if snow and Underfoot.snowy(x, z, y) then return soft.snow, 9 end
    local ground, above = Underfoot.soft(x, z, y)
    return soft[ground], above or y - Terrain.level(x, z)
end

-- A soft surface takes an impression and loads just the sole or tyre touching it.
-- Return false on hard ground where the previous contact can leave a trace.
function Kinds.pickup(mark, patch, moisture, snow)
    local kind, above = surface(mark, snow)
    if above < 0.22 then moisture = 1 end
    if not kind then
        if moisture < 0.45 then return false end
        rinse(mark, patch, moisture)
        return true
    end
    if kind == soft.snow then
        patch.matter, patch.amount = Kinds.matter.wet, 0.72
    else
        local dirt = kind.dust + (kind.mud - kind.dust) * moisture
        patch.amount = (patch.amount or 0) * 0.55
        if dirt > patch.amount then patch.matter, patch.amount = Kinds.matter.dirt, dirt end
    end
    local tyre = mark.shape == Kinds.shape.tyre
    local strength = tyre and kind.tyre or kind.step
    if strength then
        mark.matter, mark.strength = Kinds.matter.dent, strength
        mark.life = tyre and kind.life or kind.stepLife or kind.life
        mark.above, mark.exposure = above, above < 1.2 and exposure(mark.x, mark.z) or 0
    end
    return true
end

return Kinds
