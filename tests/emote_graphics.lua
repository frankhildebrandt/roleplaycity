local Avatar = require("games.linden.avatar")
local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")

-- Keep the same avatar throughout each row so the pictures include the transitions between frames.
local frames = {0, 9, 16, 23, 34, 41, 48, 61, 86, 100, 110, 120}
local rows = {
    {body = 1, height = 5, size = 5, yaw = 0.16, first = 1, next = 5},
    {body = 2, height = 1, size = 1, yaw = -0.5, first = 10},
    {body = 1, height = 9, size = 9, yaw = -0.98, first = 9, next = 12},
    {body = 2, height = 1, size = 9, yaw = 0.18, first = 11, device = 3},
}
-- Keep the hidden OpenGL window within the usable desktop width on Retina displays.
local width = window.backend and 232 or 154
window.open(width * #frames, math.floor(width * 266 / 232) * #rows, "Gestenablauf", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build/emotes"))
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

local function actor(row)
    local look = Look.neutral()
    look.body, look.height, look.build = row.body, row.height, row.size
    look.fitness, look.hair, look.outfit = row.size == 9 and 1 or 5, row.body == 1 and 3 or 6, 1
    for _, field in ipairs(Figure.fields) do look[field] = row.size end
    return {id = 1, speed = 0, distance = 0, x = 0, z = 0, yaw = row.yaw, state = {wave = 0, look = Look.encode(look)}}
end

local function draw(avatar, player, column, row, frame)
    local w, h = window.size()
    local width, height = w / #frames, h / #rows
    local x, y = (column - 1) * width, (row - 1) * height
    local look = avatar.look
    local scale = Stature.scale(look.body, look.height) * (look.body == 1 and 1 or 0.935)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0.95, 2)
    avatar:draw(renderer, player, 0)
    renderer:endShadow()
    overlay.clip(math.floor(x), math.floor(y), math.ceil(width), math.ceil(height))
    renderer:studio(14.5 * scale, 1.38 * scale, 26, x + width / 2, y + height / 2, true)
    avatar:draw(renderer, player, 0)
    renderer:finish()
    fonts.bold:draw(("%.2f s"):format(frame / 60), x + 7, y + 5, 12, 0xfff9ee, 0)
    overlay.unclip()
end

-- The last sheet switches gesture, cancels, or takes a call after the fifth picture.
local function sheet(name, id)
    window.begin()
    overlay.clear(0x446268)
    for row, profile in ipairs(rows) do
        local avatar, player = Avatar.new(), actor(profile)
        local state, column, gesture, start = player.state, 1, id or profile.first, 0
        for frame = -30, 120 do
            if not id and frame == 35 then
                if profile.device then state.device = profile.device else gesture, start = profile.next, frame - 1 end
            end
            if frame >= 1 then state.emote, state.wave = gesture, gesture and 2 - (frame - start) / 60 or 0 end
            avatar:animate(player, frame / 60 + 0.5)
            if frame == frames[column] then
                draw(avatar, player, column, row, frame)
                column = column + 1
            end
        end
    end
    assert(window.screenshot("build/emotes/" .. name .. ".png"))
    window.finish()
end

assert(not arg[4] or arg[4] == "wechsel" or Emotes[tonumber(arg[4])], "Erwartet wird eine Gestennummer oder wechsel")
for id, emote in ipairs(Emotes) do
    if not arg[4] or tonumber(arg[4]) == id then
        sheet(("%02d"):format(id), id)
        print("PASS " .. emote.label)
    end
end
if not arg[4] or arg[4] == "wechsel" then
    sheet("wechsel")
    print("PASS Wechsel und Abbruch")
end
