if not ... then package.path = "./?/init.lua;" .. package.path end

local Frame = require("games.linden.scenery.city.frame")
local Cycles = require("games.linden.scenery.city.cycles")
local Wheel = require("games.linden.scenery.city.cycle.wheel")
local Probe = require("tests.cycles_probe")
local Mesh = require("tests.cycle_mesh")
local Terrain = require("games.linden.island.terrain")
local fixtures = require("games.linden.scenery.city.fixtures")
local vehicle = require("games.linden.vehicles.cycles").bike
local origin = {x = 0, y = 0, z = 0, yaw = 0}
local w, d, h = unpack(fixtures.bike)
assert(w == 1.78 and d == 0.56 and h == 1.11 and fixtures.bike.brittle == 18)

local function build(kind, seed, detail)
    return Probe.build(function(g) Cycles[kind](Frame.new(g,origin,origin,detail),{seed=seed}) end)
end

-- Every color variant fills the unchanged collider and stands on the ground at both distances.
for seed = -1, 14 do
    for detail = 0, 1 do
        local g = build("single", seed, detail)
        assert(g.width <= w/2 and g.width > w/2-0.03, "Length")
        assert(g.front >= -d/2 and g.rear <= d/2 and g.rear-g.front > d-0.06, "Width")
        assert(g.high <= h and g.high > h-0.05 and g.low > -0.012 and g.low < 0.001, "Height")
    end
end

-- The former model cost 636/188 triangles alone and 1312/452 at the rack. Afar the new one must not cost more.
local limits = {single = {[0] = 5650, 188}, rack = {[0] = 10800, 452}}
local cost = {}
for kind, limit in pairs(limits) do
    cost[kind] = {}
    for detail = 0, 1 do
        for seed = 0, 2 do
            local faces = build(kind, seed, detail).faces
            assert(faces <= limit[detail], kind .. " exceeds its triangle budget at level " .. detail)
            cost[kind][detail+1] = math.max(cost[kind][detail+1] or 0, faces)
        end
    end
    local empty = {}
    Cycles[kind](Frame.new(empty,origin,origin,2),{seed=1})
end

