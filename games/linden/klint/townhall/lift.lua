local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.townhall.site")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Lift = {name="OLD TOWN HALL    /    ELEVATOR",order={1,0},
    names={[0]="0     Reception  /  Assembly Hall","1     Team Offices"}}
local width,rear = 1.2,2.6
local oak,brass,dark,glow = M.planks+0x7a5136,0xb08d52,0x22292c,0x01fff0d8

function Lift.cabin(p)
    local u,v = Site.locate(p.x,p.z)
    local l = Site.lift
    if math.abs(u-l.x)<l.half and v<l.door and v>l.door-rear then return Lift end
end

-- A panelled car with a handrail. Local +Z faces the landing.
local function car(k,here)
    local h = Site.lift.half
    k:box(0,0.006,-rear/2,2*h,0.012,rear,0x4a3a30)
    k:box(0,2.62,-rear/2,2*h,0.06,rear,0xd8cfbb)
    k:box(0,2.583,-rear/2,1.1,0.014,1.5,glow)
    k:box(0,1.3,-rear,2*h,2.6,0.05,oak)
    for s=-1,1,2 do
        k:box(s*h,1.3,-rear/2,0.05,2.6,rear,oak)
        k:box(s*(h-0.05),0.92,-rear/2,0.04,0.06,rear-0.3,brass)
    end
    k:box(0,0.92,-rear+0.06,2*h-0.2,0.06,0.04,brass)
    if k.detail>0 then return end
    k:box(h-0.035,1.25,-0.5,0.02,0.42,0.16,brass)
    for n=0,1 do k:box(h-0.05,1.17+n*0.16,-0.5,0.014,0.07,0.07,n==here and 0x01ffb44d or dark) end
end

-- Call plate, threshold and a brass frame around the doors.
local function landing(k)
    for s=-1,1,2 do k:box(s*(width/2+0.06),1.25,0.025,0.12,2.5,0.05,brass) end
    k:box(0,2.56,0.025,width+0.24,0.12,0.05,brass)
    k:box(0,0.006,-0.1,width,0.012,0.2,brass)
    k:box(width/2+0.34,1.1,0.01,0.11,0.24,0.02,brass)
    if k.detail==0 then k:box(width/2+0.34,1.1,0.024,0.05,0.05,0.01,0x01ffb44d) end
end

function Lift.build(b)
    local l = Site.lift
    local inner = l.half+0.1
    for s=-1,1,2 do
        local w = inner-width/2
        F.wall(b,l.x+s*(width/2+w/2),l.door,w,0.2)
    end
    b:wall(l.x,3.35,l.door,width,1.8,0.2,b.finish.wall)
    b:solid(l.x,2.125,l.door-rear-0.05,2*inner,4.25,0.15)
    b:part(car,l.x,0,l.door-0.1,0,b.floor)
    b:part(landing,l.x,0,l.door+0.1,0)
    b:light(l.x,2.2,l.door-rear/2,3.2,0xffecd0,0.8)
    b:door(l.x,l.door,width,0,"lift").automatic = true
end

return Lift
