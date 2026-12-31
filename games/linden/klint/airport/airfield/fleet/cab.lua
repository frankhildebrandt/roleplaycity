local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Hull = require("games.linden.klint.airport.airfield.fleet.hull")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local Wheel = require("games.linden.klint.airport.airfield.fleet.wheel")
local interior = require("games.linden.klint.airport.airfield.fleet.interior")
local pane,lining = M.pane+0xdde6e4,0x34393a
-- The cab shares its width with the bodies behind it. The door lies between the two seams.
local Cab = {axle=3.04,rear=1.84,front=4.27,waist=1.98,top=2.96,half=1.28,edge=0.86}
local door,screen = {2.5,3.93},1.03
local arch = Hull.arch(Cab.axle,Cab.axle,Cab.edge,Wheel.hub,0.6)

-- The windows lean inwards and the windscreen leans back above the waist.
local function lean(p,y,out)
    local t = (y-Cab.waist)/(Cab.top-Cab.waist)
    local x,z = p.x+out*p.nx,p.z+out*p.nz
    return {x*(1-0.035*t),y,Cab.rear+(z-Cab.rear)*(1-0.065*t)}
end

-- Outer skin, window sill and the lining inside are one piece.
local function skin(k,palette,plan)
    local dark,paint,seal,inside,rubber = unpack(palette)
    local colors = {dark,paint,paint,paint,seal,inside}
    Hull.wrap(k,plan,function(p)
        local low = math.abs(p.nx)==1 and arch.low(p.z) or Cab.edge
        return {{-0.05,low},{0,low+0.015},{0,1.86},{-0.012,1.93},{-0.035,1.965},{-0.075,1.965},{-0.075,1.3}}
    end,colors)
    for side=-1,1,2 do
        Hull.sweep(k,arch.points(k.detail==0 and 4 or 2),side,{{1.27,0.07},{1.3,0.055},{1.3,0},{0.74,0}},
            {rubber,rubber,rubber})
    end
end
local stampSkin = Parts.form(skin)

local function shell(k,plan,paint)
    local draw = k.detail==0 and stampSkin or skin
    draw(k,{Parts.dark,paint,Parts.seal,lining,Parts.rubber},plan)
    k:box(0,1.29,3.02,2.4,0.02,2.36,Parts.dark)
    k:box(0,0.93,3.04,1.46,0.7,2.4,M.iron+0x2b2f30)
end

-- A hollow post along the outline, with a painted outside and a lined inside.
local function pillar(k,points,color)
    local rows,colors = {},{}
    for i,y in ipairs({Cab.waist-0.03,Cab.top}) do
        local row = {}
        for _,p in ipairs(points) do row[#row+1] = lean(p,y,0) end
        for j=#points,1,-1 do row[#row+1] = lean(points[j],y,-0.06) end
        row[#row+1] = row[1]
        rows[i] = row
    end
    for i=1,2*#points do colors[i] = i<#points and color or lining end
    Surface.smooth(k,38,function() Surface.skin(k,rows,colors,true) end)
end

-- A pane between two places on the outline. A rubber seal runs around it without a gap.
local function glaze(k,p,q)
    local low,high = Cab.waist+0.01,Cab.top-0.05
    local a,b,c,d = lean(p,low,-0.03),lean(p,high,-0.03),lean(q,high,-0.03),lean(q,low,-0.03)
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],pane)
    k:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],pane)
    if k.detail>0 then return end
    k:cord(0.019,Parts.seal,{a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],d[1],d[2],d[3],a[1],a[2],a[3]})
end

