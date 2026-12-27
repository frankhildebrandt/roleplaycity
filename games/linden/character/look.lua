local Clothing = require("games.linden.character.clothing")
local Hair = require("games.linden.character.hair_catalog")
local symbols = require("games.linden.symbols")
local Look = {fields = {}, limits = {}}

-- Each named morph has a pair of opposed targets on the rig.
Look.morphs = {
    "cheeks", "nose", "lips", "chin", "build", "fitness", "spacing", "bones", "depth", "width", "jaw",
    "tilt", "fold", "browHeight", "browTilt", "bridge", "tip", "noseLength", "ears", "mouthY", "corners",
    "chinHeight", "eyeSize",
}

-- Keep the original order and limits for saved v2 profiles and seeded faces.
local v2 = {
    {"body", 2, "height", 9}, {"hair", 11, "profile", 3}, {"age", 3, "skin", 6},
    {"eyes", 8, "brows", 5}, {"color", 9, "beard", 7}, {"dye", 8, "outfit", 7},
    {"glasses", 4, "pants", 8}, {"build", 9, "fitness", 7}, {"shape", 9, "spacing", 7},
    {"cheeks", 9, "bones", 7}, {"nose", 9, "depth", 7}, {"lips", 9, "width", 7},
    {"chin", 9, "jaw", 7}, {"tilt", 7, "fold", 7}, {"browHeight", 7, "browTilt", 7},
    {"bridge", 7, "tip", 7}, {"noseLength", 7, "ears", 7}, {"mouthY", 7, "corners", 7},
    {"chinHeight", 7, "freckles", 5}, {"beardColor", 10, "eyeSize", 5},
}
for _, pair in ipairs(v2) do
    local a, n, b, m = unpack(pair)
    Look.fields[#Look.fields + 1], Look.fields[#Look.fields + 2] = a, b
    Look.limits[a], Look.limits[b] = n, m
end
Look.originalCount = #Look.fields
Look.limits.outfit = #Clothing.labels.outfit

-- Cut 12 is an escape in the original five-freckle slot. Existing codes remain byte-identical.
local extended = Look.limits.hair + 1
Look.limits.hair = #Hair.cuts
assert(Look.limits.hair < extended + 64)

-- Each group fits one URL-safe symbol. Only new cuts have a suffix.
local groups = {
    {"body", "height", "profile"}, {"age", "glasses", "brows"}, {"hair", "freckles"},
    {"beardColor", "eyeSize"}, {"eyes", "pants"}, {"color", "beard"}, {"dye", "outfit"},
}
for i = 8, 18 do groups[i] = {v2[i][1], v2[i][3]} end
groups[19] = {"chinHeight", "skin"}
for _, group in ipairs(Clothing.groups) do
    groups[#groups + 1] = group
    for _, key in ipairs(group) do
        Look.fields[#Look.fields + 1] = key
        Look.limits[key] = #Clothing.labels[key]
    end
end

local cosmetics = {{"lipstick", "eyeshadow"}, {"blush", "eyeliner", "lashes"}}
for _, group in ipairs(cosmetics) do
    groups[#groups + 1] = group
    for _, key in ipairs(group) do
        Look.fields[#Look.fields + 1] = key
        Look.limits[key] = #group == 2 and 8 or 4
    end
end

local combinations = {}
for i, group in ipairs(groups) do
    local n = 1
    for _, key in ipairs(group) do n = n * (key == "hair" and extended or Look.limits[key]) end
    assert(n <= 64, group[1])
    combinations[i] = n
end

function Look.valid(code)
    if type(code) ~= "string" or (#code ~= #groups and #code ~= #groups + 1) then return false end
    for i, count in ipairs(combinations) do
        local value = symbols.index[code:byte(i)]
        if not value or value >= count then return false end
    end
    local cut = math.floor(symbols.index[code:byte(3)] / Look.limits.freckles) + 1
    if cut ~= extended then return #code == #groups end
    local suffix = symbols.index[code:byte(#groups + 1)]
    return suffix ~= nil and extended + suffix <= Look.limits.hair
end

function Look.size(code)
    local value = math.floor(symbols.index[code:byte(1)] / Look.limits.profile)
    local steps = Look.limits.height
    return math.floor(value / steps) + 1, value % steps + 1
end

function Look.decode(code)
    assert(Look.valid(code), "Invalid character")
    local look = {}
    for i, group in ipairs(groups) do
        local value = symbols.index[code:byte(i)]
        for j = #group, 1, -1 do
            local key = group[j]
            look[key] = value % Look.limits[key] + 1
            value = math.floor(value / Look.limits[key])
        end
    end
    if look.hair == extended then look.hair = extended + symbols.index[code:byte(#code)] end
    return look
end

function Look.encode(look)
    local code = {}
    for i, group in ipairs(groups) do
        local value = 0
        for _, key in ipairs(group) do
            local n, limit = look[key], Look.limits[key]
            assert(n and n >= 1 and n <= limit and n % 1 == 0, key)
            if key == "hair" and n >= extended then
                code[#groups + 1], n = symbols[n - extended], extended
            end
            value = value * limit + n - 1
        end
        code[i] = symbols[value]
    end
    return table.concat(code)
end

function Look.neutral()
    local look = {}
    for i, key in ipairs(Look.fields) do
        look[key] = i <= Look.originalCount and (Look.limits[key] + 1) / 2 or 1
    end
    look.body, look.profile, look.age, look.skin, look.eyes = 1, 1, 1, 2, 1
    look.hair, look.color, look.beard, look.outfit, look.dye, look.glasses = 1, 2, 1, 1, 1, 1
    look.brows, look.pants, look.freckles, look.beardColor = 1, 1, 1, 1
    Clothing.defaults(look)
    return look
end

-- Older formats are accepted only from local storage.
local legacy = {"body", "profile", "skin", "eyes", "hair", "color", "outfit", "dye",
                "shape", "cheeks", "nose", "lips", "chin", "age", "beard", "glasses"}
local oldLimits = {2, 3, 6, 4, 9, 7, 3, 6, 9, 9, 9, 9, 9, 3, 4, 4}

function Look.upgrade(code)
    if type(code) ~= "string" then return end
    local look = Look.neutral()
    if #code == #v2 then
        for i, pair in ipairs(v2) do
            local value = symbols.index[code:byte(i)]
            if not value or value >= pair[2] * pair[4] then return end
            look[pair[1]], look[pair[3]] = math.floor(value / pair[4]) + 1, value % pair[4] + 1
        end
    elseif #code == #legacy then
        for i, key in ipairs(legacy) do
            local value = code:byte(i) - 48
            if value < 1 or value > oldLimits[i] then return end
            look[key] = value
        end
    else
        return
    end
    Clothing.defaults(look)
    return Look.encode(look)
end

return Look