-- The bars drawn afar meet in the mesh itself. Overlapping bounds alone would hide a gap at the stem.
do
    local paint, bar = {}, {}
    local g = {triangle = function(_, x,y,z, u,v,t, a,b,c, color)
        local list = color == 0x263336 and math.min(y,v,b) > 1 and bar or color >= 0x01000000 and paint
        if list then list[#list+1] = Mesh.face({x,y,z},{u,v,t},{a,b,c}) end
    end}
    Cycles.single(Frame.new(g,origin,origin,1),{seed=1})
    assert(#bar > 0 and #paint > 0 and Mesh.crossing(bar,paint), "The distant handlebar floats beside its stem")
end

-- Return the lowest point of the stand's foot above the real ground and the number of corners that touch it.
local function footing(item)
    local cell, low, sole = {x = item.x, z = item.z}, math.huge, 0
    local c, s = math.cos(item.yaw), math.sin(item.yaw)
    -- Nothing but the foot reaches this far out near the ground.
    local function corner(x, y, z)
        if y-item.y > 0.05 or x*s+z*c > -0.12 then return end
        local gap = y - Terrain.height(item.x+x,item.z+z)
        low = math.min(low, gap)
        if gap < 0 then sole = sole+1 end
    end
    local g = {triangle = function(_, x,y,z, u,v,t, a,b,d)
        corner(x,y,z)
        corner(u,v,t)
        corner(a,b,d)
    end}
    Cycles.single(Frame.new(g,cell,item,0), item)
    return low, sole
end

-- Check every bicycle standing free on Klint, in Lindenholm and at both harbours, including 27 East Cut Avenue.
local standing, sloping, east = 0, 0, false
do
    local world = require("engine.world").new(require("games.linden").layout)
    local seen = {}
    local function check(item)
        if item.kind ~= "bike" or seen[item] then return end
        seen[item], standing = true, standing+1
        local low, sole = footing(item)
        assert(low < 0 and low > -0.0021 and sole >= 8,
            ("The stand misses the ground by %.1f mm at %.2f / %.2f"):format(low*1000,item.x,item.z))
        local c, s = math.cos(item.yaw), math.sin(item.yaw)
        if math.abs(Terrain.height(item.x-0.18*s,item.z-0.18*c)-item.y) > 0.01 then sloping = sloping+1 end
        east = east or math.abs(item.x-229.58) < 0.01 and math.abs(item.z-11869.37) < 0.01
    end
    for _, area in ipairs({{-336,11640,1056,13100}, {-300,-300,300,300},
                           {-3700,-900,-3300,-500}, {200,3200,700,3700}}) do
        world.grid:visit(area[1],area[2],area[3],area[4], function(cell)
            for _, item in ipairs(cell.furniture or {}) do check(item) end
            for _, item in ipairs(cell.city or {}) do check(item) end
        end)
    end
end
assert(standing > 100 and sloping > 50 and east)

local function capture(draw)
    local faces, k = {}, {}
    function k:tri(x,y,z, u,v,t, a,b,c) faces[#faces+1] = {{x,y,z},{u,v,t},{a,b,c}} end
    draw(k)
    return faces
end

-- Measure how far the straight tyre edges fall short of a true circle and which way the closed skin faces.
do
    local look = setmetatable({}, {__index = function() return 0 end})
    local angles, count, volume = {}, 0, 0
    for _, face in ipairs(capture(function(k) Wheel.draw(k,0,look) end)) do
        local a, b, c = unpack(face)
        volume = volume + (a[1]*(b[2]*c[3]-b[3]*c[2]) + a[2]*(b[3]*c[1]-b[1]*c[3]) + a[3]*(b[1]*c[2]-b[2]*c[1]))/6
        for _, p in ipairs(face) do
            local x, y = p[1], p[2]-0.349
            if math.sqrt(x*x+y*y) > 0.3485 then
                local key = math.floor(math.deg(math.atan2(y,x))*10+0.5)%3600
                if not angles[key] then angles[key], count = true, count+1 end
            end
        end
    end
    assert(0.349*(1-math.cos(math.pi/count)) < 0.0015, "The tyre has visible corners")
    assert(volume > 0, "The wheel is inside out")
end

-- Shared corners form one piece. Its bounds must reach another piece until the whole bicycle hangs together.
local function pieces(faces)
    local parent = {}
    local function root(i) while parent[i] ~= i do i = parent[i] end return i end
    local corners, boxes = {}, {}
    for i, face in ipairs(faces) do
        parent[i] = i
        for _, p in ipairs(face) do
            local key = ("%.5f %.5f %.5f"):format(p[1],p[2],p[3])
            if corners[key] then parent[root(i)] = root(corners[key]) else corners[key] = i end
        end
    end
    for i, face in ipairs(faces) do
        local box = boxes[root(i)] or {low = {9,9,9}, high = {-9,-9,-9}}
        boxes[root(i)] = box
        for _, p in ipairs(face) do
            for axis = 1, 3 do
                box.low[axis], box.high[axis] = math.min(box.low[axis],p[axis]), math.max(box.high[axis],p[axis])
            end
        end
    end
    local list = {}
    for _, box in pairs(boxes) do list[#list+1] = box end
    return list
end

local function touching(a, b)
    for axis = 1, 3 do
        if a.low[axis] > b.high[axis]+0.001 or b.low[axis] > a.high[axis]+0.001 then return false end
    end
    return true
end

for detail = 0, 1 do
    local faces = {}
    local g = {triangle = function(_,x,y,z, u,v,t, a,b,c) faces[#faces+1] = {{x,y,z},{u,v,t},{a,b,c}} end}
    Cycles.single(Frame.new(g,origin,origin,detail),{seed=1})
    local list = pieces(faces)
    local reached, queue = {[1] = true}, {1}
    while #queue > 0 do
        local i = table.remove(queue)
        for j, box in ipairs(list) do
            if not reached[j] and touching(list[i],box) then reached[j], queue[#queue+1] = true, j end
        end
    end
    for i, box in ipairs(list) do
        assert(reached[i], ("Loose piece at %.2f %.2f %.2f, level %d"):format(
            box.low[1],box.low[2],box.low[3],detail))
    end
end

local ride = 0
for _, part in ipairs({vehicle.build, vehicle.handlebar}) do
    ride = ride + Probe.build(part,0,vehicle.paint,vehicle.accent).faces
end
ride = ride + Probe.build(vehicle.wheel,0,true).faces + Probe.build(vehicle.wheel,0,false).faces
local report = "PASS parked cycles | single 636/188 -> %d/%d, rack 1312/452 -> %d/%d triangles, rideable %d, "
    .. "%d stands (%d on a slope)"
print(report:format(
    cost.single[1],cost.single[2],cost.rack[1],cost.rack[2],ride,standing,sloping))
