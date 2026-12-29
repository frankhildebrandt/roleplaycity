local Ink = require("games.linden.tattoos.codec")
local Studio = require("tests.armwear_studio")
local designs = {}
for i, region in ipairs(Ink.regions) do
    if region.name:match("^Oberarm.*außen") or region.name:match("^Unterarm.*außen")
        or region.name:match("^Handrücken") then
        local design = Ink.default()
        design.motif, design.size, design.dye = 4, 9, 2
        designs[i] = design
    end
end
local ink = assert(Ink.encode(designs))
local labels = {"Frei", "Netz", "Oper", "Hemd", "Jacke", "Kurzarm", "Klassisch", "Gemustert", "Rashguard"}

-- On the opposite side the saved classic glove must remain identical, including its print.
local function sheet(name, tattoo, worn)
    return Studio.sheet(name, #labels, 2, function(look, view, i)
        local j = (i - 1) % #labels + 1
        look.body = i <= #labels and 1 or 2
        local opposite = j == 7 or j == 8
        look.armwear = worn and j > 1 and (j == 2 and 7 or 10) or 1
        look.armSide, look.armEnd, look.armColor = opposite and 2 or 3, (j == 3 or opposite) and 3 or 1, 9
        if j == 4 then look.outfit, look.vest = 1, 1 end
        if j == 5 then look.jacket = 2 end
        if j == 6 then look.top = 5 end
        if opposite then look.gloves, look.glovesPrint = 3, j == 7 and 1 or 9 end
        if j == 9 then look.swimTop, look.top = 11, look.body == 1 and 1 or 2 end
        view.ink = tattoo and ink or nil
        return labels[j]
    end)
end

local function capture(render, ...)
    local path = render("probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw", ...)
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    local w, h = window.renderSize()
    assert(os.remove(path) and #pixels == 4 * w * h)
    return pixels
end

-- Compare the arm only. The opposite shoulder and its shadow can enter the edge of a tile.
local function changes(a, b, i, columns, half)
    half = half or 0.17
    local w, h = window.renderSize()
    local width, height = w / columns, h / 2
    local x0, y0 = (i - 1) % columns * width, math.floor((i - 1) / columns) * height
    local count = 0
    for y = math.floor(y0 + 0.22 * height), math.floor(y0 + 0.89 * height) do
        for x = math.floor(x0 + (0.5 - half) * width), math.floor(x0 + (0.5 + half) * width) do
            local k = 1 + 4 * (y*w + x)
            if math.abs(a:byte(k) - b:byte(k)) > 12 then count = count + 1 end
        end
    end
    return count
end

sheet("layers", true, true)
local original, plain, marked = capture(sheet, false, false), capture(sheet, false, true), capture(sheet, true, true)
for i = 1, #labels * 2 do
    local j = (i - 1) % #labels + 1
    local cloth, tattoo = changes(original, plain, i, #labels), changes(plain, marked, i, #labels)
    local visible = j == 2 or j == 3 or j == 6
    local message = ("%s (tile %d): %d cloth and %d ink pixels"):format(labels[j], i, cloth, tattoo)
    assert(visible and cloth > 2000 or not visible and cloth == 0, message)
    assert(j == 3 and tattoo == 0 or j ~= 3 and tattoo > 200, message)
end

-- Compare the same hand, dye and pose. Only the open lace ground may show the tattoo.
local function evening(name, tattoo, shift)
    return Studio.sheet(name, 3, 2, function(look, view, i)
        look.body = i <= 3 and 1 or 2
        look.armwear, look.armEnd, look.armColor = 25 + 3 * ((i - 1 + shift) % 3), 3, 9
        look.armSize, look.build, look.fitness = i <= 3 and 9 or 1, i <= 3 and 9 or 1, i <= 3 and 7 or 1
        look.dress, look.dressColor, look.ringR4 = 30, 2, 2
        view.hand, view.angle, view.distance = true, 1.23, 1.44
        view.ink = tattoo and ink or nil
    end)
end

local dyed, inked, nextCloth = capture(evening, false, 0), capture(evening, true, 0), capture(evening, false, 1)
for i = 1, 6 do
    local surface, tattoo = changes(dyed, nextCloth, i, 3), changes(dyed, inked, i, 3)
    local message = ("Formal glove %d: %d material and %d ink pixels"):format(i, surface, tattoo)
    assert(surface > 2000, message)
    assert(i % 3 == 2 and tattoo > 40 or i % 3 ~= 2 and tattoo == 0, message)
end

-- Recolour just the glove to measure its projected area at every arm circumference.
local function sizes(name, color)
    return Studio.sheet(name, 9, 2, function(look, view, i)
        look.body, look.armSize = i <= 9 and 1 or 2, (i - 1) % 9 + 1
        look.armwear, look.armEnd, look.armColor = 25, 3, color
        look.dress, look.dressColor = 30, 2
        view.angle, view.distance = 1.33, 3.75
    end)
end
local light, dark = capture(sizes, 2), capture(sizes, 9)
for body = 1, 2 do
    local previous = 0
    for size = 1, 9 do
        local area = changes(light, dark, 9 * (body - 1) + size, 9, 0.48)
        assert(area > previous, ("Rig %d arm size %d: %d pixels after %d"):format(body, size, area, previous))
        previous = area
    end
end
