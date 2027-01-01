local Avatar = require("games.linden.avatar")
local Motion = require("games.linden.character.motion")
local Stature = require("games.linden.character.stature")
local Studio = {}

-- Let the drawable catch up after resizing a hidden desktop window for tall contact sheets.
function Studio.resize(width, height)
    window.resize(width, height)
    for _ = 1, 4 do
        window.begin()
        overlay.clear(0x243b42)
        window.finish()
    end
end

-- Place the face consistently within a tile, including when a profile is rotated.
function Studio.portrait(p, look, rows)
    local scale = Stature.scale(look.body, look.height)
    p.center = -math.sin(p.yaw) * 0.060 / (0.48 * rows)
    return 0.1 + rows * 1.04 * scale, Motion.eyeHeight(look.body, false, look.height) - 0.052 * scale
end

-- Build a natural step from consecutive samples ending at the centre of the tile. "live" changes the state on the way and
-- gets the seconds that are left.
function Studio.approach(avatar, p, time)
    local x, z = p.x, p.z
    for frame = p.lead, 1, -1 do
        local remaining = frame * p.speed / 60
        p.x, p.z = x + math.sin(p.yaw) * remaining, z + math.cos(p.yaw) * remaining
        p.distance = (p.lead - frame) * p.speed / 60
        if p.live then p:live(frame / 60) end
        avatar:animate(p, time - frame / 60, p.actors, p.world)
    end
    p.x, p.z, p.distance = x, z, p.lead * p.speed / 60
end

-- An unnamed sheet returns its pixels to the test instead of keeping a screenshot on disk.
function Studio.sheet(renderer, name, columns, rows, setup, caption)
    local w, h = window.size()
    window.begin()
    local raw = not name or name:match("%.raw$")
    overlay.clear(raw and 0xff00ff or 0x243b42)
    if not raw then overlay.glow(w / 2, h / 2, w * 0.9, h, 0x86a8a0) end
    for i = 1, rows * columns do
        local x = ((i - 1) % columns + 0.5) * w / columns
        local y = (math.floor((i - 1) / columns) + 0.5) * h / rows
        local p = {id = i, speed = 0, yaw = 0.16, x = 0, z = 0, state = {wave = 0}}
        local distance, target, time = setup(p, i)
        time = time or (1 - 1.73 * p.id)
        local avatar = Avatar.new()
        if p.lead then Studio.approach(avatar, p, time) end
        avatar:studioShadow(renderer, p, time, target, p.center and 0.95 or 2.6, p.world)
        overlay.clip(math.floor(x - w / columns / 2 + 0.5), math.floor(y - h / rows / 2 + 0.5),
                     math.ceil(w / columns), math.ceil(h / rows))
        renderer:studio(distance, target, 26, x + (p.center or 0) * h, y, true, p.tilt)
        avatar:draw(renderer, p, time)
        renderer:finish()
        if caption then caption(i, x, y, w / columns, h / rows) end
        overlay.unclip()
    end
    if not name then return require("tests.picture").take("build") end
    assert(window.screenshot("build/" .. name .. (raw and "" or ".png")))
    window.finish()
end

return Studio
