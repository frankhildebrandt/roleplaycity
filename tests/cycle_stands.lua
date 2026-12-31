if not ... then package.path = "./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local Hoop = require("games.linden.scenery.city.cycle.hoop")
local City = require("games.linden.scenery.city.fixtures")
local Rails = require("games.linden.klint.furniture.rails")
local Mesh = require("tests.cycle_mesh")

-- Record a scene as separate meshes. A hoop closes the mesh of the bicycle before it.
local function record(model, detail, seed, yaw)
    local hoops, bikes, target = {}, {}, nil
    local original = {rack = Hoop.rack, rail = Hoop.rail}
    for name, draw in pairs(original) do
        Hoop[name] = function(k)
            target = {}
            hoops[#hoops+1] = target
            draw(k)
            target = {}
            bikes[#bikes+1] = target
        end
    end
    local g = {triangle = function(_, x,y,z, u,v,w, a,b,c)
        target[#target+1] = Mesh.face({x,y,z},{u,v,w},{a,b,c})
    end}
    local site = {x = 0, y = 0, z = 0, yaw = math.rad(yaw)}
    model.draw(Frame.new(g,site,site,detail), {seed = seed})
    for name, draw in pairs(original) do Hoop[name] = draw end
    return hoops, bikes
end

-- The drawn scene stays inside its unchanged collider.
local function contained(faces, model, yaw)
    local w, d = model[1]/2, model[2]/2
    if yaw%180 == 90 then w, d = d, w end
    for _, face in ipairs(faces) do
        assert(face[4] >= -w and face[7] <= w and face[6] >= -d and face[9] <= d and face[8] <= model[3],
            ("Outside the collider at %.3f %.3f %.3f"):format(unpack(face[1])))
    end
end

assert(City.cycles[1] == 2.42 and City.cycles[2] == 1.8 and City.cycles[3] == 1.11 and City.cycles.brittle == 70)
assert(Rails.locks[1] == 3.91 and Rails.locks[2] == 0.97 and Rails.locks[3] == 1.13 and Rails.locks.brittle == 70)

-- The places use quarter turns only. Three seeds cover every arrangement of the racks.
local count = 0
for name, model in pairs({cycles = City.cycles, locks = Rails.locks}) do
    for detail = 0, 1 do
        for seed = 0, 2 do
            local yaw = 90*(seed+detail)
            local hoops, bikes = record(model, detail, seed, yaw)
            for i, bike in ipairs(bikes) do
                contained(bike, model, yaw)
                contained(hoops[i], model, yaw)
                for _, others in ipairs({hoops, bikes}) do
                    for _, other in ipairs(others) do
                        local at = other ~= bike and Mesh.crossing(bike, other)
                        assert(not at, at and ("%s cross at %.3f %.3f %.3f, level %d, yaw %d"):format(
                            name,at[1],at[2],at[3],detail,yaw))
                    end
                end
                if #bike > 0 then count = count+1 end
            end
        end
    end
end
print(("PASS cycle stands | %d bicycles clear of hoops, locks and neighbours at both levels"):format(count))
