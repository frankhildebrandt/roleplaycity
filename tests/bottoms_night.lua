local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Tailoring = require("games.linden.character.tailoring")
local Tops = require("games.linden.character.tops")
local shorts = {[24] = true, [51] = true, [52] = true, [59] = true}
local rigs, skin = {}, {}

local function rig(path)
    assert(not rigs[path])
    rigs[path] = {part = function(_, name) return {path = path, name = name} end}
    return rigs[path]
end

local env = setmetatable({require = require("tests.rig_double")(rig)}, {__index = _G})
local Bottoms = setfenv(assert(loadfile("games/linden/character/bottoms.lua")), env)()
assert(Bottoms.names[50] == "Puddle-Jeans" and Bottoms.names[51] == "Fransen-Hotpants")
assert(Bottoms.names[60] == "Volant-Schlaghose" and Look.limits.bottom == #Bottoms.names)
local labels = {}
for _, name in ipairs(Bottoms.names) do
    assert(name:find("%S") and not labels[name])
    labels[name] = true
end

-- Keep the two ends of the previous extension byte-for-byte compatible.
for cut, code in pairs({
    [25] = "d002070VVVVVVOOOOOJ000000000033022222000000000000000OF_",
    [50] = "d002070VVVVVVOOOOOJ000000000033022222000000000000000nF_",
}) do
    local old = Look.decode(code)
    assert(old.bottom == cut and old.body == 2 and old.bottomColor == 16 and old.bottomPrint == 64)
    assert(Look.encode(old) == code)
end

local function check(look, path)
    local code = Look.encode(look)
    assert(Look.valid(code))
    local saved = Look.decode(code)
    assert(saved.bottom == look.bottom and saved.top == look.top and saved.body == look.body)
    assert(saved.bottomColor == look.bottomColor and saved.bottomPrint == look.bottomPrint)
    local parts, targets = {{color = 0xcfac84}, worn = {}}, {backEase = 0.3, underShirt = 0.7}
    local function add(name, texture, kind, color, fit, library)
        assert(name == "bottom" .. look.bottom and library == rigs[path])
        assert(texture == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.bottomColor])
        local back = look.top > 1 and 1 or 0
        assert(targets.backEase == back and targets.underShirt == 1 - back)
        assert(targets.overWaist == Tops.overWaist(look) and targets.snugWaist == Tops.snug(look))
        assert(fit == look.build .. look.fitness .. back .. (targets.overWaist and "flat" or targets.snugWaist and "snug" or ""))
        parts[2] = {}
        return parts[2]
    end
    local legs = Bottoms.fit(saved, add, parts, targets, {}, function() return skin end)
    assert(targets.backEase == 0.3 and targets.underShirt == 0.7 and targets.overWaist == nil)
    assert(parts[2].variant == Tailoring.cloth(look, "bottom") and not parts[2].transparent)
    if shorts[look.bottom] then
        assert(parts[3] == legs and legs.texture == skin and not legs.transparent)
        assert(legs.color == parts[1].color and legs.kind == 1 and legs.variant == 0)
        assert(legs.mesh.path == path and legs.mesh.name == "bottomLegs" .. look.bottom)
        return legs.mesh
    end
    assert(not legs and #parts == 2)
end

assert(not Bottoms.fit({bottom = #Bottoms.names + 1}) and next(rigs) == nil)
for body, name in ipairs({"male", "female"}) do
    local root, file = "assets/characters/bottoms-", name .. ".glb"
    local base, extra, night = root .. file, root .. "extra-" .. file, root .. "night-" .. file
    local look = Look.neutral()
    look.body = body
    for i = 51, 60 do
        look.bottom, look.top = i, 1
        look.bottomColor, look.bottomPrint = 1, 1
        local mesh = check(look, night)
        look.bottomColor, look.bottomPrint = #Fabrics.colors, #Fabrics.prints
        for top = 2, Look.limits.top do
            look.top = top
            assert(check(look, night) == mesh)
        end
    end
    assert(rigs[night] and not rigs[base] and not rigs[extra])
    look.bottom = 25
    check(look, extra)
    assert(not rigs[base])
    look.bottom = 50
    check(look, extra)
    look.bottom = 24
    check(look, base)
end
print("PASS bottoms night | saved looks, independent libraries, all tops, waist fits and leg reuse")
