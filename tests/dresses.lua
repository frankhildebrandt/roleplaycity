local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Stockings = require("games.linden.character.stockings")
local Torso = require("games.linden.character.torso")
local Tempo = require("games.linden.character.animation.tempo")
local Outfit = require("games.linden.character.outfit")
local Rig, loads = {}, 0

assert(Outfit.skirt({dress = 2}) and Outfit.skirt({swim = 11}))
assert(not Outfit.skirt({dress = 2, swim = 3}) and not Outfit.skirt({dress = 2, duty = true}))
for _, speed in ipairs({1.55, 5.8, 7.6}) do
    local plain, skirt = Tempo.update({}, speed, 1, 1), Tempo.update({}, speed, 1, 1, 0, true)
    for name, value in pairs(plain) do
        if name == "lift" and speed > 2 then
            assert(skirt.lift < value and skirt.lift > 0.20)
        else
            assert(skirt[name] == value)
        end
    end
end

-- Keep this fake rig local so the same test can also run inside the native test process.
function Rig.new(path)
    loads = loads + 1
    local rig = {path = path}
    function rig:part(name, targets, animated)
        return {library = self, name = name, shape = targets.shape, fit = targets.fitKey, animated = animated}
    end
    return rig
end

local library = require("tests.rig_double")(Rig.new)
local env = setmetatable({require = library}, {__index = _G})
local function load(name)
    return setfenv(assert(loadfile("games/linden/character/" .. name .. ".lua")), env)()
end
local series = {bridal = load("bridal"), nightlife = load("nightlife")}
function env.require(name) return series[name:match("([^.]+)$")] or library(name) end
local Dresses = load("dresses")
for _, look in ipairs({{}, {dress = 1}, {dress = 0}, {dress = #Dresses.names + 1}}) do
    assert(Dresses.fit(look) == nil)
end
assert(loads == 0 and #Dresses.names == 220 and Dresses.names[1] == "Kein Kleid")
local street = {[119] = "Mandarin", [120] = "Bandeau"}
local names = {}
for _, label in ipairs(Dresses.names) do
    assert(label:find("%S") and not names[label])
    names[label] = true
end

local ornaments = {[20] = true, [35] = true, [48] = true, [49] = true, [50] = true,
                   [51] = true, [52] = true, [55] = true}
local animated = {"blink1", "speech", "smile", "brow"}
local function fit(look)
    local model = street[look.dress] or look.dress
    local texture = {}
    local parts = {{color = 0xe9c5af}, worn = {}}
    local targets = {shape = look.build .. look.fitness}
    Torso.bind(targets, look)
    local ornament
    local function add(name, file, kind, color, shape, rig)
        if name:find("dressOrnament", 1, true) then
            ornament = {name = name, color = color}
            return ornament
        end
        assert(name == (#parts == 1 and "dress" .. model or "danceShorts") and shape == targets.shape)
        local body = look.body == 1 and "male" or "female"
        local cut = name ~= "danceShorts" and look.dress
        local row = Corvane.cuts.dress[cut]
        local library = row and row.pack or street[cut] and "street-" .. street[cut]:lower() or
                                cut and cut >= 59 and "dresses-klint-" .. (1 + math.floor((cut - 59) / 6)) or
                        cut and cut >= 57 and "dresses-revier" or cut == 56 and "dresses-trade" or
                        series.bridal.names[cut] and "bridal" or series.nightlife.names[cut] and "nightlife" or "dresses"
        assert(rig.path == "assets/characters/" .. library .. "-" .. body .. ".glb", name)
        assert(file == Fabrics.texture and kind == 15 and color == Fabrics.palette[look.dressColor])
        parts[#parts + 1] = {mesh = rig:part(name, targets, animated), color = color}
        return parts[#parts]
    end
    local legs = Dresses.fit(look, add, parts, targets, animated, function() return texture end)
    assert(#parts == 5 and parts.skirt == 2 and legs == parts[5] and parts[3].variant == 1)
    assert((ornament ~= nil) == (ornaments[look.dress] == true))
    assert(not ornament or ornament.name == "dressOrnament" .. look.dress and ornament.color == parts[2].color
        and ornament.variant == look.dressPrint)
    local style = (parts[2].variant - look.dressPrint) / 128
    local finish = look.dress == 119 and 41 or look.dress == 120 and look.dressGraphic == 2 and 42
    assert(style == (finish and finish + (look.body - 1) * 256 or 0))
    for i, name in ipairs({"dressTrim" .. model, "dressLegs"}) do
        local skin = parts[i + 3]
        assert(skin.kind == 1 and skin.color == parts[1].color and not skin.transparent)
        assert(skin.texture == texture and skin.variant == 0)
        assert(skin.mesh.name == name and skin.mesh.library == parts[i+1].mesh.library)
        assert(skin.mesh.shape == targets.shape and skin.mesh.animated == animated)
        assert(skin.mesh.fit == targets.fitKey)
    end
    Stockings.fit(look, legs)
    assert(legs.kind == 16 and parts[4].kind == 1)
    return legs.mesh, parts[4].mesh
end

-- Reuse the neutral neckline after trying all combinations of the three upper-body controls.
local function contours(look)
    local legs, trim = fit(look)
    for chest = 1, Torso.steps do
        for bust = 1, Torso.steps do
            for neckline = 1, Torso.contours do
                look.chest, look.bust, look.neckline = chest, bust, neckline
                local fitted, collar = fit(look)
                local neutral = chest == Torso.neutral and bust == Torso.neutral and neckline == 1
                assert((trim == collar) == neutral and (legs == fitted) == neutral)
            end
        end
    end
    for _, key in ipairs(Torso.sides) do
        look[key] = 1
        local _, low = fit(look)
        look[key] = 5
        local _, high = fit(look)
        assert(low ~= high)
        look[key] = 3
    end
end

local count = 0
for body = 1, 2 do
    for dress = 2, #Dresses.names do
        local look = {body = body, dress = dress, build = 5, fitness = 4, stockings = 11}
        look.chest, look.bust, look.neckline, look.cleavage = Torso.neutral, Torso.neutral, 1, Torso.natural
        for _, key in ipairs(Torso.sides) do look[key] = 3 end
        local mesh
        -- Every nightgown shares one path through the wardrobe, so a few dyes are enough there.
        for color = 1, Corvane.cuts.dress[dress] and 4 or #Fabrics.palette do
            for pattern = 1, #Fabrics.prints do
                look.dressColor, look.dressPrint = color, pattern
                local legs = fit(look)
                assert(not mesh or mesh == legs)
                mesh, count = legs, count + 1
            end
        end
        look.dressGraphic = 2
        assert(fit(look) == mesh)
        for build = 1, 9 do
            for fitness = 1, 7 do
                look.build, look.fitness = build, fitness
                assert((fit(look) == mesh) == (build == 5 and fitness == 4))
            end
        end
        contours(look)
    end
end
assert(loads == 54)
print("PASS dresses | " .. count .. " dye and print combinations, 63 shapes, torso controls, separate stockings")
