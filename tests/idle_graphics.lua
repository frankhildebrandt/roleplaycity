local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Templates = require("games.linden.editor.templates")
local Walks = require("games.linden.character.animation.walks")
local moment = require("tests.idle_moment")

-- Watch figures wait in a hidden window. Usage: check3d idle [NAME], pictures go to build/idle/NAME.png:
-- "styles-1" and "styles-2" show the six ways to wait of both bodies over half a minute, "acts-1" and "acts-2" every
-- act on slim, broad and thickly dressed figures.
local ground = {height = function() return 0 end, trace = function() return 1 end}
local cell, tall, columns = 190, 330, 9
window.open(cell * columns, tall * 4, "Warten", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
assert(os.ensureDirectory("build/idle"))
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local function figure(id, look, walk)
    local player = {id = id, x = 0, z = 0, yaw = 0, speed = 0, distance = 0, state = {wave = 0, walk = walk, look = Look.encode(look)}}
    return {player = player, avatar = Avatar.new(), look = look}
end

-- Let a figure stand until a moment of the clock, starting early enough to be at ease.
local function wait(one, time)
    for frame = 5 * 30, 0, -1 do one.avatar:animate(one.player, time - frame / 30, nil, ground) end
end

local function draw(one, column, row, yaw, text)
    local avatar, w, h = one.avatar, window.size()
    local wide, high = w / columns, h / 4
    local x, y = (column + 0.5) * wide, (row + 0.5) * high
    local motion, scale = avatar.motion, Stature.scale(one.look.body, one.look.height)
    local turned = motion.yaw
    motion.x, motion.z, motion.yaw = math.cos(yaw) * motion.sway, -math.sin(yaw) * motion.sway, yaw
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0.95, 2)
    avatar:draw(renderer, one.player, 0)
    renderer:endShadow()
    overlay.clip(math.floor(column * wide), math.floor(row * high), math.ceil(wide), math.ceil(high))
    renderer:studio(18.2 * scale, 0.93 * scale, 26, x, y, true)
    avatar:draw(renderer, one.player, 0)
    renderer:finish()
    fonts.bold:draw(text, x - wide / 2 + 8, (row + 1) * high - 18, 12, 0xfff9ee, 0)
    overlay.unclip()
    motion.yaw = turned
end

local function sheet(name, rows, paint)
    window.begin()
    overlay.clear(0x4a666c)
    for row = 0, rows - 1 do
        for column = 0, columns - 1 do paint(column, row) end
    end
    assert(window.screenshot("build/idle/" .. name .. ".png"))
    window.finish()
end

-- Six ways to wait over half a minute. Every tile lies 3.6 seconds after the one before.
local function styles(body)
    local first = body == 1 and {2, 4, 8, 10, 12, 6} or {1, 3, 5, 7, 9, 11}
    for half = 0, 1 do
        local people = {}
        for row = 0, 2 do
            local walk = half * 3 + row + 1
            people[row] = figure(walk + 6 * body, Look.decode(Templates.codes[first[walk] + 1]), walk)
        end
        sheet(("styles-%d-%d"):format(body, half + 1), 3, function(column, row)
            local one, time = people[row], 100 + 3.6 * column
            wait(one, time)
            draw(one, column, row, column == 8 and -1.2 or 0.35, ("%s %.0f s"):format(Walks[one.player.state.walk].label, 3.6 * column))
        end)
    end
end

local shown = {{1, "clasp"}, {1, "hip"}, {3, "akimbo"}, {2, "neck"}, {4, "forearm"}, {6, "shoulders"}, {5, "rock"}, {3, "tap"}}

-- Slim in thin cloth, broad and soft in thin cloth, broad under a coat, long loose hair.
local wear = {
    {build = 1, fitness = 7, height = 7, outfit = 8, top = 5, hair = 9},
    {build = 9, fitness = 1, height = 3, outfit = 8, top = 5, hair = 9},
    {build = 9, fitness = 1, height = 5, outfit = 1, coat = 6, hair = 9},
    {build = 5, fitness = 4, height = 5, outfit = 2, jacket = 2, hair = 6},
}

local function acts(body)
    for view, yaw in ipairs({0.3, -1.25, 2.7}) do
        sheet(("acts-%d-%d"):format(body, view), 4, function(column, row)
            if column == 8 then return end
            local look, act = Look.neutral(), shown[column + 1]
            for key, value in pairs(wear[row + 1]) do look[key] = value end
            look.body, look.trousers = body, 2
            local id, time = moment(act[1], act[2], view == 2 and "l" or "r")
            local one = figure(id, look, act[1])
            wait(one, time)
            draw(one, column, row, yaw, act[2])
        end)
    end
end

local sets = {["styles-1"] = {styles, 1}, ["styles-2"] = {styles, 2}, ["acts-1"] = {acts, 1}, ["acts-2"] = {acts, 2}}
for name, set in pairs(sets) do
    if not arg[3] or arg[3] == name then set[1](set[2]) end
end
print("PASS idle graphics")
