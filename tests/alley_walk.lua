local Alleys = require("games.linden.island.alleys")
local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Terrain = require("games.linden.island.terrain")
local Grade = require("games.linden.klint.breakers.grade")
local Collision = require("engine.world.collision")
local paths = {}
for _,house in ipairs(require("games.linden.klint.oldtown").houses) do
    if house.interior then paths[#paths+1] = house.path end
end
local floor = math.floor

-- Floors already present in the models. Each rectangle stops at the last board or paver.
local decks = {
    {3113,-2122.38,3140,-2119.755}, -- Motel reception and the north gallery
    {3113,-2119.755,3115.625,-2106.63}, {3137.375,-2119.755,3140,-2106.63},
    {217.68,-167.74,258.79,-122.26}, {349,3383.29,350.53,3386.71},
    {334.04,3379.16,338.6,3388.66}, {335.64,3377.93,337.17,3379.16},
    {335.64,3376.4,350.62,3377.93}, {-972,-6565.81,-970.3,-6562.19},
    {-990.8,-6575.36,-983.8,-6563}, {-991.95,-6576.95,-970.3,-6575.47},
    {377.4,3444.39,383.8,3448.4}, {385.8,3443.39,392.2,3447.4}, {395,3441.79,401.4,3445.8},
    {233.6,146.1,237.61,158.9}, {234.6,159.9,238.61,172.7},
}
for _, x in ipairs({382.72, 389, 395.75}) do
    decks[#decks+1] = {x-0.92,3459,x+0.92,3460.77}
end
for _, z in ipairs({157,161.8}) do decks[#decks+1] = {217.23,z-0.92,219,z+0.92} end

local function paved(x, z, model)
    if Alleys.near(x, z) then return true end
    if model then
        if z>10000 then
            for _,p in ipairs(paths) do
                if Collision.overlaps(p,x,z,0.001) then return true end
            end
        end
        for _, p in ipairs(decks) do
            if x >= p[1] and x <= p[3] and z >= p[2] and z <= p[4] then return true end
        end
    end
    -- The market, canal promenade and ferry square predate the narrow paths.
    if model or x >= -46 and x <= 25 and z >= -100 and z <= -46
        or x >= -74 and x <= 74 and z >= -25 and z <= 26
        or x >= 424 and x <= 481 and z >= 3558 and z <= 3583 then
        return select(2, Terrain.sample(x,z)) == "town"
    end
    return false
end

local stride = 65536
local function coords(key)
    local j = floor((key+stride/2)/stride)
    return (key - j*stride)/4, j/4
end

-- Find a continuous paved walk in the streamed world, with the parked fleet in place.
-- Keep successful paths between visits, separately for scenery and for modelled floors.
return function(world, radius, model)
    local cache, path = {}, {}
    local function open(key)
        local found = cache[key]
        if found ~= nil then return found end
        local x, z = coords(key)
        -- The landscape shader starts the gravel shoulder 35 cm outside the asphalt.
        local street = Surface.lift(x,z) > 0 or Lanes.nearest(x,z) <= 0.35
        if z > 10000 then
            local cell = world.grid:at(x,z)
            street = Grade.onWalk(x,z) or cell.eastWest and math.abs(z-cell.z-cell.sz*24) <= 6
                or cell.northSouth and math.abs(x-cell.x-cell.sx*24) <= 6
        end
        local pass = (street or paved(x,z,model)) and not world:blocked(x,z,radius)
            and not world.vehicles:blocked(x,z,radius)
        if pass and street then path[key] = true end
        cache[key] = pass
        return pass
    end

    return function(x, z)
        local first = floor(x*4+0.5) + floor(z*4+0.5)*stride
        if not open(first) then return false, "threshold" end
        local queue, previous, i = {first}, {[first] = true}, 1
        local function visit(key, parent)
            if not previous[key] and open(key) then
                previous[key] = parent
                queue[#queue+1] = key
            end
        end
        while i <= #queue do
            local k = queue[i]
            if path[k] then
                while k ~= first do
                    path[previous[k]] = k
                    k = previous[k]
                end
                local player = {x = x, z = z, state = {floor = 0}}
                while k ~= true do
                    local a,b = coords(k)
                    world:move(player, a-player.x, b-player.z, radius)
                    if math.abs(player.x-a) + math.abs(player.z-b) > 0.001 then
                        return false, ("obstacle %.2f %.2f"):format(a,b)
                    end
                    k = path[k]
                end
                return true
            end
            visit(k+1,k)
            visit(k-1,k)
            visit(k+stride,k)
            visit(k-stride,k)
            i = i+1
        end
        return false, "disconnected " .. #queue
    end
end
