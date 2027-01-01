local Avatar = require("games.linden.avatar")
local Figure = require("games.linden.character.figure")
local Look = require("games.linden.character.look")
local Beds = require("games.linden.rest.beds")
local Levels = require("games.linden.levels")
local Postures = require("games.linden.postures")
local Picture = require("tests.picture")
local world = require("engine.world").new(require("games.linden").layout)

-- Photograph people in their poses on the furniture of the island, seen from the front, the side and above.
--   roleplaycity check3d postures <model> <poses> [frames] [key=value ...]
-- Poses are numbers joined by commas and change on the same figure from left to right. With frames every row shows
-- that many moments of the change instead of the finished pose. The keys set the look, such as body=2 or shoes=46, and
-- what the person wears and holds, such as back=pack left=suitcase right=coffee or cuffs=2.
local model, poses, frames = arg[3], arg[4], tonumber(arg[5]) or 0
local options = {}
for i = 5, #arg do
    local name, value = arg[i]:match("^(%w+)=(.+)$")
    if name then options[name] = tonumber(value) or value end
end
local size, output = options.size or 300, options.output or "build/postures"
window.open(size, size, "Haltungen", true)
window.limit(0)
assert(os.ensureDirectory(output))
local renderer = Renderer.new(1024, require("engine.client.shader"))
renderer:atmosphere(.45, .76, .45, 0, 0, 0, 0, 0)

local function dressed()
    local look = Look.neutral()
    look.body, look.trousers, look.top = options.body or 1, options.body == 2 and 5 or 1, look.top
    for name, value in pairs(options) do
        if look[name] then look[name] = value end
    end
    if options.figure then
        for _, field in ipairs(Figure.fields) do look[field] = options.figure end
    end
    return Look.encode(look)
end

-- Take the piece with the most room in front, on whatever storey it stands.
local function place()
    local player, item, best = {id = 1, yaw = 0, speed = 0, state = {look = dressed(), walk = 1, wave = 0, floor = 0}}, nil, -1
    player.state.gear = {back = options.back, hip = options.hip, left = options.left, right = options.right}
    for _, bed in ipairs(Beds.list(world)) do
        if bed.item.shape.id == model then
            player.state.bed, player.x, player.z, player.yaw = bed.id, bed:point(-bed.pillow, 0)
            player.yaw = bed.yaw
            return player, bed.item
        end
    end
    player.state.sitting = true
    for _, one in ipairs(world.objects.all) do
        if one.shape.id == model and math.abs(world:height(one.x, one.z) - one.y) < 0.2 then
            for index, seat in ipairs(world.grid:at(one.x, one.z).seats) do
                if seat.object == one and (not options.seat or index == options.seat) then
                    player.x, player.z, player.yaw = seat.x, seat.z, seat.yaw
                    local has = Postures.support(world, player).has
                    local score = (has.front and 1 or 0) + (has.far and 1 or 0)
                    if score > best then best, item = score, one; player.best = {seat.x, seat.z, seat.yaw} end
                end
            end
        end
    end
    assert(item, "No such furniture " .. model)
    player.x, player.z, player.yaw = unpack(player.best)
    return player, item
end

-- The piece itself and whatever lies on it, such as the pillows of a bed.
local function arrangement(item, bed)
    local list = {item}
    for _, other in ipairs(bed and world.objects.all or {}) do
        local u, v = bed:localPoint(other)
        if other ~= item and math.abs(u) < bed.halfWidth and math.abs(v) < bed.halfLength
            and other.y > item.y + 0.3 and other.y < bed.y + 0.3 then list[#list + 1] = other end
    end
    for i, one in ipairs(list) do
        list[i] = {model = StaticModel.new(one.shape.file, one.shape.cloth), place = {one.x, one.y, one.z, one.yaw, one.scale}}
    end
    return list
end

local player, item = place()
local furniture = arrangement(item, player.state.bed and Beds.list(world)[player.state.bed])
local floor = Geometry.new()
floor:box(0, -0.01, 0, 6, 0.02, 6, 0x8d8a80)
floor:upload()
local views = {{0, 0.16, 3.6}, {(options.side or 1) * math.pi / 2, 0.10, 3.6}, {-0.75, 0.62, 3.8}}
if player.state.bed then views = {{math.pi / 2, 0.22, 3.9}, {0.5, 0.75, 4.0}, {-math.pi / 2, 0.45, 3.9}} end
if options.near then for _, view in ipairs(views) do view[3] = view[3] * options.near end end

local function show(avatar, time, view, name)
    local m, y = avatar.motion, item.y
    local turn, tilt, distance = view[1] + (options.turn or 0), view[2], view[3]
    local yaw = player.yaw + turn
    local ahead = options.ahead or 0.18
    local tx, ty, tz = player.x - ahead * math.sin(player.yaw), y + (options.up or player.state.bed and 0.75 or 0.62),
                       player.z - ahead * math.cos(player.yaw)
    local function draw()
        for _, one in ipairs(furniture) do renderer:objects(one.model, 0, one.place) end
        renderer:submit()
        avatar:draw(renderer, player, time)
    end
    window.begin()
    renderer:beginShadow(tx, tz, 0.55, 0.75, 0.35, 2.6, ty, 2)
    draw()
    renderer:endShadow()
    renderer:begin(tx - distance * math.sin(yaw) * math.cos(tilt), ty + distance * math.sin(tilt),
                   tz - distance * math.cos(yaw) * math.cos(tilt), tx, ty, tz, options.fov or 26, 0xb9c9cf, 0xb9c9cf, 0, 7000)
    renderer:draw(floor, tx, y, tz, 0, 0, 0)
    draw()
    renderer:finish()
    assert(window.screenshot(("%s/%s.png"):format(output, name)))
    window.finish()
end

local avatar, time, row = Avatar.new(), 10, 0
local layer = Levels.view(world, player.state.floor)
player.state.device, player.state.cuffs = options.device, options.cuffs
avatar:animate(player, time, nil, layer)
for id in poses:gmatch("%d+") do
    id, row = tonumber(id), row + 1
    player.state.pose = id > 0 and id or nil
    if options.covered then avatar.motion.covered, avatar.motion.skirt = true, "skirt" end
    if frames == 0 then
        for _ = 1, 150 do
            time = time + 1 / 60
            avatar:animate(player, time, nil, layer)
        end
        for column, view in ipairs(views) do show(avatar, time, view, ("t%02d_%02d"):format(row, column)) end
    else
        for column = 1, frames do
            for _ = 1, math.floor((options.span or 90) / frames) do
                time = time + 1 / 60
                avatar:animate(player, time, nil, layer)
            end
            show(avatar, time, views[options.view or 3], ("t%02d_%02d"):format(row, column))
        end
    end
end
print("PASS postures " .. model)
