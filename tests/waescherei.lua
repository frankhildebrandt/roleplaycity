local Game = require("games.linden")
local Pace = require("tests.pace")
local target = assert(require("games.linden.island.atlas").targets.waescherei)
local sim = require("engine.simulation").new(Game)
local world, player = sim.world, sim:join(1, "Mira")
local o = target.origin
local ground = world:height(o.x, o.z)
local function point(x, depth, y)
    return {x = o.x-x, z = o.z+depth, y = ground + (y or 1.61)}
end

local function ticks(n, move)
    for _ = 1, n do
        sim:input(player, move)
        sim:step()
    end
end

local function solid(x, depth)
    local p = point(x, depth)
    assert(world:blocked(p.x, p.z, Game.radius), ("Missing wall or fixture at %.2f / %.2f"):format(x, depth))
end

-- Travel on the actual map, then start farther back on the crossing and walk through both leaves.
local function street()
    assert(sim:action(player, "travel:waescherei") and Game.location(world, player) == target.name)
    assert(math.abs(player.x-target.x) < .5 and math.abs(player.z-target.z) < .5 and math.cos(player.yaw) < -.999)
    player.x, player.z = o.x, 12
    for _ = 1, Pace.ticks(0, o.z + 2.35 - player.z) do
        ticks(1, {x = 0, z = 1})
        if player.z > o.z+2.35 then break end
    end
    assert(player.z > o.z+2.35 and math.abs(player.x-o.x) < .001, "Automatic entrance blocked at " .. player.z)
    assert(world:trace(point(0, -1), point(0, 1)) == 1)
    ticks(185)
    for i = -75, 75 do
        solid(i/10, 0)
        solid(i/10, 11.5)
    end
    for i = 0, 115 do
        solid(-7.56, i/10)
        solid(7.56, i/10)
    end
end

-- Low sills keep a visitor on the intended side but leave a genuine sightline at eye height.
local function window(x, d, dx, dd)
    solid(x, d)
    for _, y in ipairs({.47, 1.61, 3.13}) do
        local clear = world:trace(point(x-dx, d-dd, y), point(x+dx, d+dd, y)) == 1
        assert(clear == (y == 1.61), "Invalid shop window or partition")
    end
end

local function use(verb)
    local actual, item = Game.interaction(world, player, sim.players)
    assert(actual == verb and Game.action(world, player, sim.players, "use"), verb)
    return item
end

-- Check the moving leaf, a blocked close, and crossing with the player's full collision radius.
local function cross(front, back)
    assert(world:trace(front, back) < 1)
    player.x, player.z = front.x, front.z
    local door = use("open")
    assert(door.object.shape.id == "waescherei_tuer")
    ticks(9)
    local phase = world.doorState[door.id].phase
    assert(phase > 0 and phase < 1)
    ticks(35)
    assert(world:trace(front, back) == 1)
    local guest = sim:join(2, "Emil")
    guest.x, guest.z = door.x, door.z
    assert(not Game.action(world, player, sim.players, "use"), "Door closed through a player")
    sim:leave(2)
    world:move(player, back.x-front.x, back.z-front.z, Game.radius)
    assert(math.abs(player.x-back.x) + math.abs(player.z-back.z) < .001)
    assert(use("close") == door)
    ticks(42)
    assert(world:trace(front, back) < 1 and not world.open[door.id])
end

