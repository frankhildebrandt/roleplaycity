local Game = require("games.linden")
local World = require("engine.world")
local Levels = require("games.linden.levels")
local Access = require("games.linden.klint.homes.access")
local Camera = require("engine.client.camera")
local Pace = require("tests.pace")

-- Repeatable walks through the furnished flat in The Breakers where players reported a jumping camera.
-- Points are metres from the reported place, "look" is the heading of the view in degrees.
local Walk = {origin = {x = 1148.62, z = 12795.89}, doors = {21370003, 21370004, 21370005, 21370006, 21370007}}
local through = {{0, 0}, {-3.35, 0}, {-3.35, 2.65}, {-2.75, 3}, {-2.75, 4.35}, {0, 4.35}, {0, 7}, {2.2, 7.2}}

Walk.routes = {
    {name = "turn", at = {0, 0}, spin = 2.1, seconds = 6},
    {name = "turn_back", at = {0, 0}, spin = -2.1, seconds = 6},
    {name = "turn_low", at = {0, 0}, spin = 2.1, seconds = 6, pitch = -0.25},
    {name = "turn_high", at = {0, 0}, spin = 2.1, seconds = 6, pitch = 0.342},
    {name = "flick", at = {-1.5, 0}, spin = 9, seconds = 2},
    {name = "door", path = through},
    {name = "door_high", path = through, pitch = 0.342},
    {name = "door_run", path = through, pace = Pace.run},
    {name = "wall", path = {{0.4, -0.94}, {-3.5, -0.94}, {0.4, -0.94}}},
    {name = "wall_back", path = {{0.4, -0.94}, {-3.5, -0.94}}, look = 180},
    {name = "wall_side", path = {{0.4, -0.5}, {-3.5, -0.5}}, look = 200, sway = 0.9},
    {name = "furniture", path = {{-3, 7}, {2.2, 7}, {1.8, 11.6}, {-3, 11.3}, {-3, 7}}},
    {name = "furniture_low", path = {{-3, 7}, {2.2, 7}, {1.8, 11.6}, {-3, 11.3}, {-3, 7}}, pitch = -0.25},
    {name = "furniture_look", path = {{-3, 7}, {2.2, 7}, {1.8, 11.6}, {-3, 11.3}, {-3, 7}}, spin = 1.5, pitch = -0.1},
    {name = "aim", path = {{0.4, -0.6}, {-3.35, -0.6}, {-3.35, 2.65}}, side = 0.42},
    {name = "aim_turn", at = {0, 0}, spin = 2.1, seconds = 6, side = 0.42},
}

local function turned(from, to, limit)
    local turn = (to - from + math.pi) % (2 * math.pi) - math.pi
    return from + math.max(-limit, math.min(limit, turn))
end

-- Lead a person along the corner points. The view turns after the way like with a steady mouse.
local function follow(route, camera, person, dt)
    local index, left = 2, route.pace or Pace.walk
    return function()
        local goal = route.path[index]
        if not goal then return false end
        local x, z = Walk.origin.x + goal[1], Walk.origin.z + goal[2]
        local dx, dz = x - person.x, z - person.z
        local distance = math.sqrt(dx * dx + dz * dz)
        local stride = math.min(1, left * dt / math.max(distance, 1e-9))
        person.x, person.z = person.x + dx * stride, person.z + dz * stride
        if stride == 1 then index = index + 1 end
        if not route.look and not route.spin then
            camera.yaw = turned(camera.yaw, math.atan2(dx, -dz), 3 * dt)
        end
        return true
    end
end

