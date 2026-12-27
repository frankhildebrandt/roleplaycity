-- Walk through each doorway twice, operating it from both sides with the normal use action.
local Game = require("games.linden")
local Scenery = require("games.linden.scenery")
local Rain = require("games.linden.scenery.rain")
local radius = Game.radius

local function visit(world, point, side, id)
    local player = Game.spawn(1, "Nora")
    local players = {player}
    player.x, player.z = point(0, -11.96)
    assert(not Game.interaction(world, player, players), "The hallway must not select a door")

    local function walk(x, z)
        local tx, tz = point(side * x, z or -11.96)
        world:move(player, tx - player.x, tz - player.z, radius)
        assert(math.abs(player.x - tx) + math.abs(player.z - tz) < .001, "Obstruction near " .. id)
    end

    walk(.67)
    local verb, box = Game.interaction(world, player, players)
    assert(verb == "open" and box.object.shape.id == id)
    local function threshold(open)
        Scenery.update(world)
        local x, z = point(side * 1.275, open and -13.37 or -11.96)
        assert(math.abs(box.object.x - x) + math.abs(box.object.z - z) < .001, "Leaf off its track")
        assert((not world:blocked(box.x, box.z, radius)) == open)
        local y = world:height(box.x, box.z) + 1.6
        local tx, tz = point(side * 2.22, -11.96)
        local trace = world:trace({x = box.x + box.sin * .7, y = y, z = box.z + box.cos * .7},
                                  {x = tx, y = y, z = tz})
        assert((trace == 1) == open, "Wrong sight line through " .. id)
    end

    local function toggle(open)
        assert(Game.action(world, player, players, "use"))
        threshold(open)
    end

    threshold(false)
    toggle(true)
    for _, other in ipairs(world.objects.slidingDoors) do
        if other ~= box then assert(world:blocked(other.x, other.z, radius)) end
    end
    for _, other in ipairs(world.objects.polizeiDoors or {}) do assert(other.id ~= box.id) end
    walk(1.275)
    assert(not Game.action(world, player, players, "use"), "Door closed on a player")
    walk(2.11)
    toggle(false)
    if side < 0 then
        walk(3.55)
    else
        walk(3.58)
        walk(3.58, -12.87)
        walk(4.16, -12.87)
        walk(2.72, -13.26)
        walk(2.72)
    end
    walk(2.11)
    toggle(true)
    walk(.67)
    toggle(false)
    walk(0)
end

return function(world, point, seat, yaw)
    for _, offset in ipairs({-3.55, 0, 2.72}) do
        local x, z = point(offset, -12.8)
        assert(Rain.surface(world, x, z) > world:height(x, z) + 3, "Missing roof over the annex")
    end
    visit(world, point, -1, "shop_buerotuer")
    visit(world, point, 1, "shop_wctuer")
    seat(world, point, -3.55, -11.96, -3.55, -12.8525, yaw)
    seat(world, point, 2.72, -13.26, 2.37, -14.082, yaw + 180)
end
