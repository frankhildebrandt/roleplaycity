local Avatar = require("games.linden.avatar")
local Clothing = require("games.linden.character.clothing")
local Footwear = require("games.linden.character.footwear")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1680, 1000, "Absatzhöhe", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold
local colors = {3, 9, 6, 8, 47, 3}

-- Share the clothes with the comparison on the square.
local function outfit(body, cut, color, classic)
    local look = Look.neutral()
    look.body, look.hair, look.skin = body, body == 1 and 1 or 5, 3
    look.top, look.topColor = body == 1 and 39 or 25, 2
    look.bottom, look.bottomColor = 40, 30
    look.socks, look.shoes, look.shoeCut = 4, 4, cut
    look.shoeColor, look.shoeAccent = color, 38
    if classic then
        look.bottom, look.shoes, look.socks = 1, classic, classic == 4 and 4 or 1
    end
    return Look.encode(look)
end

-- Keep the same yaw and idle phase across a whole row.
local function dress(p, body, cut, color, classic)
    p.id, p.state.look, p.yaw = 1, outfit(body, cut, color, classic), -1.12
end

-- Measure the rendered skeleton rather than printing the nominal shoe dimensions.
local function eyes(avatar)
    local pose, motion = avatar.pose, avatar.motion
    local _, a = pose:point("eye_l", pose:pivot("eye_l"))
    local _, b = pose:point("eye_r", pose:pivot("eye_r"))
    return motion.offset + (a + b) * motion.scale / 2
end

local function standing(body, title, cuts, classic)
    local w, h = window.size()
    local baseline
    window.begin()
    overlay.clear(0x243b42)
    overlay.glow(w/2, h/2, w, h, 0x86a8a0)
    for i, cut in ipairs(cuts) do
        local p = {x = 0, z = 0, speed = 0, state = {wave = 0}}
        dress(p, body, cut, colors[i], classic and classic[i])
        local avatar = Avatar.new()
        local x, y, width = (i - 0.5) * w/#cuts, h * 0.46, w/#cuts
        avatar:studioShadow(renderer, p, 0, 0.95, 2.5)
        local eye = eyes(avatar)
        baseline = baseline or eye
        renderer:studio(5, 0.95, 26, x, y, true)
        avatar:draw(renderer, p, 0)
        renderer:finish()
        local name = cut == 1 and "Barfuß" or Footwear.names[cut]
        if classic and i > 1 then name = Clothing.labels.shoes[classic[i]] end
        Panel.label(font, name, x, h - 68, 23, 0xfff9ee, width - 18, "center")
        local height = ("Augenhöhe  %.1f cm"):format(eye * 100):gsub("%.", ",")
        Panel.label(font, height, x, h - 36, 18, 0xbce7db, width - 18, "center")
        print(("rig %d  %-20s  eyes %.1f mm  gain %+.1f mm"):format(body, name, 1000*eye, 1000*(eye-baseline)))
    end
    assert(window.screenshot("build/" .. title .. "-" .. body .. ".png"))
    window.finish()
end

local function details(body)
    local pairs = {19, 27, 28, 29, 30, 31, 34, 38, 42, 43, 44, 45, 46, 47, 41}
    Studio.sheet(renderer, "fussbett-" .. body, 5, 3, function(p, i)
        dress(p, body, pairs[i], colors[(i-1)%#colors+1])
        p.yaw, p.center = -1.37, 0.064
        return 2.92, 0.155, 0
    end, function(i, x, y, w, h)
        Panel.label(font, Footwear.names[pairs[i]], x, y + h/2 - 20, 18, 0xfff9ee, w - 24, "center")
    end)
    Studio.sheet(renderer, "absatzhaltung-" .. body, 4, 2, function(p, i)
        dress(p, body, i <= 4 and 1 or 29, 47)
        local column = (i-1)%4 + 1
        p.speed, p.lead, p.yaw = ({0, 1.55, 5.8, 0})[column], 76, -1.51
        p.state.sitting = column == 4
        return 9.55, 0.93, 1.5
    end)
end

for body = 1, 2 do
    standing(body, "absatzhoehe", {1, 25, 16, 28, 29, 46})
    standing(body, "klassisch", {1, 1, 1, 1}, {4, 1, 2, 3})
    details(body)
end
require("tests.heel_square")(outfit)
assert(not window.visible())