-- Return how far the picture reaches into something solid, or nothing if the lens and its corners are free.
function Walk.obstructed(world, camera, person, fov)
    local span = 0.12 * math.tan(math.rad(fov or 58) / 2)
    local eye, at = camera.eye, camera.target
    local head = {x = person.x, y = camera.glide.height + 1.42, z = person.z}
    local above = {x = person.x, y = eye.y, z = person.z}
    if world:trace(head, above) < 1 or world:trace(above, eye) < 1 then
        if world:trace(head, eye) < 1 then return "behind a wall" end
    end
    local x, y, z = at.x - eye.x, at.y - eye.y, at.z - eye.z
    local flat, length = math.sqrt(x * x + z * z), math.sqrt(x * x + y * y + z * z)
    for i = -1, 1, 2 do
        for j = -1, 1, 2 do
            local u, v = i * span * 16 / 9, j * span
            local point = {
                x = eye.x + 0.12 * x / length - z / flat * u - x * y / flat / length * v,
                y = eye.y + 0.12 * y / length + flat / length * v,
                z = eye.z + 0.12 * z / length + x / flat * u - z * y / flat / length * v,
            }
            if world:trace(eye, point) < 1 then return "cut by the near plane" end
        end
    end
end

-- Open every door of the flat and let the leaves come to rest.
function Walk.world()
    local world = World.new(Game.layout)
    world:solids(Walk.origin.x - 9, Walk.origin.z - 3, Walk.origin.x + 9, Walk.origin.z + 14, function() end)
    Access.display(world, 1)
    for _, id in ipairs(Walk.doors) do world.open[id] = true end
    Access.display(world, 1.1)
    Access.display(world, 5)
    return world, Levels.view(world, 0)
end

-- Play one route at a fixed frame rate and hand every frame to the visitor.
function Walk.play(view, route, rate, visit, fov)
    local clockwork, now, dt = clock.now, 0, 1 / rate
    local camera = Camera.new()
    if fov then camera:fit(fov, 16 / 9) end
    local start = route.at or route.path[1]
    local person = {x = Walk.origin.x + start[1], z = Walk.origin.z + start[2]}
    camera.pitch, camera.side = route.pitch or camera.pitch, route.side
    if route.look then camera.yaw = math.rad(route.look)
    elseif route.path then
        local goal = route.path[2]
        camera.yaw = math.atan2(goal[1] - start[1], start[2] - goal[2])
    end
    clock.now = function() return now end
    local base, step = camera.yaw, route.path and follow(route, camera, person, dt)
    camera:place(view, person)
    for frame = 1, math.huge do
        now = frame * dt
        if step and not step() or not step and now > route.seconds then break end
        if route.spin then camera.yaw = base + route.spin * now end
        if route.sway then camera.yaw = base + route.sway * math.sin(now * 3) end
        camera:place(view, person)
        visit(camera, person, now)
    end
    clock.now = clockwork
end

-- Sum up a walk: the largest move of the eye in one frame as seen by the turning figure, the number of moves above
-- ten centimetres, the changes into the head and out of it, and the frames with an obstructed picture.
function Walk.measure(view, route, rate, trail, fov)
    local result = {largest = 0, jumps = 0, heads = 0, obstructed = 0, frames = 0, distance = 0}
    local u, v, y, inside
    Walk.play(view, route, rate, function(camera, person, now)
        local eye, c, s = camera.eye, math.cos(camera.yaw), math.sin(camera.yaw)
        local dx, dz = eye.x - person.x, eye.z - person.z
        local a, b, h = c * dx + s * dz, c * dz - s * dx, eye.y - camera.glide.height
        local move = u and math.sqrt((a - u)^2 + (b - v)^2 + (h - y)^2) or 0
        if move > result.largest then result.largest, result.at = move, now end
        if move > 0.1 then result.jumps = result.jumps + 1 end
        if inside ~= nil and inside ~= camera.inside then result.heads = result.heads + 1 end
        local reason = Walk.obstructed(view, camera, person, fov)
        if reason then result.obstructed, result.reason = result.obstructed + 1, reason end
        u, v, y, inside = a, b, h, camera.inside
        result.frames, result.distance = result.frames + 1, result.distance + b
        if trail then trail(now, a, b, h, camera.inside, move) end
    end, fov)
    result.distance = result.distance / result.frames
    return result
end

return Walk
