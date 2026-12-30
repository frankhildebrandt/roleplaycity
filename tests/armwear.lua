local Fabrics = require("games.linden.character.fabrics")
local Pieces = require("games.linden.character.separates")
local files = {}
local Armwear = require("tests.tailoring_fixture")("armwear", function(path)
    assert(not files[path], path)
    files[path] = true
    return path
end)
local bodies = {"male", "female"}
local classic = {}
local function fit(look)
    local targets, parts = {}, {}
    local function add(name, texture, kind, color, shape, rig)
        local pack = ""
        if name:match("^gala") then pack = "gala-" end
        if name:match("^wash") then pack = "wash-" end
        if name:match("^armwear") and look.armwear >= 18 then
            pack = look.armwear == 32 and "wash-" or look.armwear >= 23 and "gala-" or "quarter-"
        end
        if look.armwear >= 41 then
            pack = name:match("^armwear") and "klint-" or ""
        elseif look.armwear >= 33 and not name:match("^armGlove") then
            pack = look.armwear >= 35 and "kaizeug-" or "faustwerk-"
        end
        assert(not parts[name] and rig == "assets/characters/armwear-" .. pack .. bodies[look.body] .. ".glb")
        local part = {texture = texture, kind = kind, color = color, cuff = targets.outerSleeve, shape = shape}
        parts[name] = part
        targets.outerSleeve = nil
        return part
    end
    Armwear.fit(look, add, {{texture = classic}}, targets)
    assert(not targets.outerSleeve)
    return parts
end

