local Collision = require("engine.world.collision")
local buildings = require("games.linden.island.buildings")
local Registration = require("games.linden.vehicles.registration")
local range = 96
local names = {
    clock = "Uhrturm", lighthouse = "Leuchtturm", mill = "Mühle", barn = "Scheune",
    chalet = "Berghaus", house = "Wohnhaus", block = "Wohnblock", hall = "Halle",
    depot = "Lagerhalle", crane = "Kran", terminal = "Terminal", terrace = "Reihenhaus",
    captain = "Kapitänshaus", frontage = "Geschäft", lookout = "Aussichtsturm",
}

local function reference(list, item)
    for i, candidate in ipairs(list) do
        if candidate == item then return i end
    end
end

local function describe(world, hit)
    if hit.car then return Registration.of(hit.car.id) .. " · " .. hit.car.spec.name end
    if hit.id then return "Tür #" .. hit.id end
    if hit.object and hit.object.shape then
        local item = hit.object
        local id = world.dynamic and world.dynamic.ids[item]
        local ref = id and "Mobil #" .. id or item.index and "Plan #" .. item.index
        if not ref then
            local index = reference(world.objects.all, item)
            if index then ref = "Objekt #" .. index end
        end
        return item.shape.id .. (ref and " · " .. ref or "")
    end
    if hit.kind then
        local number = reference(buildings, hit)
        local title = hit.name or hit.street or names[hit.kind] or hit.kind
        if number then return "Haus #" .. number .. " · " .. title end
        return title
    end
    return ("Hindernis bei %.1f / %.1f"):format(hit.x, hit.z)
end

-- Stop at the first ground crossing. Refine the last metre so the distance stays legible at shallow angles.
local function ground(world, eye, dx, dy, dz, limit)
    local function below(d)
        return eye.y + dy*d <= world:height(eye.x + dx*d, eye.z + dz*d)
    end
    for i = 1, math.ceil(limit) do
        local far = math.min(i, limit)
        if below(far) then
            local near = i - 1
            for _ = 1, 7 do
                local mid = (near + far) / 2
                if below(mid) then far = mid else near = mid end
            end
            return far
        end
    end
end

-- Follow the rendered centre line through the live door leaves, movable props and vehicle hulls.
return function(world, camera, ownCar)
    local eye, at = camera.eye, camera.target
    local x, y, z = at.x-eye.x, at.y-eye.y, at.z-eye.z
    local length = math.sqrt(x*x+y*y+z*z)
    local dx, dy, dz = x/length, y/length, z/length
    local finish = {x = eye.x + dx*range, y = eye.y + dy*range, z = eye.z + dz*range}
    local hit, best = nil, 1
    local function test(box)
        local t = Collision.trace(box, eye, finish, 0)
        if t < best then hit, best = box, t end
    end
    world:solids(math.min(eye.x, finish.x), math.min(eye.z, finish.z),
        math.max(eye.x, finish.x), math.max(eye.z, finish.z), test)
    for _, car in pairs(world.vehicles and world.vehicles.list or {}) do
        if car.id ~= ownCar then
            test({x=car.x, y=car.y, z=car.z, w=2*car.spec.halfWidth, d=2*car.spec.halfLength,
                h=car.spec.height, cos=math.cos(car.yaw), sin=math.sin(car.yaw), car=car})
        end
    end
    local distance = ground(world, eye, dx, dy, dz, best*range)
    if distance then return "Boden", distance end
    if hit then return describe(world, hit), best*range end
    return "Freie Sicht über " .. range .. " m"
end
