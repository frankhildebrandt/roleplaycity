local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Read a comma separated selection such as top=16,bottom=60. Bare legs and a plain torso show the cloth.
local function selection(text, body)
    local look = Look.neutral()
    look.body, look.hair, look.outfit, look.trousers, look.socks, look.shoes = body, 59, 8, 8, 4, 4
    for key, value in text:gmatch("(%w+)=(%d+)") do
        assert(Look.limits[key] and tonumber(value) <= Look.limits[key], key)
        look[key] = tonumber(value)
    end
    return look
end

-- Every row plays one uninterrupted action at 60 Hz and shows eight moments of it, in seconds.
local actions = {
    {name = "brake", yaw = 1.38, times = {0.4, 0.6, 1.0, 1.78, 1.86, 1.95, 2.10, 2.6}, move = function(p, t)
        p.speed = t > 0.4 and t < 1.8 and 5.8 or 0
    end},
    {name = "turn", yaw = 0.3, times = {0.4, 0.8, 1.0, 1.2, 1.32, 1.42, 1.58, 2.2}, move = function(p, t)
        p.speed = t < 1.3 and 1.55 or 0
        p.yaw = p.yaw + (t > 0.6 and t < 1.3 and 4 / 60 or 0)
    end},
    {name = "wave", yaw = -0.34, times = {0.4, 0.55, 0.7, 0.9, 1.3, 1.9, 2.2, 2.6}, move = function(p, t)
        p.speed, p.state.wave = 0, t > 0.4 and math.max(0, 2.2 - t) or 0
    end},
    {name = "sit", yaw = 0.9, times = {0.4, 0.55, 0.65, 0.8, 1.6, 1.75, 1.85, 2.4}, move = function(p, t)
        p.speed, p.state.sitting = t < 0.4 and 1.55 or 0, t > 0.42 and t < 1.6 or nil
    end},
}

local function shoot(renderer, p, x, y, w, h, scale)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0.85, 2)
    p.avatar:draw(renderer, p, p.time)
    renderer:endShadow()
    overlay.clip(x, y, w, h)
    renderer:studio(14.7 * scale, 0.86 * scale, 26, x + w / 2, y + h / 2, true, 0)
    p.avatar:draw(renderer, p, p.time)
    renderer:finish()
    overlay.unclip()
end

return function(renderer, text)
    local w, h = 260, 330
    Studio.resize(8 * w, #actions * h)
    for body = 1, 2 do
        local look = selection(text, body)
        window.begin()
        overlay.clear(0x4c6d6c)
        for row, action in ipairs(actions) do
            local p = {id = 1, x = 0, z = 0, distance = 0, yaw = action.yaw, avatar = Avatar.new(),
                state = {walk = 1, wave = 0, look = Look.encode(look)}}
            local column = 1
            for frame = 0, 160 do
                p.time = frame / 60
                action.move(p, p.time)
                p.distance = p.distance + p.speed / 60
                p.avatar:animate(p, p.time)
                if action.times[column] and p.time >= action.times[column] then
                    shoot(renderer, p, (column - 1) * w, (row - 1) * h, w, h, body == 1 and 1.075 or 1)
                    column = column + 1
                end
            end
        end
        local name = "stofffilm-" .. text:gsub("[=,]", "-") .. "-" .. body
        assert(window.screenshot("build/" .. name .. ".png"))
        window.finish()
    end
    print("PASS cloth | reel " .. text)
end
