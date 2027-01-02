-- Where somebody gets at the things they store: at each wardrobe and the kitchen of a flat, which every one of them has,
-- at the shelves of a garage and at the door of a container. Every such place holds its own things. Whatever belongs to
-- no running contract any more waits at the counter of the City Hall. Both ends ask the same question.
local Boxes = require("games.linden.tenancy.boxes")
local Containers = require("games.linden.tenancy.containers")
local Plan = require("games.linden.klint.homes.plan")
local Spot = require("games.linden.tenancy.spot")
local Storeys = require("games.linden.klint.homes.storeys")
local Cupboard = {reach = 1.5, counter = {x = 546, z = 12003.5, reach = 2.4, name = "Klint City Hall"}}
local names = {bed = "Kleiderschrank", kitchen = "Küchenschrank", garage = "Regal", container = "Regal"}

local models = {}
for id in ([[lotsen_schrank eigenheim_schrank eigenheim_ankleide moewenhof_schrank motel_kleiderschrank
    krankenhaus_schrank motel_spuele lotsen_kombuese moewenhof_kueche ganghof_kochzeile eigenheim_wandkueche
    lotsen_einbaukueche]]):gmatch("%S+") do models[id] = true end

-- The name of a room within its flat: the kind and a running number. It follows the floor plan, so new furniture and
-- other pictures never change it.
local function room(unit, space)
    local count = 0
    for _, other in ipairs(unit.spaces) do
        if other.kind == space.kind then count = count + 1 end
        if other == space then return space.kind .. count end
    end
end

-- The middle of the front of every cupboard on a storey, the direction it faces and the room before it, which names it.
function Cupboard.fronts(level)
    if level.cupboards then return level.cupboards end
    local list = {}
    for _, item in ipairs(level.items) do
        if item.unit and models[item.shape.id] then
            local bounds = item.shape.bounds
            local u, v = bounds.x, bounds.z + bounds.d / 2
            local front = {unit = item.unit, x = item.x + item.c*u + item.s*v, z = item.z - item.s*u + item.c*v,
                           nx = item.s, nz = item.c}
            front.space = Plan.at(level.plan, item.unit.building:locate(front.x + .45*front.nx, front.z + .45*front.nz))
            front.place = front.space and room(item.unit, front.space) or "flat"
            list[#list + 1] = front
        end
    end
    level.cupboards = list
    return list
end

local function free(player)
    local s = player.state
    return not (player.flight or s.car or s.climb or s.lift or s.bed or s.ragdoll)
end

-- Nobody reaches through a wall into the wardrobe of the next room. A kitchen may open into the living room.
local function within(world, player, unit)
    local space = Spot.space(player.x, player.z, player.state.floor or 0)
    local nearest, place = Cupboard.reach, nil
    for _, front in ipairs(Cupboard.fronts(Storeys.get(world.objects, unit.building, player.state.floor or 0))) do
        local dx, dz = player.x - front.x, player.z - front.z
        local distance = math.sqrt(dx*dx + dz*dz)
        if front.unit == unit and distance <= nearest and dx*front.nx + dz*front.nz > 0
            and (front.space == space or front.place:find("^kitchen")) then
            nearest, place = distance, front.place
        end
    end
    return place, nearest
end

-- What somebody stands in front of: the flat, garage or container, the place in it and how far away that is.
function Cupboard.near(world, player)
    if not free(player) then return end
    local box, _, deep = Boxes.near(player)
    if box then
        if deep then return box, "garage", 0 end
        return
    end
    local container, far = Containers.near(player)
    if container then return container, "container", far end
    local unit, outdoor = Spot.inside(player)
    if not unit or outdoor then return end
    local place, distance = within(world, player, unit)
    if place then return unit, place, distance end
end

-- The places of a garage or a container are its shelves. Everywhere else a place is a single cupboard.
function Cupboard.parts(unit, place)
    if not unit.shelves then return {place} end
    local list = {}
    for i = 1, unit.shelves do list[i] = place .. i end
    return list
end

local function furnished(level, unit, place)
    for _, front in ipairs(Cupboard.fronts(level)) do
        if front.unit == unit and front.place == place then return true end
    end
    return false
end

-- Whether a flat, garage or container still has this place. An update may have changed the rooms or their furniture. Nobody
-- furnishes a whole storey only to answer this, so until somebody has been there the floor plan counts.
function Cupboard.has(objects, unit, place)
    if unit.shelves then
        local kind, number = place:match("^(%l+)(%d)$")
        return kind == unit.category and tonumber(number) >= 1 and tonumber(number) <= unit.shelves
    end
    for _, space in ipairs(unit.spaces) do
        if room(unit, space) == place then
            local level = Storeys.loaded(objects, unit.building, space.level or unit.level)
            return not level or furnished(level, unit, place)
        end
    end
    return false
end

-- How the list of containers calls a place. A number only tells several of the same kind apart.
function Cupboard.title(place)
    local kind, number = place:match("^(%l+)(%d*)$")
    if kind == "garage" or kind == "container" then return names[kind] .. " " .. number end
    return names[kind] or "Schrank"
end

-- Whether somebody stands in front of the counter that keeps the things of former tenants.
function Cupboard.collects(player)
    local place = Cupboard.counter
    local dx, dz = player.x - place.x, player.z - place.z
    return (player.state.floor or 0) == 0 and free(player) and dz > 0 and dx*dx + dz*dz <= place.reach^2
end

return Cupboard
