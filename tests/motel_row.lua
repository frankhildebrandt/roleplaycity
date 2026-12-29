-- The compact, single-storey example still uses the original six-metre modules.
local Game = require("games.linden")

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

return function(world, origin, rooms)
    local player = Game.spawn(1, "Gast")
    local angle = math.rad(origin.yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local function point(x, z, h)
        local wx, wz = origin.x + c*x + s*z, origin.z - s*x + c*z
        return {x = wx, y = world:height(wx, wz) + (h or 1.6), z = wz}
    end
    local function visit(x, z)
        local target = point(x, z)
        world:move(player, target.x - player.x, target.z - player.z, Game.radius)
        assert(close(player.x, target.x) and close(player.z, target.z),
               ("Path blocked at local %.3f, %.3f (yaw %.1f)"):format(x, z, origin.yaw or 0))
    end
    local function solid(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, Game.radius), ("Missing obstacle at %.2f, %.2f"):format(x, z))
    end
    local function entrance(x)
        assert(world:trace(point(x, 1), point(x, -1), 0.19) == 1, "Camera clipped at doorway")
        assert(world:trace(point(x, 1, 2.73), point(x, -1, 2.73)) < 1, "Missing lintel")
    end
    local function approach(x, z)
        visit(x, z)
        assert(Game.interaction(world, player, {player}) == "sit", "No seat reachable from the path")
    end

    local start = point(0, 7.5)
    player.x, player.z = start.x, start.z
    entrance(0)
    visit(0, -3.72)
    solid(0, -4.675)
    visit(2.26, -3.72)
    visit(2.26, -5.89)
    visit(0, -5.89)
    visit(2.26, -5.89)
    visit(2.26, -3.72)
    visit(0, -3.72)
    for _, side in ipairs({-1, 1}) do
        approach(side * 1.28, -2.02)
        visit(0, -2.02)
    end
    visit(0, 1.605)
    visit(-2.7, 1.605)
    visit(6*#rooms + 2.69, 1.605)
    solid(-5.85, 5.85)
    solid(3, 2.197)

    for i, variant in ipairs(rooms) do
        local x = i * 6
        local door = x - 1.53
        entrance(door)
        solid(x + 1.025, 0)
        solid(x - 2.128, -0.68)
        solid(x - 2.465, -2.545)
        solid(x - 0.506, -5.85)
        solid(x - 1.125, -6.595)
        solid(x - 2.513, -5.052)
        solid(x + 2.925, -3.3)
        assert(world:trace(point(x + 1, 1), point(x + 1, -1)) < 1, "Window must block")
        assert(world:trace(point(x, -2.1), point(x, -2.1, 4)) < 1, "Camera through roof")

        approach(x + 1.38, 1.605)
        approach(x + 0.5, 1.605)
        visit(door, 1.605)
        visit(door, -2.32)
        visit(x + 0.08, -2.32)
        approach(x + 1.12, -1.85)
        visit(x + 0.08, -2.32)
        if variant == "duene" then
            visit(x + 1.17, -3.95)
            solid(x + 1.17, -5.82)
        else
            visit(x + 0.08, -4.64)
            visit(x + 1.476, -4.64)
            for _, z in ipairs({-3.38, -5.91}) do solid(x + 1.67, z) end
            visit(x + 0.08, -4.64)
        end
        visit(x + 0.08, -2.32)
        visit(door, -2.32)
        visit(door, -5.73)
        visit(x - 1.96, -5.817)
        visit(x - 2.302, -6.128)
        visit(x - 2.302, -6.448)
        visit(x - 2.302, -6.128)
        visit(x - 1.96, -5.817)
        visit(door, -5.73)
        visit(door, 1.605)
    end
end
