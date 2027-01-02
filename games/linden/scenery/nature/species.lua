local Species = {forms = {}}
local sin, cos, abs = math.sin, math.cos, math.abs

-- Variants occupy disjoint ranges within each of the two collision classes.
-- The crown is widest at the belly, a share of the way from its base to the top.
-- The limbs of a vase all rise from the fork and spread towards the top. Leaves tell how dense the crown is.
local function family(kind, count, forms)
    local all = Species.forms[kind] or {}
    Species.forms[kind] = all
    for _, form in ipairs(forms) do
        form.kind, form.first, form.count = kind, all[0] and #all + 1 or 0, count
        form.vase, form.leaves = form.vase or 0, form.leaves or 1
        Species[form.name] = form
        for j = form.first, form.first + count - 1 do all[j] = form end
    end
end

family("broadleaf", 6, {
    {name = "lime",  height = 8.5, range = 4.5, width = 0.046, flex = 1.00,
     radius = 0.220, base = 0.36, lift = 0.20, limbs = 6, belly = 0.48},
    {name = "oak",   height = 8.6, range = 5.8, width = 0.060, flex = 0.80,
     radius = 0.265, base = 0.31, lift = 0.16, limbs = 7, belly = 0.48},
    {name = "birch", height = 8.2, range = 5.6, width = 0.034, flex = 1.18,
     radius = 0.175, base = 0.39, lift = 0.22, limbs = 5, belly = 0.45},
    {name = "beech", height = 9.8, range = 6.4, width = 0.047, flex = 0.94,
     radius = 0.245, base = 0.34, lift = 0.17, limbs = 7, belly = 0.48},
    {name = "alder", height = 7.8, range = 4.6, width = 0.043, flex = 1.08,
     radius = 0.201, base = 0.37, lift = 0.19, limbs = 6, belly = 0.45},
})

-- The street trees of Klint have the stems of the trees above, so nothing around them has to move.
family("broadleaf", 3, {
    {name = "zelkova", height = 8.5, range = 4.5, width = 0.046, flex = 0.96,
     radius = 0.262, base = 0.37, lift = 0.17, limbs = 7, belly = 0.60, vase = 0.8},
    {name = "plane",   height = 8.6, range = 5.8, width = 0.060, flex = 0.84,
     radius = 0.262, base = 0.36, lift = 0.20, limbs = 6, belly = 0.55, vase = 0.35},
    {name = "locust",  height = 8.2, range = 5.6, width = 0.034, flex = 1.16,
     radius = 0.245, base = 0.40, lift = 0.15, limbs = 6, belly = 0.58, vase = 0.6, leaves = 0.75},
    {name = "ginkgo",  height = 7.8, range = 4.6, width = 0.043, flex = 0.90,
     radius = 0.168, base = 0.34, lift = 0.16, limbs = 7, belly = 0.42, leaves = 0.85},
})

family("fir", 8, {
    {name = "spruce", height = 11.6, range = 9.0, width = 0.031, flex = 0.62,
     radius = 0.150, base = 0.22, lift = 0.22, limbs = 8, belly = 0.06},
    {name = "fir",    height = 12.3, range = 7.3, width = 0.038, flex = 0.56,
     radius = 0.158, base = 0.21, lift = 0.17, limbs = 7, belly = 0.08},
    {name = "pine",   height = 9.5,  range = 7.8, width = 0.037, flex = 0.72,
     radius = 0.143, base = 0.61, lift = 0.094, limbs = 6, belly = 0.48},
})

-- Every variant has its own picture for the distance, the firs behind the broadleaf trees.
function Species.picture(form, variant)
    return variant + (form.kind == "fir" and #Species.forms.broadleaf + 1 or 0)
end

-- Field edges follow the same contour as the colours of the terrain.
function Species.hedge(x, z)
    local shift = z * 0.19 + sin(z / 133) * 17 + sin(z / 23) * 2
    return shift + math.floor((x - shift) / 138 + 0.5) * 138
end

-- Continuous stands, glades and wind-exposed ridges extend across tile boundaries.
function Species.pick(biome, y, x, z, roll, mix)
    if biome == "rock" then
        if roll < 0.21 then return "boulder" end
        if roll < 0.21 + math.min(0.13, (330 - y) * 0.0016) then return "pine" end
    elseif biome == "sand" then
        if roll < 0.034 then return "boulder" end
    elseif biome == "field" then
        if abs(x - Species.hedge(x, z)) < 2.7 then
            if roll < 0.38 then return mix < 0.68 and "oak" or "lime" end
        elseif roll < 0.034 then
            return "bale"
        end
    elseif biome == "grass" or biome == "forest" then
        local stand = sin(x / 95 + z / 63) * cos(z / 72 - x / 44) + 0.5 * sin((x + z) / 39)
        local patch = 0.5 * sin(x / 27 - z / 34) + 0.5 * cos(z / 13 + x / 21)
        if biome == "forest" then
            if roll < 0.037 then return "boulder" end
            if roll > 0.86 + 0.14 * stand + 0.12 * patch then return end
            mix = mix + math.min(0.33, y / 570) + stand * 0.14
            if mix > 0.85 then return "spruce" end
            if mix > 0.62 then return "fir" end
            if mix > 0.46 then return "pine" end
            if mix > 0.20 then return "beech" end
            return patch > 0 and "birch" or "oak"
        end
        if roll < 0.012 then return "boulder" end
        if roll > 0.12 + stand * 0.16 + patch * 0.10 then return end
        if y < 3 then return mix < 0.64 and "alder" or "birch" end
        if mix < 0.18 then return "pine" end
        if mix < 0.48 then return "birch" end
        return stand > 0.35 and "oak" or "lime"
    end
end

return Species
