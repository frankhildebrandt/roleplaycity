local Look = {}

-- The network and local profile use the same fixed-width selection, never an asset path.
Look.fields = {
    "body", "profile", "skin", "eyes", "hair", "color", "outfit", "dye",
    "shape", "cheeks", "nose", "lips", "chin", "age", "beard", "glasses",
}
Look.limits = {
    body = 2, profile = 3, skin = 6, eyes = 4, hair = 9, color = 7, outfit = 3, dye = 6,
    shape = 9, cheeks = 9, nose = 9, lips = 9, chin = 9,
    age = 3, beard = 4, glasses = 4,
}

local defaults = {"1113121165566222", "2132632255465111", "1351413167354241", "2224641356643314"}

function Look.default(id)
    return defaults[(id - 1) % #defaults + 1]
end

function Look.valid(code)
    if type(code) ~= "string" or #code ~= #Look.fields then return false end
    for i, key in ipairs(Look.fields) do
        local value = code:byte(i) - 48
        if value < 1 or value > Look.limits[key] then return false end
    end
    return true
end

function Look.decode(code)
    assert(Look.valid(code), "Invalid character")
    local look = {}
    for i, key in ipairs(Look.fields) do look[key] = code:byte(i) - 48 end
    return look
end

function Look.encode(look)
    local digits = {}
    for i, key in ipairs(Look.fields) do digits[i] = look[key] end
    local code = table.concat(digits)
    assert(Look.valid(code), "Invalid character")
    return code
end

return Look
