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

local function capture(tattoo, worn)
    local path = sheet("probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw", tattoo, worn)
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    local w, h = window.renderSize()
    assert(os.remove(path) and #pixels == 4 * w * h)
    return pixels
end

-- Compare the arm only. The opposite shoulder and its shadow can enter the edge of a tile.
local function changes(a, b, i)
    local w, h = window.renderSize()
    local width, height = w / #labels, h / 2
    local x0, y0 = (i - 1) % #labels * width, math.floor((i - 1) / #labels) * height
    local count = 0
    for y = math.floor(y0 + 0.22 * height), math.floor(y0 + 0.89 * height) do
        for x = math.floor(x0 + 0.33 * width), math.floor(x0 + 0.67 * width) do
            local k = 1 + 4 * (y*w + x)
            if math.abs(a:byte(k) - b:byte(k)) > 12 then count = count + 1 end
        end
    end
    return count
end

sheet("layers", true, true)
local original, plain, marked = capture(false, false), capture(false, true), capture(true, true)
for i = 1, #labels * 2 do
    local j = (i - 1) % #labels + 1
    local cloth, tattoo = changes(original, plain, i), changes(plain, marked, i)
    local visible = j == 2 or j == 3 or j == 6
    local message = ("%s (tile %d): %d cloth and %d ink pixels"):format(labels[j], i, cloth, tattoo)
    assert(visible and cloth > 2000 or not visible and cloth == 0, message)
    assert(j == 3 and tattoo == 0 or j ~= 3 and tattoo > 200, message)
end
