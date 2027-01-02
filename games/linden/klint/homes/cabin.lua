local Doors = require("games.linden.klint.homes.doors")
local Lift = require("games.linden.klint.homes.lift")
local M = require("games.linden.scenery.materials")
local Walls = require("games.linden.klint.homes.walls")
local Cabin = {ceiling=2.36}
local steel,bright,graphite = M.lacquer+0x8f9898,M.lacquer+0xb9c0bf,0x22292c
local walnut,rubber,mirror = M.lacquer+0x5a3926,0x3b3f40,M.lacquer+0x27343a
local display,key,amber,glow = 0x10171b,0xd9dcd6,0x01ffb44d,0x01fff0ce
local panel,casing,digits = 0.035,0.13,0xffcb71

-- The car keeps clear of the thickest wall its shaft has on any storey. So it looks the same wherever it stops.
local function edges(b,index)
    local left,right = 0,0
    for n=0,b.top do
        local plan = b.plans[n]
        local s = plan.lift and (plan.lifts or {plan.lift})[index].space
        if s then
            left = math.max(left,Walls.depth(plan,s,true,s.x1))
            right = math.max(right,Walls.depth(plan,s,true,s.x2))
        end
    end
    return left+panel,right+panel
end

-- U runs along the door from its middle. V leaves the line of the door and is positive on the landing.
local function measure(b,plan,car,index)
    local s,d = car.space,car.door
    local out = d.z>car.z and 1 or -1
    local far = out>0 and s.z1 or s.z2
    local left,right = edges(b,index)
    local at = {x=d.x,z=d.z,out=out,high=d.height or Doors.height,half=d.width/2,left=s.x1-d.x+left,right=s.x2-d.x-right,
        back=Walls.depth(plan,s,false,far)+panel-math.abs(far-d.z),
        front=-Walls.depth(plan,s,false,d.z)-0.02,landing=out>0 and d.far or -d.near}
    at.call,at.keys = at.half+casing+0.12,at.front-0.3
    return at
end

-- Steel lines the opening and frames it on both sides. The leaves slide into the wall behind the lining.
local function portal(box,at)
    local high = at.high
    local deep = at.landing-at.front
    local middle = (at.landing+at.front)/2
    for side=-1,1,2 do
        box(side*(at.half-0.004),high/2,middle,0.01,high,deep+0.04,steel)
        box(side*(at.half+casing/2),high/2,at.landing+0.02,casing,high,0.04,bright)
    end
    box(0,high-0.003,middle,2*at.half,0.006,deep+0.04,steel)
    box(0,high+0.15,at.landing+0.025,2*(at.half+casing),0.3,0.05,bright)
    box(0,high+0.155,at.landing+0.051,0.44,0.18,0.012,display)
    box(0,0.004,middle,2*at.half,0.01,deep+0.08,bright)
    for side=-1,1,2 do box(0,0.0075,middle+side*0.024,2*at.half,0.006,0.016,graphite) end
end

local function caller(box,at)
    box(at.call,1.12,at.landing+0.01,0.13,0.34,0.02,bright)
    box(at.call,1.12,at.landing+0.021,0.1,0.31,0.006,graphite)
    box(at.call,1.12,at.landing+0.026,0.066,0.066,0.01,amber)
    box(at.call,1.12,at.landing+0.032,0.05,0.05,0.01,key)
end

-- Panels of equal width with dark joints between them cover one wall of the car.
local function cladding(from,to,put)
    local count = math.max(1,math.floor((to-from)/0.75+0.5))
    local w = (to-from)/count
    for i=1,count do put(from+(i-0.5)*w,w-0.014) end
end

local function sides(box,at)
    local middle,deep = (at.front+at.back)/2,at.front-at.back
    for side,u in pairs({[-1]=at.left,[1]=at.right}) do
        box(u+side*panel/2,Cabin.ceiling/2,middle,panel,Cabin.ceiling,deep,graphite)
        cladding(at.back,at.front,function(v,w) box(u,1.23,v,0.014,2.2,w,steel) end)
        local from,to = at.back+0.09,side>0 and at.keys-0.18 or at.front-0.12
        box(u-side*0.07,0.92,(from+to)/2,0.03,0.045,to-from,bright)
        for _,v in ipairs({from+0.12,to-0.12}) do box(u-side*0.035,0.92,v,0.07,0.025,0.03,graphite) end
    end
