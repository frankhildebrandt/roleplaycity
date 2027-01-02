-- Where somebody gets at the things they keep at home: at any wardrobe and at the kitchen of a flat, which every one of
-- them has. Whoever lost their flat finds the things at the counter of the City Hall. Both ends ask the same question.
local Storeys = require("games.linden.klint.homes.storeys")
local Spot = require("games.linden.tenancy.spot")
local Cupboard = {reach = 1.5, counter = {x = 546, z = 12003.5, reach = 2.4, name = "Klint City Hall"}}

local models = {}
for id in ([[lotsen_schrank eigenheim_schrank eigenheim_ankleide moewenhof_schrank motel_kleiderschrank
    krankenhaus_schrank motel_spuele lotsen_kombuese moewenhof_kueche ganghof_kochzeile eigenheim_wandkueche
    lotsen_einbaukueche]]):gmatch("%S+") do models[id] = true end

-- The middle of the front of every cupboard on a storey, and the direction it faces.
local function fronts(level)
    if level.cupboards then return level.cupboards end
    local list = {}
    for _, item in ipairs(level.items) do
        if item.unit and models[item.shape.id] then
            local bounds = item.shape.bounds
            local u, v = bounds.x, bounds.z + bounds.d / 2
            list[#list + 1] = {unit = item.unit, x = item.x + item.c*u + item.s*v, z = item.z - item.s*u + item.c*v,
                               nx = item.s, nz = item.c}
        end
    end
    level.cupboards = list
    return list
end

local function free(player)
    local s = player.state
    return not (player.flight or s.car or s.climb or s.lift or s.bed or s.ragdoll)
end

-- The flat whose cupboard somebody stands in front of, and how far away it is.
function Cupboard.near(world, player)
    local unit, outdoor = Spot.inside(player)
    if not unit or outdoor or not free(player) then return end
    local nearest
    for _, front in ipairs(fronts(Storeys.get(world.objects, unit.building, player.state.floor or 0))) do
        local dx, dz = player.x - front.x, player.z - front.z
        local distance = math.sqrt(dx*dx + dz*dz)
        if front.unit == unit and distance <= (nearest or Cupboard.reach) and dx*front.nx + dz*front.nz > 0 then
            nearest = distance
        end
    end
    return nearest and unit, nearest
end

-- Whether somebody stands in front of the counter that keeps the things of former tenants.
function Cupboard.collects(player)
    local place = Cupboard.counter
    local dx, dz = player.x - place.x, player.z - place.z
    return (player.state.floor or 0) == 0 and free(player) and dz > 0 and dx*dx + dz*dz <= place.reach^2
end

return Cupboard
