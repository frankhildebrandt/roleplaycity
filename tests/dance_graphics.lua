local Avatar = require("games.linden.avatar")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Poles = require("games.linden.poles")
local Stature = require("games.linden.character.stature")
local Styles = require("games.linden.character.animation.dances")
local Studio = require("tests.studio")

-- check3d dances [id or style] [back=pack left=suitcase right=coffee] draws one loop of each dance from the front and the
-- side, on flat shoes and heels, with these things on the back and in the hands. A link appears between two dances.
local columns, tile, tall = 12, 150, 232
local gear = {}
for i = 3, #arg do
    local place, id = arg[i]:match("^(%w+)=(%w+)$")
    if place then gear[place] = id end
end
local views = {
    {body = 1, yaw = 0.16}, {body = 1, yaw = -1.35}, {body = 2, yaw = 0.16, heels = true}, {body = 2, yaw = 1.2},
}
window.open(1200, 900, "Tänze", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build/dances"))
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()
local pole = Geometry.new()
pole:box(0, 1.65, 0, 0.045, 3.3, 0.045, 0xc9c4c6)
pole:upload()
Poles[#Poles + 1] = {x = 0, z = 0}

local function dancer(view)
    local look = Look.neutral()
    look.body, look.hair = view.body, view.body == 1 and 3 or 6
    look.outfit, look.trousers, look.shoes = 4, view.body == 1 and 1 or 5, 2
    if view.heels then look.skirt, look.skirtColor, look.shoeCut, look.shoeColor = 9, 9, 19, 1 end
    for _, field in ipairs(Figure.fields) do look[field] = view.size or 5 end
    local player = {id = 1, speed = 0, distance = 0, x = 0, z = 0, yaw = view.yaw, state = {wave = 0, look = Look.encode(look), gear = gear}}
    if view.pole then player.x, player.z = 0.5 * math.sin(view.yaw), 0.5 * math.cos(view.yaw) end
    return player
end

-- A dance at the pole needs room for the climb.
local function draw(avatar, player, x, y, width, height, label, room)
    local look = avatar.look
    local scale = Stature.scale(look.body, look.height) * (look.body == 1 and 1 or 0.935)
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0.95, 2)
    avatar:draw(renderer, player, 0)
    renderer:endShadow()
    overlay.clip(math.floor(x), math.floor(y), math.ceil(width), math.ceil(height))
    local _, rows = window.size()
    renderer:studio(4.9 * room * scale * rows / height, 1.10 * room * scale, 26, x + width / 2, y + height / 2, true)
    if room > 1 then renderer:draw(pole, 0, 0, 0, 0, 0, 0) end
    avatar:draw(renderer, player, 0)
    renderer:finish()
    fonts.bold:draw(label, x + 7, y + 5, 12, 0xfff9ee, 0)
    overlay.unclip()
end

-- Dance a whole loop before the first picture, so every row shows the settled dance.
local function sheet(dance)
    Studio.resize(tile * columns, tall * #views)
    window.begin()
    overlay.clear(0x446268)
    local frames = math.floor(dance.period * 60 + 0.5)
    for row, view in ipairs(views) do
        view.pole = dance.pole
        local avatar, player = Avatar.new(), dancer(view)
        player.state.emote = dance.id
        for frame = -frames, frames - 1 do
            player.state.wave = 2 - 2 * (frame % frames) / frames
            avatar:animate(player, frame / 60 + 20)
            local column = frame * columns / frames
            if column >= 0 and math.floor(column) > math.floor((frame - 1) * columns / frames) then
                draw(avatar, player, math.floor(column) * tile, (row - 1) * tall, tile, tall,
                     ("%.1f"):format(frame / 60 * dance.rate), dance.pole and 1.35 or 1)
            end
        end
    end
    assert(window.screenshot(("build/dances/%02d.png"):format(dance.id)))
    window.finish()
end

-- One beat of a dance before the link and two of the one after it.
local function passage(link)
    local first, second
    for _, style in ipairs(Styles) do
        for _, dance in ipairs(style) do
            if not dance.pole and (link.from == "any" or dance.form == link.from) then first = first or dance end
            if not dance.pole and (link.from == "any" or dance.form == link.to) then second = second or dance end
        end
    end
    Studio.resize(tile * columns, tall * #views)
    window.begin()
    overlay.clear(0x446268)
    local tempo, whole = first.tempo, 1 + link.beats + 2
    local frames = math.floor(whole * 3600 / tempo + 0.5)
    for row, view in ipairs(views) do
        local avatar, player = Avatar.new(), dancer(view)
        for frame = -120, frames - 1 do
            local beat = frame / 3600 * tempo - 1
            local move, at = first, beat + 1 + first.cue - 1
            if beat >= link.beats then move, at = second, beat - link.beats elseif beat >= 0 then move, at = link, beat end
            player.state.emote, player.state.tempo = move.id, tempo
            player.state.wave = 2 - 2 * (at / move.beats % 1)
            avatar:animate(player, frame / 60 + 20)
            local column = math.floor(frame * columns / frames)
            if frame >= 0 and column > math.floor((frame - 1) * columns / frames) then
                draw(avatar, player, column * tile, (row - 1) * tall, tile, tall, ("%.1f"):format(beat), 1)
            end
        end
    end
    assert(window.screenshot(("build/dances/%02d.png"):format(link.id)))
    window.finish()
end

local wanted, found = arg[3] and not arg[3]:find("=") and arg[3] or nil, false
for _, style in ipairs(Styles) do
    for _, dance in ipairs(style) do
        if not wanted or tonumber(wanted) == dance.id or wanted:lower() == style.label:lower() then
            found = true
            sheet(dance)
            print(("PASS %d %s"):format(dance.id, dance.label))
        end
    end
end
for _, link in ipairs(Styles.links) do
    if not wanted or tonumber(wanted) == link.id or wanted:lower() == Styles.links.label:lower() then
        found = true
        passage(link)
        print(("PASS %d %s"):format(link.id, link.label))
    end
end
assert(found, "Erwartet wird eine Tanznummer oder ein Stil")