local function greenhouse(k,plan,paint)
    local half,back = Cab.half,Cab.rear
    local function flank(side,z) return {x=side*half,z=z,nx=side,nz=0} end
    local right,left = {flank(1,door[2]-0.02)},{{x=-screen,z=Cab.front,nx=0,nz=1}}
    for _,p in ipairs(plan) do
        if p.nz>0 or math.abs(p.nx)<1 or p.z==Cab.front-0.22 then
            if p.x>0 then right[#right+1] = p else left[#left+1] = p end
        end
    end
    right[#right+1] = {x=screen,z=Cab.front,nx=0,nz=1}
    left[#left+1] = flank(-1,door[2]-0.02)
    pillar(k,right,paint)
    pillar(k,left,paint)
    pillar(k,{flank(1,back),flank(1,door[1]+0.05)},paint)
    pillar(k,{flank(-1,door[1]+0.05),flank(-1,back)},paint)
    k:box(0,2.47,back+0.03,2.44,1,0.06,paint)
    k:box(0,2.47,back+0.075,2.4,1,0.02,lining)
    glaze(k,flank(1,door[1]+0.04),right[1])
    glaze(k,right[#right],left[1])
    glaze(k,left[#left],flank(-1,door[1]+0.04))
    Surface.pad(k,0,3.02,(back+4.14)/2,2.53,0.23,4.14-back,paint,0.2,0.07)
end

-- Seams, hinges, the recessed handle and the grab rail. Paint is missing where people climb in.
local function doors(k,side)
    local x = Cab.half+0.0015
    local low = arch.low(Cab.axle)+0.075
    for _,z in ipairs(door) do Parts.mark(k,side,x,(low+1.96)/2,z,0.012,1.96-low,Parts.seal) end
    Parts.mark(k,side,x,low,(door[1]+door[2])/2,door[2]-door[1],0.012,Parts.seal)
    k:box(side*Cab.half,1.72,2.72,0.012,0.09,0.24,Parts.dark)
    if k.detail>0 then return end
    local out = side*(Cab.half+0.025)
    k:rod(out,1.735,2.62,out,1.735,2.82,0.013,Parts.steel,5)
    for _,z in ipairs({2.63,2.81}) do k:rod(side*Cab.half,1.735,z,out,1.735,z,0.011,Parts.steel,3) end
    for _,y in ipairs({1.36,1.84}) do k:rod(side*(x+0.004),y-0.06,3.955,side*(x+0.004),y+0.06,3.955,0.017,Parts.iron,5) end
    Parts.rail(k,0.016,Parts.steel,{side*1.25,1.5,2.4, side*1.31,1.55,2.4, side*1.3,2.6,2.4, side*1.25,2.65,2.4})
    Parts.worn(k,side,x+0.002,{
        {1.655,2.7,0.17,0.016,4},{1.64,2.79,0.06,0.028,-20},{1.79,2.58,0.05,0.012,38},
        {1.24,3.3,0.2,0.011,2},{1.26,3.62,0.08,0.02,-9},
    })
end

-- The bumper wraps around both corners and carries the lamps. Behind it a tread leads up to each door.
local function bumper(k,trim)
    local steps = k.detail==0 and 4 or 1
    local plan = Hull.plan(2.58,3.7,4.31,0.26,steps,{},false)
    Hull.wrap(k,plan,{{-0.06,0.43},{0,0.46},{0,0.84},{-0.03,0.87},{-0.2,0.87}},{Parts.dark,trim,trim,Parts.dark})
    for side=-1,1,2 do
        Parts.block(k,side*0.87,0.655,4.312,0.44,0.2,0.03,Parts.dark,0.012)
        Parts.lamp(k,side*0.8,0.655,4.327,0.075)
        k:box(side*0.99,0.655,4.33,0.11,0.13,0.022,Parts.amber)
        if k.detail==0 then
            k:box(side*1.17,0.6,3.72,0.16,0.32,0.06,Parts.dark)
            k:box(side*1.292,0.65,3.93,0.008,0.24,0.34,Parts.seal)
            k:box(side*1.27,0.56,3.93,0.07,0.024,0.32,Parts.zinc)
            k:rod(side*0.42,0.55,4.3,side*0.42,0.55,4.322,0.045,Parts.seal,8)
            Parts.worn(k,side,1.297,{{0.79,3.95,0.24,0.014,3},{0.5,3.99,0.13,0.012,-6}})
        end
    end
end

-- Air inlet with folded louvres in a rubber frame below the seam of the service flap, and the wipers above it.
local function face(k)
    Parts.block(k,0,1.4,Cab.front,1.62,0.56,0.03,Parts.seal,0.012)
    Parts.slats(k,0,1.15,Cab.front+0.017,1.52,0.5,0.032,k.detail==0 and 6 or 2,Parts.iron)
    if k.detail>0 then return end
    Paint.face(k,0,1.79,Cab.front+0.0015,1.98,0.01,Parts.seal)
    for side=-1,1,2 do Paint.face(k,side*0.985,1.435,Cab.front+0.0015,0.01,0.7,Parts.seal) end
    for _,x in ipairs({-0.86,0.02}) do
        k:rod(x,1.93,Cab.front+0.006,x+0.46,2.3,4.243,0.009,Parts.seal,4)
        k:rod(x+0.12,2.05,4.27,x+0.62,2.47,4.214,0.011,Parts.seal,4)
    end
    for _,m in ipairs({{-0.55,1.77,0.09,0.012,12},{0.71,1.05,0.13,0.012,-5},{0.93,1.12,0.04,0.02,30}}) do
        Paint.face(k,m[1],m[2],Cab.front+0.002,m[3],m[4],Parts.bare,m[5])
    end
end

function Cab.draw(k,paint,trim)
    local near = k.detail==0
    local steps = near and 4 or 2
    local stations = arch.stations(steps)
    local plan = Hull.plan(2*Cab.half,Cab.rear,Cab.front,0.22,near and 3 or 1,stations,false)
    shell(k,plan,paint)
    greenhouse(k,plan,paint)
    interior(k)
    bumper(k,trim)
    face(k)
    for side=-1,1,2 do
        doors(k,side)
        Parts.mirror(k,side,1.24,2.5,4.0)
    end
end

-- The same outline once its windows only cover a few pixels. The cab ends above the tyres, so none of them is cut.
function Cab.distant(k,paint,trim)
    k:box(0,1.545,3.05,2.56,0.87,2.42,paint)
    k:box(0,2.44,3,2.46,0.94,2.3,M.glass+0x273b41)
    k:box(0,3.02,2.99,2.53,0.23,2.3,paint)
    k:box(0,0.78,3.985,2.56,0.66,0.65,trim)
end

return Cab
