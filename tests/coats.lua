local Corvane = require("games.linden.character.corvane")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Tailoring = require("games.linden.character.tailoring")
local Dressing = require("games.linden.editor.dressing")
local bodies = {"male", "female"}
local loads = {}

-- Use a private environment so this suite also runs without an OpenGL context.
local function rig(path)
    assert(not loads[path])
    loads[path] = true
    local function part(_, name, targets, animated)
        assert(animated[1] == "blink1")
        return {name = name, path = path, build = targets.build, fitness = targets.fitness}
    end
    return {part = part}
end

local Coats = require("tests.tailoring_fixture")("coats", rig)
assert(Coats.names[1] == "Ohne Jacke" and #Coats.names == 236 and Look.limits.coat == #Coats.names)
local saved = "C002070VVVVVVOOOOOJ000000000033022222000000000000000000LBU"
local legacy = Look.decode(saved)
assert(legacy.coat == 22 and legacy.coatColor == 12 and legacy.coatPrint == 31)
assert(Coats.names[legacy.coat] == "Arbeitslatz" and Look.encode(legacy) == saved)
local names = {}
for _, label in ipairs(Coats.names) do
    assert(label:find("%S") and not names[label])
    names[label] = true
end
for _, look in ipairs({{}, {coat = 1}, {coat = 0}, {coat = #Coats.names + 1}}) do
    Coats.fit(look)
end
assert(not next(loads))
assert(Coats.runRoom() == 0 and Coats.runRoom({coat = #Coats.names + 1}) == 0)
assert(Coats.runRoom({body = 2, coat = 41}) < Coats.runRoom({body = 2, coat = 51}))
assert(Coats.runRoom({body = 1, coat = 51}) < Coats.runRoom({body = 2, coat = 51}))
assert(Coats.runRoom({coat = 41, swim = 5}) == 0)

-- A single grant must unlock the chosen cut and taking it off must restore every layer.
local function choose(body, top)
    local base = Look.neutral()
    base.body = body
    Dressing.set(base, "swimTop", 2)
    Dressing.set(base, "swimBottom", 2)
    Dressing.set(base, "top", top)
    Dressing.set(base, "coatColor", 12)
    Dressing.set(base, "coatPrint", 53)
    local saved, inventory = Look.encode(base), Holdings.add({}, base)
    for cut = 2, #Coats.names do
        local draft = Look.decode(saved)
        Dressing.set(draft, "coat", cut)
        local look = Look.decode(Look.encode(draft))
        assert(look.coat == cut and look.coatColor == 12 and look.coatPrint == 53)
        assert(look.top == top and look.swimTop == 2 and look.swimBottom == 2)
        assert(not Holdings.accept(inventory, base, look))
        local granted = Holdings.add(inventory, look)
        assert(Holdings.has(granted, "coat", cut) and Holdings.accept(granted, base, look))
        Dressing.set(look, "coat", 1)
        assert(Look.encode(look) == saved)
    end
end

local finishes = {
    [116] = Fabrics.finish.satin, [125] = Fabrics.finish.velvet, [131] = Fabrics.finish.satin,
    [138] = Fabrics.finish.satin, [140] = Fabrics.finish.velvet,
    [24] = Fabrics.finish.leather, [52] = Fabrics.finish.ribbedLeather, [126] = Fabrics.finish.leather,
    [127] = Fabrics.finish.leather, [129] = Fabrics.finish.leather,
}
for cut, row in pairs(Corvane.cuts.coat) do finishes[cut] = row.finish and Fabrics.finish[row.finish] end

-- Keep the trim alive across dye changes. A different tattoo still needs a fresh surface.
local function fit(look)
    local targets = {build = look.build, fitness = look.fitness}
    local skin, animated = {}, {"blink1"}
    local parts = {{kind = 1, color = 0xe9c5af}, worn = {}}
    local function add(name, file, kind, color, shape, library)
        assert(name == (Coats.closed[look.coat] and "coat" or "openCoat") .. look.coat and file == Fabrics.texture)
        assert(shape == look.build .. look.fitness and kind == 15)
        local cloth = {mesh = library:part(name, targets, animated), color = color}
        parts[#parts + 1] = cloth
        return cloth
    end
    Coats.fit(look, add, parts, targets, animated, function() return skin end)
    local cloth, trim = parts[2], parts[3]
    local finish = finishes[look.coat] or 0
    assert(cloth.color == Fabrics.palette[look.coatColor] and cloth.variant == Tailoring.cloth(look, "coat") + finish)
    -- A finish already dyes the trim, and both choices would share the same surface.
    assert(finish == 0 or Tailoring.cloth(look, "coat") == look.coatPrint)
    if not Coats.closed[look.coat] then
        local cut = look.coat
        local family = cut <= 22 and "separates-" or cut <= 53 and "coats-open-" or
                       cut <= 66 and "coats-atelier-" or cut <= 78 and "coats-rider-" or
                       cut <= 91 and "coats-metro-" or cut <= 103 and "coats-baltic-" or
                       cut <= 110 and "coats-shift-" or cut <= 113 and "coats-trade-" or
                       cut == 236 and "coats-contrast-" or cut <= 119 and "coats-revier-" or cut <= 145 and "coats-nordsteg-" or
                       ("coats-klint-%d-"):format(146 + 8 * math.floor((cut - 146) / 8))
        local row = Corvane.cuts.coat[cut]
        if row then family = row.pack .. "-" end
        assert(#parts == 2 and cloth.mesh.path == "assets/characters/" .. family .. bodies[look.body] .. ".glb")
        assert(cloth.mesh.build == look.build and cloth.mesh.fitness == look.fitness)
        return
    end
    assert(#parts == 3)
    assert(trim.kind == 1 and trim.color == parts[1].color and trim.texture == skin and trim.variant == 0)
    assert(trim.mesh.name == "coatTrim" .. look.coat and trim.transparent == false)
    for _, mesh in ipairs({cloth.mesh, trim.mesh}) do
        local family = look.coat >= 111 and "coats-trade-" or "coats-"
        assert(mesh.path == "assets/characters/" .. family .. bodies[look.body] .. ".glb")
        assert(mesh.build == look.build and mesh.fitness == look.fitness)
    end
    return trim.mesh
end

local sleeves = {[25] = 1.32, [28] = -1, [31] = 1.32, [35] = 0.68, [37] = 0.82, [39] = -1,
    [55] = 1.32, [59] = 0.82, [60] = 0.68, [61] = 1.32, [62] = 1.32, [63] = 0.82, [64] = 1.32,
    [69] = 1.32, [70] = -1, [71] = 0.68, [74] = 0.82, [75] = 1.32, [76] = -1,
    [81] = 0.68, [82] = 1.32, [83] = 0.82, [85] = 1.32, [87] = 1.32, [88] = 0.82,
    [95] = 1.32, [99] = -1, [101] = 0.82, [102] = 0.68,
    [105] = -1, [106] = 1.32, [110] = 0.82, [113] = -1,
    [116] = 1.32, [117] = -1,
    [120] = 1.32, [124] = 0.82, [128] = 0.68, [133] = 1.32, [137] = 1.32,
}
for cut, pattern in pairs(require("games.linden.character.klint_coats")) do
    sleeves[cut] = pattern.sleeve
    finishes[cut] = Fabrics.finish[pattern.finish]
end
for cut = 40, 49 do sleeves[cut] = -1 end
for cut, row in pairs(Corvane.cuts.coat) do sleeves[cut] = row.sleeve end
for body = 1, 2 do
    for _, top in ipairs({1, 2, 6, 7, 20, 22, 63, 64, 65, 66, 67}) do choose(body, top) end
    local path = "assets/characters/coats-open-" .. bodies[body] .. ".glb"
    for cut = 2, #Coats.names do
        local look = {body = body, coat = cut, build = 5, fitness = 4}
        if cut <= 23 then assert(not loads[path]) end
        local open = cut >= 23 and cut ~= 111 and cut ~= 112
        local running, standing = Coats.runRoom(look)
        assert((running > 0) == open)
        assert(((standing or 0) > 0) == (cut == 116))
        if cut == 111 or cut == 112 then
            assert(Coats.closed[cut] and not Coats.sleeve(look))
        elseif open then
            assert(not Coats.closed[cut] and Coats.sleeve(look) == (sleeves[cut] or 1.86))
            for key, value in pairs({duty = true, studio = true, costume = 2}) do
                look[key] = value
                assert(not Coats.sleeve(look) and Coats.runRoom(look) == 0)
                look[key] = nil
            end
        end
        local angle = Coats.collar(look)
        assert(angle > 0 and angle < 1.3)
        look.build = 9
        assert(Coats.collar(look) > angle)
        look.build = 5
        local previous
        for color = 1, #Fabrics.palette do
            for pattern = 1, #Fabrics.prints do
                look.coatColor, look.coatPrint = color, pattern
                local mesh = fit(look)
                assert(not previous or previous == mesh)
                previous = mesh
            end
        end
        for build = 1, 9 do
            for fitness = 1, 7 do
                look.build, look.fitness = build, fitness
                fit(look)
            end
        end
    end
    assert(loads[path])
end
print("PASS coats | both rigs, 224 cuts, 63 shapes and all colour/print pairs per cut")
