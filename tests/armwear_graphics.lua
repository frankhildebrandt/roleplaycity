local Armwear = require("games.linden.character.armwear")
local Figure = require("games.linden.character.figure")
local Studio = require("tests.armwear_studio")

Studio.open()
if arg[3] == "gala" then return require("tests.gala_graphics") end
Studio.sheet("waschgang", 4, 2, function(look, view, i)
    local j = (i - 1) % 4 + 1
    look.body = i <= 4 and 1 or 2
    look.armwear, look.armEnd, look.armColor = 32, 3, 60
    view.hand, view.left = j == 2 or j == 3, j == 3
    if j == 3 then view.emote, view.angle = 1, 0.25 end
    if j == 4 then
        look.armSize, look.fitness, look.build = 9, 7, 9
        view.frames, view.angle = 42, 0.87
    end
    return ({"Flutgriff", "Fingerkuppen", "Winken", "Laufen"})[j]
end)
if arg[3] == "wash" then return end
local colors = {24, 1, 47, 6, 95, 3, 49, 11, 2, 10, 9, 83, 27, 6, 9, 14}
local ends = {1, 2, 2, 1, 3, 2, 1, 3, 3, 2, 1, 1, 2, 3, 2, 1}
for body = 1, 2 do
    Studio.sheet("cuts-" .. body, 8, 2, function(look, view, i)
        look.body, view.left = body, body == 2
        look.armwear, look.armSide, look.armEnd, look.armColor = i + 1, view.left and 2 or 3, ends[i], colors[i]
        return Armwear.names[i + 1]
    end)
end

local function quarter(look, view, i)
    local j = (i - 1) % 5 + 1
    look.body, view.left = i <= 5 and 1 or 2, i > 5
    look.armwear, look.armSide, look.armEnd = 17 + j, view.left and 2 or 3, ({3, 2, 2, 1, 1})[j]
    look.armColor, look.armPrint = ({6, 3, 1, 24, 2})[j], j == 3 and 73 or 1
    view.distance, view.angle = look.body == 1 and 3.28 or 2.97, 1.23
    return Armwear.names[look.armwear]
end
Studio.sheet("viertel", 5, 2, quarter)
Studio.sheet("viertel-bewegung", 5, 2, function(look, view, i)
    local name = quarter(look, view, i)
    local large = i % 2 == 0
    look.build, look.fitness, look.armSize = large and 9 or 1, large and 7 or 1, large and 9 or 1
    view.distance, view.angle = 3.92, 0.81
    if look.armwear == 21 then
        look.hair = 12
        view.frames, view.distance, view.angle = 42, 3.16, 1.12
    else
        view.emote = view.left and 1 or 4
        if view.left then view.angle = 0.29 end
    end
    return name
end)

Studio.sheet("fabrics", 16, 8, function(look, view, i)
    look.body = i <= 64 and 1 or 2
    look.armColor, look.armPrint, look.armEnd = i, i, 3
    view.distance, view.angle = 1.85, 1.33
end)

Studio.sheet("hands", 6, 2, function(look, view, i)
    local j = (i - 1) % 6 + 1
    look.body = i <= 6 and 1 or 2
    look.armEnd, look.armColor = math.min(j, 3), 9
    view.hand, view.left = true, j == 4
    if j > 3 then
        view.emote = j == 4 and 1 or j - 1
        view.angle = ({[4] = 0.25, [5] = 0.53, [6] = 1.12})[j]
    end
    return Armwear.ends[j] or ({"Winken", "Daumen hoch", "Zeigen"})[j - 3]
end)

Studio.sheet("fit", 6, 2, function(look, view, i)
    local j = (i - 1) % 6 + 1
    look.body = i <= 6 and 1 or 2
    local large = j % 2 == 0
    look.build, look.fitness = large and 9 or 1, large and 7 or 1
    for _, key in ipairs(Figure.fields) do look[key] = large and 9 or 1 end
    look.armwear, look.armEnd, look.armColor = j < 3 and 3 or j < 5 and 14 or 10, 3, 128
    look.armPrint = j < 3 and 128 or j < 5 and 91 or 1
    if j >= 5 then view.emote, view.angle, view.distance = 4, 1.34, 4.65 end
    return Armwear.names[look.armwear] .. (large and " · Maximum" or " · Minimum")
end)

Studio.sheet("motion", 4, 2, function(look, view, i)
    local j = (i - 1) % 4 + 1
    look.body = i <= 4 and 1 or 2
    look.armwear, look.armEnd, look.armColor = j < 3 and 3 or 8, j < 3 and 2 or 3, j < 3 and 1 or 9
    view.angle, view.distance = 1.24, 4.12
    if j < 3 then
        view.frames = j == 1 and 42 or 60
    else
        view.left, view.emote, view.angle = j == 3, j == 3 and 1 or 8, 0.62
    end
    return ({"Laufen · 0,7 s", "Laufen · 1 s", "Winken", "Salutieren"})[j]
end)

require("tests.armwear_pixels")
require("tests.gala_graphics")
print("PASS armwear | 31 cuts, both rigs, full fingers, gestures and extreme figures")