-- A disabled selection must leave classic gloves and the old rig cache completely alone.
assert(#Armwear.names == 64 and #Armwear.sides == 3 and #Armwear.ends == 3)
for _, look in ipairs({{}, {armwear = 1}, {armwear = 10, duty = true}, {armwear = 7, studio = true}}) do
    look.armEnd = 3
    assert(not Armwear.replaces(look) and not next(fit(look)) and not next(files))
end
assert(not next(fit({body = 2, build = 5, fitness = 4, outfit = 1, armwear = 4})) and not next(files))

local kaizeug = {"driver", "valet", "punk", "guard", "workshop", "diver"}
local finishes = {[34] = 1, [36] = 1, [43] = 1, [44] = 2, [45] = 3, [59] = 1, [61] = 2, [62] = 2}
local function hands(cut, ending)
    if cut >= 41 then return "arm" end
    if cut >= 35 then return kaizeug[cut-34] end
    if cut == 34 and ending == 3 then return "box" end
    if cut >= 33 then return "faustwerk" end
    return cut == 32 and "wash" or cut >= 23 and "gala" or "arm"
end

local function check(look)
    local parts = fit(look)
    local function take(name, color, texture, kind, variant)
        local part = assert(parts[name], name)
        assert(part.color == color and part.texture == texture and part.kind == kind and part.variant == variant, name)
        parts[name] = nil
    end
    local function fabric(name)
        local finish = hands(look.armwear) == "gala" and math.ceil((look.armwear - 22) / 3) or 0
        finish = finishes[look.armwear] or finish
        take(name, Fabrics.palette[look.armColor], Fabrics.texture, 15, look.armPrint + finish * 2^20)
    end
    assert(Armwear.replaces(look) == (look.armEnd > 1))
    for sign = -1, 1, 2 do
        local side = sign < 0 and "L" or "R"
        local chosen = look.armSide == 1 or look.armSide == (sign < 0 and 2 or 3)
        assert(Armwear.boxing(look, sign) == (chosen and look.armwear == 34 and look.armEnd == 3))
        assert(Armwear.covered(look, sign) == (look.gloves > 1 or chosen and look.armEnd > 1))
        local allowance = look.gloves > 1 and 3 or 0
        if chosen and look.armEnd > 1 then
            allowance = (hands(look.armwear) == "gala" or look.armwear == 36) and 2 or 3
        end
        assert(Armwear.clearance(look, sign) == allowance)
        if chosen then
            fabric("armwear" .. look.armwear .. side)
            if look.armEnd > 1 then
                local hand = hands(look.armwear, look.armEnd)
                fabric(hand .. (look.armEnd == 2 and "Open" or "Glove") .. side)
            end
        elseif look.armEnd > 1 and look.gloves > 1 then
            local color = Pieces.colors.gloves[look.gloves]
            if look.glovesPrint > 1 then
                take("armGlove" .. side, color, Fabrics.texture, 15, 8192 + look.glovesPrint)
            else
                take("armGlove" .. side, color, classic, 14, 7 + look.gloves)
            end
        end
    end
    assert(not next(parts))
end

local count = 0
for body = 1, 2 do
    for cut = 2, #Armwear.names do
        for side = 1, 3 do
            for hand = 1, 3 do
                for gloves = 1, 4 do
                    count = count + 1
                    check({body = body, outfit = 8, vest = 2, build = 1 + count % 9, fitness = 1 + count % 7,
                           armwear = cut, armEnd = hand, armSide = side, armColor = 1 + count % #Fabrics.palette,
                           armPrint = 1 + count % #Fabrics.prints, gloves = gloves, glovesPrint = gloves == 4 and 9 or 1})
                end
            end
        end
    end
end

-- A long sleeve hides only its own side. A shorter one changes the cache key for that side.
local function cuffs(look, left, right)
    look.body, look.build, look.fitness, look.armwear, look.armEnd = 1, 9, 7, look.armwear or 10, 3
    local parts = fit(look)
    local function side(suffix, expected)
        local arm = parts["armwear" .. look.armwear .. suffix]
        assert((arm and arm.cuff) == expected)
        if arm then assert(arm.shape == "97:" .. expected) end
        local hand = parts[hands(look.armwear, 3) .. "Glove" .. suffix]
        assert(hand and not hand.cuff)
    end
    side("L", left)
    side("R", right)
end
cuffs({outfit = 1})
cuffs({outfit = 8, jacket = 3})
cuffs({outfit = 8, top = 2, coat = 4})
cuffs({outfit = 8, top = 6}, 1.65, 1.65)
cuffs({outfit = 8, top = 5, coat = 8}, 1.32, 1.32)
cuffs({outfit = 8, top = 34}, nil, 0)
cuffs({outfit = 8, top = 57, vest = 10, coat = 105}, 0, 0)
cuffs({outfit = 8, top = 56, vest = 9}, 0.83, 0.83)
cuffs({outfit = 8, top = 58, coat = 106})
cuffs({outfit = 8, top = 59, coat = 105}, 1.25, 1.25)
cuffs({outfit = 8, top = 62, coat = 110}, 0.82, 0.82)
cuffs({outfit = 8, top = 63, vest = 12}, 0.65, 0.65)
cuffs({outfit = 8, top = 64, coat = 113})
cuffs({outfit = 8, top = 65})
cuffs({outfit = 8, top = 65, armwear = 33}, 1.62, 1.62)
cuffs({outfit = 8, top = 66}, 0.72, 0.72)
cuffs({outfit = 8, top = 67})
cuffs({outfit = 8, vest = 11, coat = 113}, 0, 0)
cuffs({outfit = 8, vest = 12}, 0.32, 0.32)
cuffs({outfit = 8, top = 64, coat = 111}, 0.62, 0.62)
cuffs({outfit = 8, top = 64, coat = 112}, 0.84, 0.84)
cuffs({dress = 56, top = 64}, 0.53, 0.53)
cuffs({dress = 57, top = 65}, 0.44, 0.44)
cuffs({dress = 58, top = 65}, 0, 0)
cuffs({dress = 18, top = 6}, 0, 0.53)
cuffs({dress = 37, top = 6}, 0)
cuffs({costume = 3, coat = 2}, 1.48, 1.48)
cuffs({costume = 20, coat = 2})
cuffs({costume = 21, coat = 2}, 0.71, 0.71)
cuffs({costume = 22, coat = 2}, 0.46, 0.46)
cuffs({costume = 23, coat = 2}, 0, 0)
cuffs({costume = 24, coat = 2}, 1.23, 1.23)
cuffs({costume = 25, armwear = 33}, 1.62, 1.62)
cuffs({costume = 25})
cuffs({costume = 26})
cuffs({costume = 26, armwear = 33}, 1.62, 1.62)
cuffs({costume = 27}, 1.18, 1.18)
cuffs({costume = 28}, 1.34, 1.34)
cuffs({costume = 29})
cuffs({costume = 30, armwear = 33})
cuffs({costume = 31}, 1.60, 1.60)
cuffs({costume = 32}, 0.61, 0.61)
cuffs({costume = 33}, 0.845, 0.845)
cuffs({costume = 34}, 0, 0)
cuffs({costume = 35}, 0, 0)
cuffs({swim = 17})
cuffs({outfit = 8, swimTop = 11})
cuffs({outfit = 8, vest = 2, swimTop = 11})
cuffs({outfit = 8, top = 2, swimTop = 11})
cuffs({outfit = 8, top = 5, swim = 21, swimTop = 11}, 0.53, 0.53)
for cut = 18, #Armwear.names do
    local storm = cut == 33 and 1.62 or nil
    cuffs({outfit = 8, top = 34, armwear = cut}, storm, 0)
    cuffs({outfit = 8, jacket = 3, armwear = cut}, storm, storm)
    cuffs({outfit = 8, top = 6, armwear = cut}, 1.65, 1.65)
    cuffs({dress = 9, armwear = cut}, 0, 0)
    cuffs({dress = 28, armwear = cut}, storm, storm)
    cuffs({dress = 29, armwear = cut}, 0, 1.28)
    cuffs({dress = 37, armwear = cut}, 0, storm)
end
require("tests.gala_wardrobe")
print("PASS armwear | " .. count .. " cut, side, hand and classic glove combinations on both rigs")
