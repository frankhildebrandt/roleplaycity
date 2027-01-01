local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Stockings = require("games.linden.character.stockings")

-- Load the catalogue with its own weak mesh cache and leave the actual rendering globals untouched.
local libraries = {}
local function rig(path)
    assert(not libraries[path], "Duplicate costume library")
    libraries[path] = true
    local function part(_, name, targets, animated)
        return {name = name, shape = targets.shape, torso = targets.fitKey, animated = animated}
    end
    return {path = path, part = part}
end
local env = setmetatable({require = require("tests.rig_double")(rig)}, {__index = _G})
local Costumes = setfenv(assert(loadfile("games/linden/character/costumes.lua")), env)()
local names = {}
assert(#Costumes.names == 36 and Costumes.names[1] == "Kein Kostüm")
for i, name in ipairs(Costumes.names) do
    assert(#name > 0 and not names[name])
    names[name] = i
end
assert(names.Matrosenanzug == 2 and names.Eulenball == 12 and names.Drachenflug == 16)
assert(names["Bär"] == 17 and names.Giraffe == 18 and names["Pailletten-Einhorn"] == 19)
for _, look in ipairs({{}, {costume = 1}, {costume = 0}, {costume = #Costumes.names + 1}}) do
    assert(Costumes.fit(look) == nil and not Costumes.masked(look) and not Costumes.mascot(look))
end
assert(not next(libraries))
for cut = 2, #Costumes.names do
    for _, look in ipairs({{costume = cut, studio = true}, {costume = cut, duty = 1}}) do
        assert(not Costumes.masked(look) and not Costumes.mascot(look) and not Costumes.fit(look))
    end
end

local bodies = {"male", "female"}
local animated = {"blink1", "speech", "smile", "brow"}

-- Compare all palette entries, including similar dyes such as marine and black.
local function contrast(first, second)
    local delta = 0
    for _ = 1, 3 do
        delta = math.max(delta, math.abs(first % 256 - second % 256))
        first, second = math.floor(first / 256), math.floor(second / 256)
    end
    return delta
end

-- A complete mascot must not need a skin texture or any ordinary body parts.
local function animal(parts, cut)
    local tags = {"Plush", "Ink", "Milk", "Rose", "Gold", "Sea", "Iris"}
    assert(#parts == (cut == 19 and 9 or 7))
    assert(parts[3].color == parts[1].color)
    for i = 3, #parts do
        assert(parts[i].name == "costume" .. tags[i - 2] .. cut and parts[i].variant == 1)
    end
end

local function fit(look, torso)
    local shape = look.build .. look.fitness
    local texture, tone = {}, 0xd3aa8c
    local parts, cut = {}, look.costume
    local mascot = cut >= 17 and cut <= 19
    local prefix = cut == 36 and "coveralls-street-" or cut >= 26 and "coveralls-backbord-" or
                   cut == 25 and "coveralls-revier-" or cut == 24 and "coveralls-trade-" or
                   cut >= 20 and "coveralls-" or "costumes-"
    local function add(name, file, kind, color, size, library)
        assert(library.path == "assets/characters/" .. prefix .. bodies[look.body] .. ".glb")
        assert(file == Fabrics.texture and kind == 15 and size == shape)
        local part = {name = name, color = color}
        parts[#parts + 1] = part
        return part
    end
    local function skin()
        assert(not mascot)
        return texture
    end
    local targets = {shape = shape, fitKey = torso}
    assert(Costumes.masked(look) == (cut == 12 or mascot))
    assert(Costumes.mascot(look) == mascot)
    if not mascot then parts[1] = {kind = 1, color = tone} end
    local legs
    if mascot then
        Costumes.fitMascot(look, add)
    else
        legs = Costumes.fit(look, add, parts, targets, animated, skin)
    end
    local at = mascot and 1 or 2
    local cloth, lining = parts[at], parts[at + 1]
    if cut >= 7 and cut <= 16 and cut ~= 10 and cut ~= 15 then
        assert(Outfit.skirt(look) == "costume" and parts[parts.skirt] == cloth and parts[parts.border] == lining)
    else
        assert(not Outfit.skirt(look) and not parts.skirt and not parts.border)
    end
    assert(cloth.name == "costume" .. cut and cloth.color == (Fabrics.palette[look.costumeColor] or Fabrics.palette[1]))
    assert(cloth.variant == (look.costumePrint or 1))
    assert(lining.name == "costumeAccent" .. cut and lining.variant == 1)
    assert(contrast(lining.color, cloth.color) >= 64)
    if mascot then
        assert(not legs)
        return animal(parts, cut)
    end
    local tags = cut >= 20 and cut ~= 32 and cut ~= 34 and {"Trim"} or {"Trim", "Legs"}
    assert(#parts == 3 + #tags and legs == parts[5])
    for i, key in ipairs(tags) do
        local part = parts[i + 3]
        assert(part.kind == 1 and part.color == tone and part.texture == texture and part.transparent == false)
        assert(part.mesh.name == "costume" .. key .. cut and part.mesh.animated == animated)
        assert(part.mesh.shape == shape and part.mesh.torso == torso)
    end
    if not legs then return parts[4].mesh end
    Stockings.fit(look, legs)
    assert(parts[4].kind == 1 and legs.kind == 16 and legs.texture == texture)
    return parts[4].mesh, legs.mesh
end

local count = 0
for body = 1, 2 do
    for cut = 2, #Costumes.names do
        local look = Look.neutral()
        look.body, look.costume, look.stockings, look.glasses, look.mask = body, cut, 11, 2, 2
        local trim, legs = fit(look)
        if trim then
            local upper, lower = fit(look, "9")
            assert(upper ~= trim and (not legs or lower ~= legs))
        end
        for color = 1, #Fabrics.palette do
            for pattern = 1, #Fabrics.prints do
                look.costumeColor, look.costumePrint = color, pattern
                local code = Look.encode(look)
                local saved = Look.decode(code)
                assert(saved.glasses == 2 and saved.mask == 2 and saved.costume == cut)
                assert(saved.costumeColor == color and saved.costumePrint == pattern and Look.encode(saved) == code)
                local upper, lower = fit(saved)
                assert(trim == upper and legs == lower)
                count = count + 1
            end
        end
        for build = 1, 9 do
            for fitness = 1, 7 do
                look.build, look.fitness = build, fitness
                fit(look)
            end
        end
    end
end
-- A player can still inspect a haircut or change facial features while wearing a mascot.
local preview = require("games.linden.editor.preview").new()
for _, cut in ipairs({12, 17, 18, 19}) do
    local saved = Look.neutral()
    saved.costume, saved.hat, saved.mask = cut, 2, 2
    local code = Look.encode(saved)
    for _, view in ipairs({"hair", "portrait", "proportions", "hands", "full"}) do
        preview:frame(view, saved)
        preview.zoom = 1
        local near = Look.decode(preview:selection(saved, false))
        if view == "full" then
            assert(near.costume == cut)
        else
            assert(near.costume == 1 and preview.notice)
            if view == "hair" then assert(near.hat == 1 and near.mask == 1) end
        end
        preview.zoom = 0
        assert(preview:selection(saved, false) == code and Look.encode(saved) == code)
    end
end
assert(count == 2 * (#Costumes.names - 1) * #Fabrics.palette * #Fabrics.prints)
require("tests.mascots")(Costumes)
local fits = 2 * (#Costumes.names - 1) * 9 * 7
print("PASS costumes | " .. count .. " fabric combinations, " .. fits .. " fits, stockings, mascots and coveralls")
