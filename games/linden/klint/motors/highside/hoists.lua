local Sites = require("games.linden.klint.motors.sites")
-- The bike lifts of Highside Cycles. Place, turn and raised height are given in the frame of the yard.
local Hoists = {
    {x=-10.3,z=-17.9,turn=78,high=1.08,paint=0x2f5d73,accent=0xe9e0cc,off={tank=true,front=true}},
    {x=-6.5,z=-22.7,turn=98,high=1,paint=0xe9e0cc,accent=0xd9561f},
    low=0.24, travel=4, control={x=0.86,z=0.42},
}
local reach = 1.25

local function turned(p,x,z)
    local c,s = math.cos(math.rad(p.turn)),math.sin(math.rad(p.turn))
    return p.x+x*c+z*s,p.z-x*s+z*c
end

for _,site in ipairs(Sites) do
    if site.kind=="cycles" then
        for i,p in ipairs(Hoists) do
            p.id,p.yaw = site.id+50+i,site.yaw+math.rad(p.turn)
            p.at,p.switch = {},{id=site.id+50+i}
            p.at.x,p.at.z = Sites.point(site,p.x,p.z)
            p.switch.x,p.switch.z = Sites.point(site,turned(p,Hoists.control.x,Hoists.control.z))
        end
    end
end

-- A point in the frame of a lift, seen from the yard.
Hoists.point = turned

-- Each lift is one replicated bit. It stands raised until somebody lowers it.
function Hoists.populate(cell)
    for _,p in ipairs(Hoists) do
        if math.abs(p.switch.x-cell.x)<=24 and math.abs(p.switch.z-cell.z)<=24 then
            cell.switches = cell.switches or {}
            table.insert(cell.switches,p.switch)
        end
    end
end

-- The lift whose control is within reach of somebody with free hands.
function Hoists.near(player)
    local s = player.state
    if not s or (s.floor or 0)~=0 or player.flight or s.car or s.ragdoll or s.bed or s.sitting then return end
    if s.carry or s.lift or s.cuffs then return end
    for _,p in ipairs(Hoists) do
        if (player.x-p.switch.x)^2+(player.z-p.switch.z)^2<reach^2 then return p end
    end
end

function Hoists.toggle(world,p)
    world.open[p.id] = not world.open[p.id] or nil
end

-- Move the lifts on the screen towards what the server says. The first sight of a lift skips the way there.
function Hoists.advance(world,time)
    local phases = world.hoists or {}
    local dt = phases.time and math.max(0,time-phases.time) or 0
    for _,p in ipairs(Hoists) do
        local goal = world.open[p.id] and 1 or 0
        local phase = phases[p.id] or goal
        local step = dt/Hoists.travel
        phases[p.id] = phase<goal and math.min(goal,phase+step) or math.max(goal,phase-step)
    end
    phases.time,world.hoists = time,phases
end

function Hoists.moving(world,p)
    local phase = world.hoists and world.hoists[p.id]
    return phase~=nil and phase~=(world.open[p.id] and 1 or 0)
end

-- Height of the deck in metres. The pump starts and stops gently.
function Hoists.height(world,p)
    local t = world.hoists[p.id]
    return p.high+(Hoists.low-p.high)*t*t*(3-2*t)
end

return Hoists