-- Visit all five components with the doors shut, checking both thresholds of the connecting door.
local function rooms()
    local stride, cells, seats = 152, {}, {}
    local function cell(x, depth)
        return math.floor(x*10+.5) + stride*math.floor(depth*10+.5)
    end
    for j = 1, 114 do
        for i = -74, 74 do
            local p = point(i/10, j/10)
            if not world:blocked(p.x, p.z, Game.radius) then cells[j*stride+i] = p end
        end
    end
    local function fill(x, d, room)
        local head, queue = 1, {}
        local function visit(index)
            local p = cells[index]
            if type(p) ~= "table" then return end
            queue[#queue+1], cells[index] = index, room
            player.x, player.z = p.x, p.z
            local verb, seat = Game.interaction(world, player, sim.players)
            if verb == "sit" and not seats[seat] then
                seats[seat] = true
                use("sit")
                assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
                local visitor = Game.spawn(2, "Emil")
                visitor.x, visitor.z = p.x, p.z
                assert(select(2, Game.interaction(world, visitor, {player, visitor})) ~= seat)
                use("stand")
                assert(player.x == p.x and player.z == p.z)
            end
        end
        visit(cell(x, d))
        assert(#queue > 0, room .. " is blocked or connected through a wall")
        while head <= #queue do
            local index = queue[head]
            visit(index-1)
            visit(index+1)
            visit(index-stride)
            visit(index+stride)
            head = head+1
        end
    end
    fill(0, 1, "shop")
    fill(-5.2, 7.1, "office")
    fill(-1.9, 7.1, "toilet")
    fill(2.6, 3.8, "wash")
    fill(.8, 7.1, "dry")
    for index, value in pairs(cells) do
        assert(type(value) == "string", "Isolated floor area at cell " .. index)
    end
    local count, toilets = 0, 0
    for seat in pairs(seats) do
        count = count+1
        if seat.object.shape.id == "polizei_wc" then toilets = toilets+1 end
    end
    assert(count == 5 and toilets == 1)
    local function door(a, b, x, d, dx, dd)
        assert(cells[cell(x-dx, d-dd)] == a and cells[cell(x+dx, d+dd)] == b, a .. " to " .. b)
        cross(point(x-dx, d-dd), point(x+dx, d+dd))
    end
    door("shop", "office", -5.2, 6.4, 0, .7)
    door("shop", "toilet", -1.9, 6.4, 0, .7)
    door("shop", "wash", 1.85, 3.82, .7, 0)
    door("shop", "dry", .79, 6.4, 0, .7)
    door("wash", "dry", 2.96, 6.4, 0, .7)
end

-- Open the connecting door, then carry a full trolley from the washroom into the drying room.
local function trolley()
    local threshold = point(2.96, 5.7)
    player.x, player.z = threshold.x, threshold.z
    use("open")
    local start = point(3.43, 2.32)
    player.x, player.z, player.yaw = start.x, start.z, 0
    ticks(60)
    assert(sim:action(player, "take"))
    local body = world.dynamic.list[player.state.carry]
    assert(body.item.shape.id == "waescherei_wagen" and #body.children == 1)
    local load = body.children[1]
    assert(load.shape.id == "waescherei_ladung")
    ticks(100)
    assert(world.dynamic.hidden[body.item] and world.dynamic.hidden[load])
    for _ = 1, Pace.ticks(0, 5.4) do
        local side = player.x < threshold.x-.003 and .25 or 0
        ticks(1, {x = side, z = 1})
        if player.z > o.z+7.65 then break end
    end
    assert(body.held == player.id and body.z > o.z+8, "Trolley stopped at " .. body.z)
    assert(sim:action(player, "take"))
    ticks(240)
    assert(body.asleep and not body.held and not player.state.carry)
    assert(world:blocked(body.x, body.z, Game.radius))
    assert(not world:blocked(body.home.x, body.home.z, Game.radius))
end

require("tests.waescherei_site")(world, target)
street()
window(-3.85, 0, 0, .53)
window(5.82, 0, 0, .53)
window(1.85, 2.39, .53, 0)
for _, p in ipairs({{-3.27, 3.14}, {-5.32, 9.19}, {-2.28, 10.89}, {4.28, 5.69}, {4.82, 4.65},
                    {5.48, 5.69}, {6.68, 5.69}, {1.85, 10.73}, {5.52, 8.4}}) do solid(unpack(p)) end
rooms()
trolley()
print("Wattfein: Osttor crossing, five rooms, five sliding doors, five usable seats and a loaded trolley")
