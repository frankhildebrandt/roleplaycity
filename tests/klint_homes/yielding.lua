-- Use home doors while standing right in their way: the user steps aside, a bystander still keeps them from moving.
local Game = require("games.linden")
local Access = require("games.linden.klint.homes.access")
local Levels = require("games.linden.levels")
local Simulation = require("engine.simulation")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local World = require("engine.world")
local sim = Simulation.new(Game)
local world, user, other = sim.world, sim:join(1, "Nora"), sim:join(2, "Tom")
local styles, used, tight = {street=true, house=true, flat=true, room=true, service=true}, 0, 0
local trapped = 0

local function ticks(n)
    for _ = 1, n do sim:step() end
end

local function stand(player, door, v, u)
    u = u or 0
    player.state.floor, player.nextAction = door.floor, nil
    player.x, player.z = door.x+u*door.cos+v*door.sin, door.z-u*door.sin+v*door.cos
end

local function clear(door)
    return not Levels.view(world, door.floor):blocked(user.x, user.z, Game.radius)
end

-- The open leaf shuts in whoever stands between it and the wall beside its hinge.
local function behind(door)
    local dx, dz = user.x-door.x, user.z-door.z
    local u, v = dx*door.cos-dz*door.sin, (dx*door.sin+dz*door.cos)*door.swing
    return u*door.leaves[1].side>0 and v>0 and v<door.depth
end

local function try(door, u)
    stand(user, door, door.swing*0.6, u*door.leaves[1].side)
    if not clear(door) then return end
    if not sim:action(user, "use") then tight = tight+1 return end
    ticks(60)
    assert(world.open[door.id] and world.doorState[door.id].phase==1, "Stuck half open "..door.id)
    assert(clear(door), "The leaf caught its user "..door.id)
    if behind(door) then trapped = trapped+1 end
    stand(user, door, 0)
    if clear(door) and sim:action(user, "use") then
        ticks(90)
        assert(not world.open[door.id], "Does not close "..door.id)
        assert(clear(door), "The closing leaf caught its user "..door.id)
    end
    world.open[door.id] = nil
    stand(user, door, 40)
    ticks(50)
    used = used+1
end

stand(other, {x=0, z=0, sin=0, cos=1, floor=0}, 60)
for _, id in ipairs({"ashbank-chain-32", "ashbank-semi-4", "ashbank-row-3", "slate-chain-8"}) do
    local house
    for _, b in ipairs(Stock.all()) do if b.id==id then house = b end end
    for level = 0, math.min(1, house.top) do
        for _, door in ipairs(Storeys.get(world.objects, house, level).doors) do
            if styles[door.style] and door.swing~=0 then
                for u = 0, 0.4, 0.4 do try(door, u) end
            end
        end
    end
end
print(("Klint housing · %d doors make their user step aside, %d without room for it"):format(used, tight))
print(("Klint housing · %d users ended up behind the leaf"):format(trapped))
assert(used>30 and tight*10<used and trapped*10<used)

-- Only the user yields. Nobody may push others around with a door.
local door
for _, b in ipairs(Stock.all()) do if b.id=="ashbank-semi-4" then door = Storeys.get(world.objects, b, 0).doors[1] end end
stand(user, door, -door.swing*1.2)
stand(other, door, door.swing*0.6)
local x, z = other.x, other.z
ticks(1)
assert(not sim:action(user, "use") and not world.open[door.id] and other.x==x and other.z==z)

-- A client that sees a door open for the first time lets it swing. One that arrives later finds it open.
local function phase(seen)
    local view = World.new(Game.layout)
    Storeys.get(view.objects, door.building, 0)
    if seen then view.open = {[door.id]=true} end
    Access.display(view, 1)
    view.open = {[door.id]=true}
    Access.display(view, 1.1, 1)
    return view.doorState[door.id].phase
end
local swinging = phase(false)
assert(swinging>0 and swinging<1 and phase(true)==1)
