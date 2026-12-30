local Details = require("games.linden.character.details")
local Face = require("games.linden.character.face")
local Look = require("games.linden.character.look")
local Templates = require("games.linden.editor.templates")

-- Both bodies store a visible change for either end of every slider.
local movements = 0
for index, body in ipairs({"male", "female"}) do
    local rig = Rig.new("assets/characters/" .. body .. ".glb")
    for _, key in ipairs(Face.fields) do
        for value = 1, Look.limits[key], Look.limits[key] - 1 do
            if value ~= Face.neutral[key] then
                local targets = Face.bind({}, {body = index, [key] = value})
                assert(next(targets) and rig:field(targets), key)
                movements = movements + 1
            end
        end
    end
end
assert(movements == 2 * 150)
assert(Face.key(Look.neutral()) == "" and not Face.field(Look.neutral()))

-- Fractions survive the compact code, alone and in any combination.
local faces = {}
for _, list in ipairs({Face.fields, Face.refined}) do
    for _, key in ipairs(list) do faces[#faces + 1] = key end
end
local random = 5
local function draw(limit)
    random = (random * 48271) % 2147483647
    return random % limit
end
for _ = 1, 600 do
    local look = Look.neutral()
    for _, key in ipairs(faces) do
        if draw(3) == 0 then look[key] = 1 + draw((Look.limits[key] - 1) * 16 + 1) / 16 end
    end
    local code = Look.encode(look)
    local restored = Look.decode(code)
    for _, key in ipairs(Look.fields) do assert(restored[key] == look[key], key) end
    assert(Look.encode(restored) == code and #code <= Details.longest)
end
for _, code in ipairs(Templates.codes) do
    if code ~= "" then assert(Look.encode(Look.decode(code)) == code) end
end

-- A step between two values never exceeds the end of the slider.
for _, key in ipairs(faces) do
    local look = Look.neutral()
    look[key] = Look.limits[key] + 1 / 16
    assert(not pcall(Look.encode, look), key)
end

-- The dice stay close to a natural face and keep everything else.
for _ = 1, 100 do
    local look, before = Look.neutral(), Look.neutral()
    Face.vary(look, math.random)
    assert(Look.valid(Look.encode(look)) and Face.key(look) ~= "")
    for _, key in ipairs(Look.fields) do
        local range = Face.neutral[key] and (key:find("^head") and 2 or 1.5) or 0
        assert(math.abs(look[key] - before[key]) <= range, key)
    end
end
