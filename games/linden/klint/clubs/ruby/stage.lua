local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local drape = require("games.linden.klint.clubs.velvet")
local Stage = {}
local a = Plan.stage
local velvet,brass,amber = M.velvet+0x831528,M.lacquer+0xb98a4a,0x01ffbb76
local silk = M.wear+0xb8843f
-- Both wings hang inside the valance beam and stay within their collider up to the tie. Metres on the stage frame.
local wing = {x=3.13,z=1.69,outer=3.46,leading=2.36,grip=0.165,hem=0.31,
              top=3.33,tie=1.4,floor=a.y+0.018,cloth=2}

function Stage.solids(solid)
    solid(a.x,a.z-2.19,a.w,0.31,3.55,a.y)
    for s=-1,1,2 do solid(a.x+s*3.13,a.z+1.67,0.64,0.38,3.55,a.y) end
end

-- Twist two strands into a cord around the bundle. The outer end rises to the hook on the pole.
local function cord(k,s)
    local n = k.detail==0 and 36 or 12
    local strands = k.detail==0 and 2 or 1
    local twist,r = strands==2 and 0.0105 or 0,strands==2 and 0.0125 or 0.021
    for strand=1,strands do
        local x,y,z
        for i=0,n do
            local turn,phase = i*2*math.pi/n,i*12*math.pi/n+strand*math.pi
            local out = twist*math.cos(phase)
            local u = s*(wing.x+(wing.grip+0.024+out)*math.cos(turn))
            local v = wing.tie+0.022*math.cos(turn)+twist*math.sin(phase)
            local w = wing.z-0.004+(0.098+out)*math.sin(turn)
            if x then k:rod(x,y,z,u,v,w,r,silk,4) end
            x,y,z = u,v,w
        end
    end
end

-- The tassel hangs plumb from the front of the cord, clear of the folds below it.
local function tassel(k,s)
    local x,z = s*(wing.x-0.05),wing.z+0.118
    local sides = k.detail==0 and 10 or 5
    k:tube(x,wing.tie-0.12,z,x,wing.tie-0.01,z,0.008,0.008,4,silk)
    k:tube(x,wing.tie-0.155,z,x,wing.tie-0.115,z,0.024,0.014,sides,silk)
    k:post(x,wing.tie-0.17,z,0.019,0.017,brass,nil,sides)
    k:tube(x,wing.tie-0.33,z,x,wing.tie-0.168,z,0.031,0.02,sides,silk)
end

-- A brass pole carries the end of the valance beam and the hook that holds the cord.
local function tieback(k,s)
    local x,z,y = s*3.39,1.545,wing.tie+0.03
    local sides = k.detail==0 and 12 or 6
    k:post(x,a.y,z,0.04,0.012,brass,nil,sides)
    k:post(x,a.y,z,0.018,3.34-a.y,brass,nil,sides)
    cord(k,s)
    tassel(k,s)
    if k.detail>0 then return end
    k:rod(x,y,z,x,y,z+0.075,0.007,brass,6)
    k:rod(x,y,z+0.075,x,y+0.03,z+0.085,0.007,brass,6)
    k:rod(s*(wing.x+wing.grip+0.024),wing.tie+0.022,wing.z,x,y+0.008,z+0.066,0.011,silk,6)
end

-- Draw the pleated backdrop and sweep both wings aside into their silk ties.
local function curtains(k,ink)
    drape(k,0,a.y,-2.19,a.w,3.75-a.y,0.076,18,0x831528,M.velvet)
    k:cord(0.033,0x01000000+ink,{-0.83,2.27,-1.98,-0.43,2.7,-1.98,0.43,2.7,-1.98,
        0.83,2.27,-1.98,0,1.18,-1.98,-0.83,2.27,-1.98,0.83,2.27,-1.98})
    k:bevel(0,3.51,1.67,a.w,0.46,0.27,velvet,0.042,0.038,true)
    drape(k,0,3.27,1.836,a.w,0.48,0.039,24,0x711323,M.velvet)
    k:rod(-a.w/2,3.28,1.87,a.w/2,3.28,1.87,0.021,brass,8)
    for s=-1,1,2 do
        drape.tied(k,s,wing,0x831528)
        tieback(k,s)
        k:rod(s*0.43,2.7,-1.98,0,1.18,-1.98,0.023,brass)
        k:post(s*0.43,2.7,-1.98,0.011,1.05,brass)
    end
end

local function spots(k)
    for s=-1,1,2 do
        local x = s*1.95
        k:post(x,3.36,2.09,0.022,0.39,brass)
        k:tube(x,3.41,2.12,x*0.86,3.12,1.94,0.12,0.16,20,M.iron+0x251920)
        k:rod(x*0.863,3.126,1.944,x*0.857,3.114,1.936,0.172,brass,20)
        k:rod(x*0.86,3.12,1.94,x*0.85,3.1,1.93,0.128,s<0 and 0x01ff4f9a or 0x01fb5057,20)
    end
end

-- Boards with a brass nosing and small footlights along the front edge.
local function tread(k,x,y,z,w,d)
    local boards = M.planks+0x4a2328
    k:bevel(x,y/2+0.005,z-d/2,w,y-0.01,d,boards,0.03,0.009,true)
    k:bevel(x,y-0.048,z+0.006,w-0.04,0.07,0.022,brass,0.008)
    local n = math.max(1,math.floor(w/0.5))
    for i=1,n do
        local u = x+w*((i-0.5)/n-0.5)
        k:rod(u,y-0.048,z+0.012,u,y-0.048,z+0.024,0.024,amber,k.detail==0 and 12 or 6)
    end
end

-- The treads leave a gap for the runway. A second flight joins the wing.
function Stage.draw(k,p)
    local f = k:at(a.x,0,a.z)
    f:bevel(0,(a.y+0.01)/2,0,a.w,a.y-0.01,a.d,M.planks+0x4a2328,0.04,0.009,true)
    local wing = k:at(a.x-a.w/2,0,(Plan.wing.front+Plan.wing.back)/2,-90)
    for i=1,2 do
        local y,z = a.y*(3-i)/3,i*Plan.tread
        for s=-1,1,2 do
            local w = a.w/2-Plan.runway.half-0.01
            tread(f,s*(a.w-w)/2,y,a.d/2+z,w,Plan.tread)
        end
        tread(wing,0,y,z,Plan.wing.front-Plan.wing.back,Plan.tread)
    end
    curtains(f,p.brand.ink)
    if k.detail==0 then spots(f) end
end

-- One lamp in front of the valance lights the faces, the other one the backdrop.
function Stage.lights(lamp)
    lamp(a.x,2.85,-13.3,5.6,0xff7a60,2.3)
    lamp(a.x,2.6,-16.3,4.8,0xff4a4a,1.5)
end

return Stage
