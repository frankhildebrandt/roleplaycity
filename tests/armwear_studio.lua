local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = {}

-- Crop around animated joints so even the fingertips of a raised hand stay in frame.
local function centre(pose, side, hand)
    local function point(joint)
        local bone = joint .. "_" .. side
        return pose:point(bone, pose:pivot(bone))
    end
    if hand then return point("middle_01") end
    local x, y, z = point("lowerarm")
    local a, b, c = point("hand")
    return 0.6*x + 0.4*a, 0.6*y + 0.4*b, 0.6*z + 0.4*c
end

-- Keep all comparison tiles in one repeatable pose. Gesture tiles use the in-game arm solver.
local function prepare(look, view)
    local player = {id = 1, speed = view.frames and 5.8 or 0, x = 0, z = 0, yaw = 0, ink = view.ink,
                    state = {look = Look.encode(look), wave = view.emote and 1.1 or 0, emote = view.emote,
                             dressed = view.dressed, duty = view.duty}}
    local avatar = Avatar.new()
    local frames = view.frames or 0
    for frame = 0, frames do
        player.distance = frame * player.speed / 60
        player.z = -player.distance
        avatar:animate(player, 1 + (frame - frames) / 60)
    end
    for _, key in ipairs({"armwear", "armSide", "armEnd", "armColor", "armPrint"}) do
        assert(view.duty or avatar.look[key] == look[key], key)
    end
    local pose, side = avatar.pose, view.left and "l" or "r"
    local sign = view.left and -1 or 1
    local x, y, z = centre(pose, side, view.hand)
    local motion, angle = avatar.motion, sign * (view.angle or 1.05)
    local c, s = math.cos(angle), math.sin(angle)
    motion.x, motion.z, motion.yaw = -x*c - z*s, x*s - z*c, angle
    motion.ground, motion.offset, motion.scale = 0, 0, 1
    return function(renderer) avatar:draw(renderer, player, 1) end, y
end

function Studio.open()
    window.open(1728, 1024, "Armstulpen", true)
    assert(not window.visible())
    window.limit(0)
    Studio.renderer = Renderer.new(1024, require("engine.client.shader"))
    Studio.font = require("engine.client.fonts").new().bold
end

function Studio.sheet(name, columns, rows, setup)
    local renderer = Studio.renderer
    local w, h = window.size()
    local width, height = w / columns, h / rows
    window.begin()
    overlay.clear(0x243b42)
    overlay.glow(w/2, h/2, w*0.82, h*0.83, 0x7d9d97)
    for i = 1, columns * rows do
        local x = ((i - 1) % columns + 0.5) * width
        local y = (math.floor((i - 1) / columns) + 0.5) * height
        local look, view = Look.neutral(), {}
        look.outfit, look.vest, look.vestColor = 8, 2, 3
        look.armwear, look.armEnd, look.armSide, look.armColor, look.armPrint = 10, 1, 1, 1, 1
        local label = setup(look, view, i)
        local draw, target = prepare(look, view)
        local distance = view.distance or (view.hand and 1.59 or look.body == 1 and 3.75 or 3.4)
        renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 1, target, 2)
        draw(renderer)
        renderer:endShadow()
        overlay.clip(math.floor(x - width/2 + 0.5), math.floor(y - height/2 + 0.5), math.ceil(width), math.ceil(height))
        renderer:studio(distance, target, 26, x, y, true)
        draw(renderer)
        renderer:finish()
        if label then
            local cy = y + height/2 - 18
            overlay.rect(x - width/2 + 5, cy - 13, width - 10, 26, 6, 0xc410232b)
            Panel.label(Studio.font, label, x, cy, 15, 0xfff9ee, width - 16, "center")
        end
        overlay.unclip()
    end
    local path = "build/armwear-" .. name .. (name:match("%.raw$") and "" or ".png")
    assert(window.screenshot(path))
    window.finish()
    assert(not window.visible())
    return path
end

return Studio
