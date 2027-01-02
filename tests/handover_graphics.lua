-- Usage: check3d uebergabe NAME "distance key=value ...;..." [moments] [view]
-- Every row shows one handover from left to right at these seconds after the consent. Keys: good=pistol sit=1 table=1
-- left=1 (the giver), other=1 (the taker uses the left hand), side=1 (next to each other), a=5 and b=2 (looks),
-- ha=9 and hb=1 (sizes), bag=pack (on the back of the giver), hold=suitcase (in the other hands). View: side, top, close.
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Stage = require("tests.handover.stage")
local Templates = require("games.linden.editor.templates")
local world = require("engine.world").new({size = 8, extent = 1, generate = function() end})
local name, view = arg[3], arg[6] or "side"
local moments, rows = {}, {}
for value in (arg[5] or "0.25 0.55 0.85 0.95 1.3 1.7"):gmatch("[%d%.%-]+") do moments[#moments + 1] = tonumber(value) end
for text in arg[4]:gmatch("[^;]+") do
    local row = {distance = tonumber(text:match("^%s*([%d%.]+)"))}
    for key, value in text:gmatch("(%w+)=([%w_]+)") do row[key] = tonumber(value) or value end
    rows[#rows + 1] = row
end
local width = math.floor(2000 / #moments)
local height = math.floor(width * 1.05)
window.open(width * #moments, height * #rows, "Übergabe", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local cameras = {side = {4.6, 0.95, 0.10}, top = {4.6, 0.95, 0.75}, close = {2.0, 1.05, 0.25}}
local camera = cameras[view]
local models = {}

local function furniture(id, x, z, yaw)
    models[id] = models[id] or StaticModel.new("assets/objects/" .. id .. "/model.glb")
    renderer:objects(models[id], 0, {x, 0, z, yaw, 1})
end

local function person(id, code, size, row)
    local look = Look.decode(Templates.codes[code])
    look.height = size or look.height
    return {id = id, x = 0, z = 0, yaw = 0, speed = 0, distance = 0, lift = 0,
            state = {look = Look.encode(look), walk = 1, wave = 0, mode = 2, sitting = row.sit == 1 or nil, gear = {}}}
end

-- Let both run from half a second before the consent up to the moment.
local function play(row, moment)
    local a, b = person(1, row.a or 5, row.ha, row), person(2, row.b or 2, row.hb, row)
    local actors, avatars = {a, b}, {Avatar.new(), Avatar.new()}
    Stage.face(a, b, row.distance)
    if row.side then a.yaw, b.yaw = 0, 0 end
    a.state.gear = {back = row.bag, left = row.left ~= 1 and row.hold or nil, right = row.left == 1 and row.hold or nil}
    b.state.gear = {left = row.other ~= 1 and row.hold or nil, right = row.other == 1 and row.hold or nil}
    local first = -30
    for frame = first, math.floor(moment * 60 + 0.5) do
        Stage.show(a, b, frame / 60, row.good, {row.left == 1 or nil, row.other == 1 or nil})
        if row.bag and frame >= 60 * Stage.contact then a.state.gear.back = nil end
        for i, one in ipairs(actors) do avatars[i]:animate(one, 10 + frame / 60, actors, world) end
    end
    return function()
        for i, one in ipairs(actors) do avatars[i]:draw(renderer, one, 10 + moment) end
        if row.table then furniture("bistrotisch", 0, 0, 0) end
        if row.sit then
            for _, one in ipairs(actors) do furniture("bugholzstuhl", one.x, one.z, one.yaw + math.pi) end
        end
        renderer:submit()
    end
end

window.begin()
overlay.clear(0x243b42)
for r, row in ipairs(rows) do
    for c, moment in ipairs(moments) do
        local draw = play(row, moment)
        renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 2.6, 0.9, 2)
        draw()
        renderer:endShadow()
        overlay.clip((c - 1) * width, (r - 1) * height, width, height)
        renderer:studio(camera[1] * #rows, camera[2], 26, (c - 0.5) * width, (r - 0.5) * height, true, camera[3])
        draw()
        renderer:finish()
        overlay.unclip()
    end
end
assert(window.screenshot("build/" .. name .. ".png"))
window.finish()
print("PASS uebergabe")
