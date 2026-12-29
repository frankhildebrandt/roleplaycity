local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1640, 960, "Backbord", true)
assert(not window.visible())
window.limit(0)
if window.renderSize() > 2000 then Studio.resize(820, 480) end
local renderer = Renderer.new(1024, require("engine.client.shader"))

local shoes = {13, 11, 155, 14, 2, 11, 2, 12, 3, 5}
local groups = {
    {slot = "costume", first = 26, dyes = {27, 23, 2, 54, 91, 48, 85, 71, 96, 106}},
    {slot = "briefs", first = 34, dyes = {27, 85, 97, 90, 47, 29, 16, 92}},
    {slot = "stockings", first = 28, dyes = {27, 71, 47, 9, 14, 97, 32, 96}},
}

-- Check the encoded selection and the actual GPU parts before posing the same avatar in the studio.
local function fitted(look, slot, expectedSkin, expectedCloth)
    local code = Look.encode(look)
    local saved = Look.decode(code)
    assert(saved[slot] == look[slot] and Look.encode(saved) == code)
    local _, parts = Wardrobe.fit(saved)
    local skin, cloth = 0, 0
    for _, part in ipairs(parts) do
        if part.kind == 16 then skin = skin + 1 end
        if part.kind == 15 then
            assert(part.mesh and part.texture and not part.transparent)
            cloth = cloth + 1
        end
    end
    assert(skin == (expectedSkin or (slot == "stockings" and 2 or 0)))
    assert(cloth == (expectedCloth or (slot == "stockings" and 3 or 2)), slot .. look[slot])
    return code
end

local function dress(body, group, i)
    local look = Look.neutral()
    look.body, look.hair, look.socks = body, body == 1 and 2 or 7, 4
    look[group.slot], look[group.slot .. "Color"] = group.first + i - 1, group.dyes[i]
    if group.slot == "costume" then
        look.shoeCut = shoes[i]
    else
        look.outfit, look.trousers, look.shoes, look.bra, look.braColor = 8, 8, 4, 3, 30
        if group.slot == "stockings" then look.briefs, look.briefsColor = 6, 30 end
    end
    return look
end

-- A real approach supplies the contact phase and knee bend before the captured frame.
local function pose(p, look, name, i)
    p.id, p.yaw = 1, -0.15
    if name == "back" then
        p.yaw, look.build, look.fitness = math.pi + 0.21, 1, 1
    elseif name == "walk" then
        p.speed, p.lead, p.yaw = 1.55, 60 + 4*i, -1.14
        for _, key in ipairs(Figure.fields) do look[key] = 1 end
    elseif name == "run" then
        p.speed, p.lead, p.yaw, look.build, look.fitness = 5.8, 37 + i, 0.64, 9, 7
        if look.stockings > 1 then look.shoeCut = 2 end
    elseif name == "seat" then
        p.state.sitting, p.yaw, p.tilt, look.build, look.fitness = true, -0.61, math.rad(-12), 9, 1
        for _, key in ipairs(Figure.fields) do look[key] = 9 end
    end
end

local function frame(p, look, slot)
    local scale = look.body == 1 and 1 or 0.91
    if slot == "stockings" then
        if p.state.sitting then
            p.center = 0.087
            return 4.7, 0.34
        end
        return (p.speed > 0 and 5.6 or 3.65) * scale, 0.39 * scale
    elseif slot == "briefs" then
        if p.state.sitting then
            p.center = 0.066
            return 5.2, 0.43
        end
        if look.briefs == 39 or look.briefs == 40 then return (p.speed > 0 and 5.5 or 4.7) * scale, 0.68 * scale end
        return (p.speed > 0 and 4.1 or 3.0) * scale, 0.876 * scale
    end
    if p.state.sitting then return 7.5, 0.716 end
    return look.body == 1 and 8.85 or 8.4, look.body == 1 and 0.915 or 0.86
end