end

local function rear(box,at)
    local middle,w = (at.left+at.right)/2,at.right-at.left
    box(middle,Cabin.ceiling/2,at.back-panel/2,w,Cabin.ceiling,panel,graphite)
    cladding(at.left,at.right,function(u,wide)
        box(u,0.47,at.back,wide,0.7,0.014,walnut)
        box(u,1.6,at.back,wide,1.3,0.014,mirror)
    end)
    box(middle,0.92,at.back+0.07,w-0.18,0.045,0.03,bright)
end

-- Steel covers the wall on both sides of the door and above it.
local function front(box,at)
    local high = at.high
    for _,span in ipairs({{at.left,-at.half},{at.half,at.right}}) do
        box((span[1]+span[2])/2,Cabin.ceiling/2,at.front+0.01,span[2]-span[1],Cabin.ceiling,0.02,steel)
    end
    box(0,(high+Cabin.ceiling)/2,at.front+0.01,2*at.half,Cabin.ceiling-high,0.02,steel)
end

-- Every storey has its button. The one where the car stands is lit.
local function buttons(box,at,b,here)
    local u = at.right-0.012
    box(u,1.28,at.keys,0.02,0.86,0.24,bright)
    box(u-0.01,1.6,at.keys,0.012,0.13,0.18,display)
    for n=0,b.top do
        if b.plans[n].lift then
            local y,v = 0.96+math.floor(n/2)*0.13,at.keys+(n%2-0.5)*0.1
            box(u-0.012,y,v,0.012,0.066,0.066,n==here and amber or graphite)
            box(u-0.018,y,v,0.012,0.05,0.05,key)
        end
    end
end

local function shell(box,at)
    local middle,across,w,deep = (at.left+at.right)/2,(at.front+at.back)/2,at.right-at.left,at.front-at.back
    box(middle,0.003,across,w,0.006,deep,rubber)
    box(middle,Cabin.ceiling+0.03,across,w,0.06,deep,steel)
    box(middle,Cabin.ceiling-0.006,across,w-0.5,0.012,deep-0.5,glow)
end

-- Fit the car into its shaft and the portal around its door. Only the ceiling stops anything, so the floor stays clear.
local function install(level,car,index)
    local plan,b = level.plan,level.building
    local at = measure(b,plan,car,index)
    level.cabins[index] = at
    local function box(u,y,v,w,h,d,color)
        level:part(at.x+u,level.y+y,at.z+at.out*v,w,h,d,color)
    end
    portal(box,at)
    caller(box,at)
    sides(box,at)
    rear(box,at)
    front(box,at)
    buttons(box,at,b,level.number)
    shell(box,at)
    level:solid(car.x,level.y+Cabin.ceiling,car.z,at.right-at.left,0.06,at.front-at.back)
end

-- Most houses have one car. Where several stand side by side, each has a shaft and a door of its own.
local function cars(plan) return plan.lifts or {plan.lift} end

function Cabin.build(level)
    level.cabins = {}
    for i,car in ipairs(cars(level.plan)) do install(level,car,i) end
end

function Cabin.light(level)
    for _,car in ipairs(cars(level.plan)) do
        level.lamps[#level.lamps+1] = {x=car.x,y=level.y+Cabin.ceiling-0.25,z=car.z,space=car.space,range=3}
    end
end

-- The storey stands above the door and above the buttons in the car.
local function label(font,level,at)
    local b = level.building
    local text,y = Lift.storey(b,level.number),b.y+level.y
    local function sign(u,h,v,size,yaw)
        local x,z = b:point(at.x+u,at.z+at.out*v)
        font:sign(text,x,y+h,z,size,b.yaw+yaw,digits,0.004)
    end
    sign(0,at.high+0.155,at.landing+0.06,0.13,at.out>0 and 0 or math.pi)
    sign(at.right-0.032,1.6,at.keys,0.09,-math.pi/2)
end

function Cabin.label(font,level)
    for _,at in ipairs(level.cabins) do label(font,level,at) end
end

return Cabin
