local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Torso = require("games.linden.character.torso")
local rigs, count = {}, 0
local animated = {"blink1", "speech", "smile", "brow"}

-- A fit must use the requested rig and morphs even when a cached mesh changes colour.
local function rig(path)
    assert(not rigs[path])
    local function part(_, name, targets, animation)
        assert(animation == animated)
        return {name = name, shape = targets.shape, path = path}
    end
    rigs[path] = {part = part}
    return rigs[path]
end

local env = setmetatable({Rig = {new = rig}}, {__index = _G})
local Tops = setfenv(assert(loadfile("games/linden/character/tops.lua")), env)()
assert(#Tops.names == 25 and Tops.names[1] == "Standardoberteil")
assert(#Fabrics.palette == #Fabrics.colors and #Fabrics.prints == 16)
local labels = {}
for _, label in ipairs(Tops.names) do
    assert(label ~= "" and not labels[label])
    labels[label] = true
end
for _, look in ipairs({{}, {top = 1}, {top = 0}, {top = 26}}) do Tops.fit(look) end
assert(next(rigs) == nil)

local function check(look, path)
    local shape = look.build .. look.fitness
    local targets = {shape = shape}
    local parts, texture, mesh
    local function lowerSkin() return texture end
    local function add(name, file, kind, color, fit, library)
        assert(name == "top" .. look.top and fit == shape and library == rigs[path])
        assert(file == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.topColor])
        parts[#parts + 1] = {mesh = library:part(name, targets, animated)}
        return parts[#parts]
    end
    for dye = 1, #Fabrics.colors do
        look.topColor, texture = dye, {}
        for pattern = 1, #Fabrics.prints do
            look.topPrint = pattern
            parts = {{kind = 1, color = 0xe9c5af}}
            Tops.fit(look, add, parts, targets, animated, lowerSkin)
            local cloth, trim = parts[2], parts[3]
            assert(#parts == 3 and cloth.variant == pattern and not cloth.transparent)
            assert(trim.texture == texture and trim.kind == 1 and trim.color == parts[1].color)
            assert(trim.variant == 0 and trim.transparent == false)
            assert(trim.mesh.name == "topTrim" .. look.top and trim.mesh.path == path)
            assert(trim.mesh.shape == shape and (not mesh or trim.mesh == mesh))
            mesh = trim.mesh
            count = count + 1
        end
    end
end

-- Changing the old trousers must replace just the exposed waist and keep both torso sides in the key.
local function waistbands(body)
    local look = Look.neutral()
    look.body, look.height, look.build, look.fitness = body, 9, 1, 7
    look.top, look.outfit, look.chest, look.bust = 8, 8, 5, 7
    look.bustL, look.bustR, look.liftL, look.liftR = 1, 5, 5, 1
    local function fit(trousers, waist, bottom)
        look.trousers, look.bottom = trousers, bottom or 1
        local parts, targets = {{}}, {}
        Torso.bind(targets, look)
        local function add()
            parts[2] = {}
            return parts[2]
        end
        Tops.fit(look, add, parts, targets, animated, function() return true end)
        local trim = parts[3].mesh
        assert(#parts == 3 and trim.name == "topTrim" .. look.top .. (waist or ""))
        return trim
    end
    local jeans, shorts = fit(1, "_waistJeans"), fit(8, "_waistShorts")
    local denim = fit(2, "_waistDenim")
    for i = 4, 6 do assert(fit(i, "_waistDenim") == denim) end
    assert(fit(3, "_waistSuit") ~= denim and fit(7, "_waistWork") ~= denim)
    assert(fit(1, "_waistJeans") == jeans)
    local plain = fit(2, nil, 2)
    look.briefs = 5
    assert(fit(8) == plain)
    look.briefs = 1
    for _, key in ipairs(Torso.sides) do
        local value = look[key]
        look[key] = 3
        assert(fit(2, "_waistDenim") ~= denim)
        look[key] = value
        assert(fit(2, "_waistDenim") == denim and fit(8, "_waistShorts") == shorts)
    end
    look.top = 20
    assert(fit(2) == fit(3))
end

for body, name in ipairs({"male", "female"}) do
    waistbands(body)
    local look = {body = body}
    for cut = 2, #Tops.names do
        look.top = cut
        for build = 1, Look.limits.build do
            for fitness = 1, Look.limits.fitness do
                look.build, look.fitness = build, fitness
                check(look, "assets/characters/tops-" .. name .. ".glb")
            end
        end
    end
end
print("PASS tops | " .. count .. " fits, 24 cuts, two libraries, cached waistbands, asymmetric fits and skin maps")