for _, group in ipairs(groups) do
    for body = 1, 2 do
        for _, name in ipairs({"front", "back", "walk", "run", "seat"}) do
            local path = table.concat({"backbord", group.slot, body, name}, "-")
            Studio.sheet(renderer, path, #group.dyes / 2, 2, function(p, i)
                local look = dress(body, group, i)
                pose(p, look, name, i)
                p.state.look = fitted(look, group.slot)
                local distance, target = frame(p, look, group.slot)
                return distance, target, 2
            end)
        end
    end
end

-- Look across the folded hood, including the braid and loose ends at walking speed.
local styles = {8, 7, 49, 6}
Studio.sheet(renderer, "backbord-hood", 4, 2, function(p, i)
    local body, style = math.ceil(i / 4), (i - 1) % 4 + 1
    local look = dress(body, groups[1], 10)
    look.hair, look.color, look.build = styles[style], 5, style <= 2 and 1 or 9
    local angle = Wardrobe.collar(look)
    assert(angle > 0 and angle < 0.5)
    p.id, p.yaw, p.state.look = 1, style % 2 == 1 and 2.92 or 1.83, fitted(look, "costume")
    if style > 2 then p.lead, p.speed = 30, 1.55 end
    return 3.78, body == 1 and 1.49 or 1.41, 2
end)

-- A long suit replaces both legs. Long underwear and boots crop the knit without drawing a second cuff.
local layers = {
    {costume = 26, stockings = 28, shoeCut = 13, gloves = 2},
    {costume = 32, stockings = 32, shoeCut = 2, relief = true},
    {costume = 34, stockings = 35, shoeCut = 3, relief = true},
    {costume = 33, stockings = 29, shoeCut = 12},
    {briefs = 34, stockings = 34, shoeCut = 11, top = 5, relief = true},
    {briefs = 39, stockings = 30, shoeCut = 14, top = 4},
    {briefs = 40, stockings = 29, shoeCut = 13, top = 50},
    {briefs = 37, stockings = 28, shoeCut = 58, top = 11},
}
for body = 1, 2 do
    Studio.sheet(renderer, "backbord-layers-" .. body, 4, 2, function(p, i)
        local item = layers[i]
        local group = item.costume and groups[1] or groups[2]
        local look = dress(body, group, item[group.slot] - group.first + 1)
        look.top, look.bra, look.gloves = item.top or 1, 1, item.gloves or 1
        look.stockings, look.stockingsColor, look.stockingsPrint = item.stockings, 47, 128
        look.shoeCut, look.shoeColor, look.shoeAccent = item.shoeCut, 30, 2
        p.yaw, p.lead, p.speed = 0.79, 45 + i, 1.55
        local full = item.costume == 26 or item.costume == 33
        p.state.look = fitted(look, group.slot, full and 1 or 2, item.relief and 3 or 2)
        return body == 1 and 9 or 8.5, body == 1 and 0.93 or 0.87, 2
    end)
end

-- A short turnover fits below the ski hem. The high work boot still leaves room for a knee pad.
local clearance = {
    {briefs = 39, stockings = 29, shoe = 14, visible = true},
    {briefs = 41, stockings = 30, shoe = 2},
    {briefs = 34, stockings = 35, shoe = 12, visible = true},
    {briefs = 34, stockings = 29, shoe = 12},
}
Studio.sheet(renderer, "backbord-clearance", 4, 2, function(p, i)
    local body, item = math.ceil(i / 4), clearance[(i - 1) % 4 + 1]
    local look = dress(body, groups[2], item.briefs - groups[2].first + 1)
    look.stockings, look.stockingsColor, look.shoeCut = item.stockings, 54, item.shoe
    p.yaw, p.lead, p.speed = 0.69, 51, 1.55
    p.state.look = fitted(look, "briefs", 2, item.visible and 3 or 2)
    return frame(p, look, "stockings")
end)
print("PASS Backbord | 26 cuts on both rigs, front, back, walk, sprint, seated, hood and mixed layers")
