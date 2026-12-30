local BodyHair = require("games.linden.character.body_hair")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1560, 1050, "Körperhaare", true)
assert(not window.visible())
if window.renderSize() > 1700 then window.resize(780, 525) end
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Every figure wears briefs. The lower layer always stays opaque.
local function figure(body)
    local look = Look.neutral()
    look.body, look.hair, look.outfit, look.trousers, look.socks, look.shoes = body, 9, 8, 8, 4, 4
    look.bra, look.briefs, look.briefsColor = body == 1 and 17 or 14, 5, 9
    return look
end

-- Show all forms of one area in a row per body, seen from the side where they grow.
local views = {
    chest = {0, 1.28, 3.3}, back = {math.pi, 1.28, 3.3}, arms = {-1.1, 1.30, 2.6}, forearms = {-1.1, 1.12, 2.6},
    buttocks = {math.pi, 0.93, 2.2}, legs = {0.5, 0.55, 4.4}, intimate = {0.25, 0.98, 2.0},
}
for _, area in ipairs(BodyHair.areas) do
    local count = #BodyHair.labels[area.form] - 1
    local columns = math.min(count, 6)
    local lines = math.ceil(count / columns)
    local yaw, target, distance = unpack(views[area.key])
    Studio.sheet(renderer, "koerperhaar-" .. area.key, columns, 2 * lines, function(p, i)
        local body = i > columns * lines and 2 or 1
        local form = (i - 1) % (columns * lines) + 2
        if form > count + 1 then form = 1 end
        local look = figure(body)
        look[area.form], look[area.length] = form, 3
        if area.key == "intimate" then look[area.length] = form == 5 and 5 or 4 end
        p.yaw, p.state.look = yaw, Look.encode(look)
        local scale = Stature.scale(body, look.height)
        return distance * scale * (lines > 1 and 1.5 or 1), target * scale * (body == 2 and 0.92 or 1), 1.75
    end)
end

-- All lengths, curls and dyes on a whole figure.
Studio.sheet(renderer, "koerperhaar-laengen", 6, 2, function(p, i)
    local look = figure(1)
    for _, area in ipairs(BodyHair.areas) do
        look[area.form], look[area.length] = area.key == "intimate" and 5 or 5, (i - 1) % 6 + 1
        look[area.color] = i > 6 and i + 3 or 1
    end
    look.bodyHairCurl = (i - 1) % 4 + 1
    p.yaw, p.state.look = i > 6 and 2.6 or 0.35, Look.encode(look)
    return 5.6, 0.93, 1.75
end)

-- Long hair lies down, stands up or does both.
Studio.sheet(renderer, "koerperhaar-fall", #BodyHair.falls, 2, function(p, i)
    local look = figure(2)
    for _, area in ipairs(BodyHair.areas) do
        if area.key ~= "intimate" then look[area.form], look[area.length] = 4, i > #BodyHair.falls and 6 or 4 end
    end
    look.bodyHairFall = (i - 1) % #BodyHair.falls + 1
    p.yaw, p.state.look = 0.35, Look.encode(look)
    return 4.6, 0.80, 1.75
end)
print("body hair pictures written to build/")
