local Torso = require("games.linden.character.torso")
local Collection = require("games.linden.character.collection")
local BodyHair = require("games.linden.character.body_hair")
local Materials = require("games.linden.character.materials")
local Clothing = require("games.linden.character.clothing")
local Hair = require("games.linden.character.hair_catalog")
local Beards = require("games.linden.character.beard_catalog")
local Details = require("games.linden.character.details")
local Face = require("games.linden.character.face")
local Finish = require("games.linden.closet.finish")
local Cosmetics = require("games.linden.character.cosmetics")
local Dyes = require("games.linden.character.dyes")
local symbols = require("games.linden.symbols")
local newTable = require("table.new")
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

-- Cut 12 is an escape in the original five-freckle slot and adds a symbol. From cut 75 on, a second one follows.
local extended, again = Look.limits.hair + 1, 63
Look.limits.hair = #Hair.cuts
assert(Look.limits.hair < extended + again + 64)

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
        Look.limits[key] = #Cosmetics.labels[key]
    end
end

-- Every later feature has a symbol of its own, in this order. Append new ones so that shorter codes stay valid.
local details = {
    "chest", "bust", "neckline", "bustL", "bustR", "liftL", "liftR", "cleavage",
    "dress", "dressColor", "dressPrint", "bra", "braColor", "braPrint", "briefs", "briefsColor", "briefsPrint",
    "stockings", "stockingsColor", "stockingsPrint", "top", "topColor", "topPrint", "bottom", "bottomColor",
    "bottomPrint", "coat", "coatColor", "coatPrint", "costume", "costumeColor", "costumePrint", "swim", "swimColor",
    "swimPrint", "stockingsWeave", "shoeCut", "shoeColor", "shoeAccent", "stockingsCuff", "beardCut",
    "swimTop", "swimTopColor", "swimTopPrint", "swimBottom", "swimBottomColor", "swimBottomPrint",
    "jacketColor", "jacketPrint", "shirtPrint", "trousersPrint", "lowerPrint", "socksPrint", "glovesPrint",
    "shirtMotif", "topMotif", "shorts", "shortsColor", "shortsPrint",
    "vest", "vestColor", "vestPrint",
    "fullness", "belly", "hipWidth", "glutes", "thighSize", "armSize", "thighGap", "calfSize",
}
for i = Collection.released + 1, #Collection.fields - #Collection.fits do details[#details + 1] = Collection.fields[i] end
for _, group in ipairs({BodyHair.fields, Collection.alterations, Collection.layers, Collection.fits, Details.late}) do
    for _, key in ipairs(group) do details[#details + 1] = key end
end
local neutral = {}
local function detail(key, limit, default)
    assert(limit <= 1024, key)
    Look.limits[key], neutral[key] = limit, default
end
for _, field in ipairs(Torso.fields) do detail(unpack(field)) end
for _, key in ipairs(Collection.fields) do detail(key, #Collection.labels[key], 1) end
for _, key in ipairs(BodyHair.fields) do detail(key, #BodyHair.labels[key], 1) end
for _, key in ipairs(Collection.alterations) do detail(key, Materials.limit(key), 1) end
for _, key in ipairs(Collection.layers) do detail(key, #Collection.labels[key], 1) end
for _, key in ipairs(Dyes.fields) do detail(key, #Dyes.labels[key], 1) end
detail("eyeStyle", #Cosmetics.labels.eyeStyle, 1)
for _, field in ipairs(Cosmetics.fields) do detail(field[1], #Cosmetics.labels[field[1]], 1) end
detail("beardCut", #Beards.cuts - Beards.original + 1, 1)
for _, key in ipairs(Face.fields) do detail(key, Face.limits[key], Face.neutral[key]) end
for _, key in ipairs(details) do
    assert(neutral[key], key)
    Look.fields[#Look.fields + 1] = key
end

local codec = Details.new(details, Look.limits, neutral)
local function radix(key)
    return Details.base[key] or Look.limits[key]
end
local combinations, maskGroup, maskStride = {}
for i, group in ipairs(groups) do
    local n = 1
    for _, key in ipairs(group) do n = n * (key == "hair" and extended or radix(key)) end
    assert(n <= 64, group[1])
    combinations[i] = n
    if group[1] == "mask" then maskGroup, maskStride = i, n / radix("mask") end
end

-- Return an escaped cut and the position of its last symbol.
local function readHair(code)
    local at = #groups + 1
    local n = symbols.index[code:byte(at)]
    if n ~= again then return n and extended + n, at end
    n = symbols.index[code:byte(at + 1)]
    return n and extended + again + n, at + 1
end

-- Return the complete look of a valid code, which ends with the last detail that is not neutral.
local function parse(code)
    if type(code) ~= "string" or #code < #groups then return end
    for i, count in ipairs(combinations) do
        local value = symbols.index[code:byte(i)]
        if not value or value >= count then return end
    end
    local cut = math.floor(symbols.index[code:byte(3)] / Look.limits.freckles) + 1
    local base, hair = #groups, nil
    if cut == extended then
        hair, base = readHair(code)
        if not hair or hair > Look.limits.hair then return end
    end
    -- Include the two low bits when validating a partially filled block of mask IDs.
    local mask = math.floor(symbols.index[code:byte(maskGroup)] / maskStride)
    local look = newTable(0, #Look.fields + #Finish.fields)
    if not codec.read(code, base, look, mask) then return end
    for i, group in ipairs(groups) do
        local value = symbols.index[code:byte(i)]
        for j = #group, 1, -1 do
            local key = group[j]
            local size = radix(key)
            -- The details already hold the high part of a grown catalogue or the fraction of a facial slider.
            local rest = Details.base[key] and (look[key] - 1) * size or Details.refined[key] and look[key] or 0
            look[key] = rest + value % size + 1
            if Details.refined[key] and look[key] > Look.limits[key] then return end
            value = math.floor(value / size)
        end
    end
    look.hair = hair or look.hair
    return look
end

function Look.valid(code)
    if type(code) ~= "string" then return false end
    local cuts = Finish.read(code)
    return cuts ~= nil and parse(cuts) ~= nil
end

function Look.size(code)
    local value = math.floor(symbols.index[code:byte(1)] / Look.limits.profile)
    local steps = Look.limits.height
    return math.floor(value / steps) + 1, value % steps + 1
end

function Look.decode(code)
    local finishes = {}
    local look = parse(assert(Finish.read(code, finishes), "Invalid character"))
    assert(look, "Invalid character")
    for key, value in pairs(finishes) do look[key] = value end
    return look
end

-- The head of the code holds whole steps. The codec stores and checks what lies between them.
local function choice(look, key)
    local n = look[key]
    if n and Details.refined[key] then n = math.floor(n) end
    assert(n and n >= 1 and n <= Look.limits[key] and n % 1 == 0, key)
    return n
end

function Look.encode(look)
    local code = {}
    for i, group in ipairs(groups) do
        local value = 0
        for _, key in ipairs(group) do
            local n = choice(look, key)
            if key == "hair" and n >= extended then
                local rest = n - extended
                code[#groups + 1] = rest < again and symbols[rest] or symbols[again] .. symbols[rest - again]
                n = extended
            end
            local base = radix(key)
            value = value * base + (n - 1) % base
        end
        code[i] = symbols[value]
    end
    return codec.write(code, look) .. Finish.write(look)
end

function Look.neutral()
    local look = {}
    for i, key in ipairs(Look.fields) do
        look[key] = i <= Look.originalCount and (Look.limits[key] + 1) / 2 or neutral[key] or 1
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
