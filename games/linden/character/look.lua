local Look = {fields = {}, limits = {}}

-- Each named morph has a pair of opposed targets on the rig.
Look.morphs = {
    "cheeks", "nose", "lips", "chin", "build", "fitness", "spacing", "bones", "depth", "width", "jaw",
    "tilt", "fold", "browHeight", "browTilt", "bridge", "tip", "noseLength", "ears", "mouthY", "corners",
    "chinHeight", "eyeSize",
}

-- Each pair fits in one URL-safe symbol. The first pair also supplies the camera and gaze.
local pairsBySlot = {
    {"body", 2, "height", 9}, {"hair", 11, "profile", 3}, {"age", 3, "skin", 6},
    {"eyes", 8, "brows", 5}, {"color", 9, "beard", 7}, {"dye", 8, "outfit", 7},
    {"glasses", 4, "pants", 8}, {"build", 9, "fitness", 7}, {"shape", 9, "spacing", 7},
    {"cheeks", 9, "bones", 7}, {"nose", 9, "depth", 7}, {"lips", 9, "width", 7},
    {"chin", 9, "jaw", 7}, {"tilt", 7, "fold", 7}, {"browHeight", 7, "browTilt", 7},
    {"bridge", 7, "tip", 7}, {"noseLength", 7, "ears", 7}, {"mouthY", 7, "corners", 7},
    {"chinHeight", 7, "freckles", 5}, {"beardColor", 10, "eyeSize", 5},
}
local alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local index = {}
for i = 1, #alphabet do index[alphabet:byte(i)] = i - 1 end
for _, pair in ipairs(pairsBySlot) do
    local a, n, b, m = unpack(pair)
    assert(n * m <= #alphabet and not Look.limits[a] and not Look.limits[b])
    Look.fields[#Look.fields + 1], Look.fields[#Look.fields + 2] = a, b
    Look.limits[a], Look.limits[b] = n, m
end

function Look.valid(code)
    if type(code) ~= "string" or #code ~= #pairsBySlot then return false end
    for i, pair in ipairs(pairsBySlot) do
        local value = index[code:byte(i)]
        if not value or value >= pair[2] * pair[4] then return false end
    end
    return true
end

function Look.size(code)
    local value = index[code:byte(1)]
    local steps = Look.limits.height
    return math.floor(value / steps) + 1, value % steps + 1
end

function Look.decode(code)
    assert(Look.valid(code), "Invalid character")
    local look = {}
    for i, pair in ipairs(pairsBySlot) do
        local value = index[code:byte(i)]
        look[pair[1]], look[pair[3]] = math.floor(value / pair[4]) + 1, value % pair[4] + 1
    end
    return look
end

function Look.encode(look)
    local symbols = {}
    for i, pair in ipairs(pairsBySlot) do
        local a, b = look[pair[1]], look[pair[3]]
        assert(a >= 1 and a <= pair[2] and a % 1 == 0, pair[1])
        assert(b >= 1 and b <= pair[4] and b % 1 == 0, pair[3])
        local slot = (a - 1) * pair[4] + b
        symbols[i] = alphabet:sub(slot, slot)
    end
    return table.concat(symbols)
end

function Look.neutral()
    local look = {}
    for _, key in ipairs(Look.fields) do look[key] = (Look.limits[key] + 1) / 2 end
    look.body, look.profile, look.age, look.skin, look.eyes = 1, 1, 1, 2, 1
    look.hair, look.color, look.beard, look.outfit, look.dye, look.glasses = 1, 2, 1, 1, 1, 1
    look.brows, look.pants, look.freckles, look.beardColor = 1, 1, 1, 1
    return look
end

-- Read the original 16 digits only from local profiles. Leave the v1 file untouched.
local legacy = {"body", "profile", "skin", "eyes", "hair", "color", "outfit", "dye",
                "shape", "cheeks", "nose", "lips", "chin", "age", "beard", "glasses"}
local oldLimits = {2, 3, 6, 4, 9, 7, 3, 6, 9, 9, 9, 9, 9, 3, 4, 4}

function Look.upgrade(code)
    if type(code) ~= "string" or #code ~= #legacy then return end
    local look = Look.neutral()
    for i, key in ipairs(legacy) do
        local value = code:byte(i) - 48
        if value < 1 or value > oldLimits[i] then return end
        look[key] = value
    end
    return Look.encode(look)
end

return Look
