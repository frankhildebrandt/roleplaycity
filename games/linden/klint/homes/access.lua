local Leases = require("games.linden.klint.homes.leases")
local Motion = require("games.linden.doors.motion")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Access = {}
local first = require("games.linden.klint.homes.level").Doors.first

-- Thousands of doors stay out of the update loop until somebody uses them.
function Access.track(world,door)
    if not door.building then return end
    world.active = world.active or {}
    world.active[door.id] = door
end

function Access.allowed(world,player,door)
    return not door.unit or Leases.allowed(world.leases,player,door.unit)
end

local function forget(world,door)
    world.active[door.id],world.doorState[door.id],world.opening[door] = nil,nil,nil
    for _,leaf in ipairs(door.leaves) do world.poses[leaf.box] = nil end
end

local function attended(door,players,radius)
    for _,p in pairs(players) do
        if (p.state.floor or 0)==door.floor and (p.x-door.x)^2+(p.z-door.z)^2<radius^2 then return true end
    end
end

-- Doors with a closer fall shut behind people. Room doors wait until the flat is empty again.
local function close(world,door,players,dt)
    if door.automatic or not world.open[door.id] then return end
    if attended(door,players,door.closer and 2.1 or 11) then
        door.idle = 0
        return
    end
    door.idle = (door.idle or 0)+dt
    if door.idle>(door.closer and 1.6 or 25) then world.open[door.id],door.idle = nil,nil end
end

function Access.step(world,players,dt,radius,update)
    for _,p in pairs(players) do
        local b = p.z>10000 and Stock.at(p.x,p.z)
        local plan = b and b.plans[p.state.floor or 0]
        if plan and plan.lift then
            for _,door in ipairs(Storeys.get(world.objects,b,plan.level).doors) do
                if door.automatic then Access.track(world,door) end
            end
        end
    end
    for id,door in pairs(world.active or {}) do
        close(world,door,players,dt)
        update(world,door,players,dt,radius)
        if not world.open[id] and not world.open[door.lockId] and Motion.state(world,door).phase==0 then forget(world,door) end
    end
end

-- Remember which doors the last picture already showed open. Only the others still have to swing.
local function opened(world)
    local before,now = world.shownOpen or {},{}
    for id in pairs(world.open) do
        if id>=first then now[id] = true end
    end
    world.shownOpen = now
    return before
end

-- The server only names open doors. Those of a loaded storey swing, all others are out of sight.
function Access.display(world,time,previous)
    local dt = time and previous and time>=previous and time-previous or nil
    local before = opened(world)
    for id in pairs(world.open) do
        if id>=first and not (world.active and world.active[id]) then
            local door = Storeys.door(world.objects,id)
            if door then
                Access.track(world,door)
                if dt and not before[id] then Motion.shut(world,door) end
            end
        end
    end
    for id,door in pairs(world.active or {}) do
        Motion.advance(world,door,dt)
        if not world.open[id] and Motion.state(world,door).phase==0 then
            world.active[id],world.doorState[id] = nil,nil
            for _,leaf in ipairs(door.leaves) do world.poses[leaf.box] = nil end
        end
    end
end

return Access
