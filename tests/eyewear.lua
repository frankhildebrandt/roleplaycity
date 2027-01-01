local brands = require("games.linden.brands.optics")
local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local maskFit = require("games.linden.character.accessories.mask_fit")

local makers, names, rigs = {}, {}, {}
local drops = {
    25, 31, 34, 20, 21, 31, 29, 35, 28, 19,
    21, 29, 24, 27, 30, 19, 19, 32, 25, 31, 23, 26,
    20, 28, 32, 30, 21, 38, 30, 37, 30, 30, 27, 34,
}
for _, brand in ipairs(brands) do
    assert(not makers[brand.id] and brand.id:match("^[a-z][a-z0-9_]*$"))
    assert(#brand.colors == 2 and brand.colors[1] ~= brand.colors[2])
    assert(#brand.name > 0 and #brand.story > 0 and #brand.slogan > 0)
    local file = assert(io.open(brand.logo, "rb"))
    assert(file:read(8) == "\137PNG\r\n\26\n")
    file:close()
    makers[brand.id] = 0
end

-- Keep the fake rig out of the game's module cache when running the complete suite.
local function loadRig(path)
    assert(not rigs[path], path)
    rigs[path] = true
    return path
end

local env = setmetatable({require = require("tests.rig_double")(loadRig)}, {__index = _G})
local Eyewear = setfenv(assert(loadfile("games/linden/character/accessories/eyewear.lua")), env)()

local function fitted(look)
    local parts, targets = {}, {opening = .41}
    local function add(name, file, kind, color, shape, rig)
        local pack = look.eyewear >= 52 and "klint" or "catalog"
        assert(file == "eyewear-finishes.png" and kind == 9 and rig == "assets/characters/eyewear-" .. pack .. ".glb")
        assert(targets.eyewearShort == look.body - 1)
        for key, weight in pairs(targets) do
            assert(weight >= 0 and weight <= 1, key)
        end
        local piece = {name = name, color = color, shape = shape, rig = rig, reach = targets.eyewearReach,
                       ear = targets.eyewearEar, inset = targets.eyewearInset, wide = targets.eyewearWide}
        parts[#parts+1] = piece
        return piece
    end
    Eyewear.fit(look, add, parts, targets, {})
    assert(targets.opening == .41)
    targets.opening = nil
    assert(not next(targets))
    local frame, lens = unpack(parts)
    assert(#parts == 2 and frame.rig == lens.rig and frame.shape == lens.shape)
    assert(frame.name == "eyewearFrame" .. look.eyewear and lens.name == "eyewearLens" .. look.eyewear)
    assert(frame.color == Fabrics.palette[look.frameColor] and not lens.color)
    local clear = look.eyewear < 18 or look.eyewear == 34 or look.eyewear == 35
        or look.eyewear == 38 or look.eyewear == 39 or look.eyewear == 42 or look.eyewear == 43
        or look.eyewear >= 46 and look.eyewear <= 48
        or look.eyewear >= 52 and look.eyewear <= 55 or look.eyewear == 61 or look.eyewear == 62
        or look.eyewear >= 65 and look.eyewear <= 67 or look.eyewear == 70
    assert(lens.variant == (clear and 1 or 0))
    return frame
end

for _, look in ipairs({{}, {eyewear = 1}, {eyewear = 0}, {eyewear = #Eyewear.names + 1}}) do
    Eyewear.fit(look, error, {}, {}, {})
    assert(Eyewear.rim(look) == 0)
end
assert(not next(rigs) and #Eyewear.names == 75 and #brands == 4)
assert(Look.limits.eyewear == #Eyewear.names)

for cut = 2, #Eyewear.names do
    local id, name = Eyewear.brand[cut], Eyewear.names[cut]
    assert(not names[name] and makers[id])
    names[name], makers[id] = true, makers[id] + 1
    for body = 1, 2 do
        local look = Look.neutral()
        look.body, look.eyewear = body, cut
        assert(Eyewear.rim(look) >= 16 and Eyewear.rim(look) <= 45)
        if cut >= 42 then
            local drop = drops[cut-41]
            local rim = body == 1 and drop or math.ceil(drop/.95)
            for mask = 2, Look.limits.mask do
                look.mask = mask
                local rows, shape = maskFit(look)
                assert(shape.rim == rim and rows[1][10][2] <= -rim*(body == 1 and 1 or .91))
            end
        end
        local before
        for color = 1, #Fabrics.palette do
            look.frameColor = color
            local piece = fitted(look)
            assert(not before or before.shape == piece.shape)
            before = piece
        end
        look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
        local high = fitted(look)
        assert(high.reach > before.reach and high.shape ~= before.shape)
        look.shape, look.profile, look.ears = 1, 2, 7
        local broad = fitted(look)
        assert(broad.wide > high.wide and broad.inset > high.inset and broad.ear > high.ear)
        assert(broad.shape ~= high.shape)
    end
end
assert(makers.kaimetrik == 19 and makers.bogenkoje == 19 and makers.flutlauf == 18 and makers.faltlicht == 18)
assert(rigs["assets/characters/eyewear-catalog.glb"] and rigs["assets/characters/eyewear-klint.glb"])
local combinations = 2 * (#Eyewear.names - 1) * #Fabrics.palette
print(("PASS eyewear | four makers, two rigs, %d model and dye combinations"):format(combinations))
