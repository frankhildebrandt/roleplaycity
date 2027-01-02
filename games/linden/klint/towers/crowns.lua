-- What stands on the roofs: lift houses, louvred plant rooms, tanks, lanterns and spires.
local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.towers.plan")
local Edge = require("games.linden.klint.towers.edge")
local Crowns = {}
local steel,zinc,copper,timber = M.iron+0x3b4246,M.iron+0x7c8385,M.roof+0x5d8477,M.exterior(M.planks)+0x6a4f3c
local felt = M.concrete+0x4d4f50

local function middle(plan)
    local x,z = 0,0
    for _,p in ipairs(plan) do x,z = x+p[1]/#plan,z+p[2]/#plan end
    return x,z
end

-- The sides of a plan rise to one point, or close it as a flat roof at their own height.
local function peak(k,plan,low,high,color)
    local x,z = middle(plan)
    for i,a in ipairs(plan) do
        local b = plan[i%#plan+1]
        k:tri(a[1],low,a[2],b[1],low,b[2],x,high,z,color)
    end
end

-- A closed block with plain sides and a flat roof.
local function block(k,plan,low,high,color,lid)
    for _,side in ipairs(Plan.edges(plan)) do
        local e = Edge.new(k,side)
        e:wall(0,e.length,low,high,0,color)
    end
    peak(k,plan,high,high,lid or color)
end

-- The flat roof lies behind a parapet with a coping, so the top edge has depth from every height.
function Crowns.parapet(k,plan,y,color,lid)
    peak(k,plan,y,y,lid or felt)
    for _,side in ipairs(Plan.edges(plan)) do
        local e = Edge.new(k,side)
        local u,v = e:span(-0.45)
        e:course(y-0.55,y+0.95,0.2,color)
        e:shelf(y+0.95,-0.45,0,color)
        e:wall(v,u,y,y+0.95,-0.45,color)
    end
end

local function mast(k,x,z,y,rise)
    k:tube(x,y,z,x,y+rise*0.55,z,0.5,0.3,6,steel)
    k:tube(x,y+rise*0.55,z,x,y+rise,z,0.22,0.08,5,zinc)
    k:box(x,y+rise,z,0.36,0.46,0.36,0x01ff3b22)
end

-- Cooling towers in a row and the lift house beside them.
local function machines(k,x,z,y,w,d,wall)
    block(k,Plan.rect(w*0.42,d*0.5,x-w*0.2,z),y,y+4.6,wall,felt)
    block(k,Plan.rect(w*0.2,d*0.3,x-w*0.2,z),y+4.6,y+6.4,wall,felt)
    for i=-1,1,2 do
        local u,v = x+w*0.2,z+i*d*0.17
        k:box(u,y+1.5,v,w*0.24,3,d*0.24,zinc)
        k:tube(u,y+3,v,u,y+3.9,v,d*0.09,d*0.1,10,steel)
    end
end

-- Louvres stand in front of the plant room as one dark band above the last storey.
local function louvred(k,plan,y,high,color)
    block(k,plan,y,high,steel,felt)
    for _,side in ipairs(Plan.edges(plan)) do
        local e = Edge.new(k,side)
        local count = math.max(1,math.floor(e.length/2.4+0.5))
        for i=0,count do
            local u = i*e.length/count
            e:wall(u-0.22,u+0.22,y,high+0.5,0.3,color)
            e:flank(u-0.22,y,high+0.5,0,0.3,color)
            e:flank(u+0.22,y,high+0.5,0,0.3,color,true)
        end
        e:course(high-0.5,high+0.3,0.34,color)
    end
end

function Crowns.plant(k,t,s)
    local x,z = middle(t.plan)
    machines(k,x,z,t.high,t.w*0.78,t.d*0.8,s.wall)
    mast(k,x-t.w*0.16,z,t.high+6.4,11)
end

function Crowns.screen(k,t,s)
    local x,z = middle(t.plan)
    louvred(k,Plan.rect(t.w*0.7,t.d*0.58,x,z),t.high,t.high+5,s.trim)
    for i=-1,1,2 do mast(k,x+i*t.w*0.24,z,t.high+5,10+3*i) end
end

function Crowns.louvres(k,t,s)
    louvred(k,Plan.inset(t.plan,0.5),t.high,t.high+6.2,s.bars)
    local x,z = middle(t.plan)
    machines(k,x,z,t.high+6.2,t.w*0.5,t.d*0.5,steel)
end

-- A roof that slopes over the full width, closed at its sides.
function Crowns.wedge(k,t,s)
    local x,z = middle(t.plan)
    local u,v,low,high = t.w*0.42,t.d*0.42,t.high,t.high+t.d*0.42
    k:tri(x-u,low,z+v,x+u,low,z+v,x+u,high,z-v,M.glass+0x4a5f6e)
    k:tri(x-u,low,z+v,x+u,high,z-v,x-u,high,z-v,M.glass+0x4a5f6e)
    k:tri(x+u,low,z+v,x+u,low,z-v,x+u,high,z-v,s.wall)
    k:tri(x-u,low,z-v,x-u,low,z+v,x-u,high,z-v,s.wall)
    k:tri(x+u,low,z-v,x-u,low,z-v,x-u,high,z-v,s.wall)
    k:tri(x+u,low,z-v,x-u,high,z-v,x+u,high,z-v,s.wall)
end

-- Small blocks step up to a mast, each with the same slim piers as the storeys below.
function Crowns.lantern(k,t,s)
    local x,z = middle(t.plan)
    local y,w,d = t.high,t.w*0.66,t.d*0.66
    for i=1,3 do
        local rise = 5.6-i*0.9
        local plan = Plan.notch(w,d,w*0.16,x,z)
        block(k,plan,y,y+rise,s.wall,s.trim)
        for _,side in ipairs(Plan.edges(plan)) do
            local e = Edge.new(k,side)
            if e.length>w*0.4 then
                for j=1,3 do
                    local u = e.length*(j-0.5)/3
                    e:wall(u-e.length*0.09,u+e.length*0.09,y+0.7,y+rise-0.9,0.06,s.spandrel)
                end
            end
            e:course(y+rise-0.5,y+rise+0.2,0.22,s.trim)
        end
        y,w,d = y+rise,w*0.7,d*0.7
    end
    k:tube(x,y,z,x,y+4,z,w*0.42,w*0.14,8,zinc)
    mast(k,x,z,y+3.4,17)
end

-- A steep hipped roof on a recessed drum with a small lantern.
function Crowns.pyramid(k,t,s)
    local x,z = middle(t.plan)
    local plan,y = Plan.rect(t.w*0.86,t.d*0.86,x,z),t.high
    block(k,plan,y,y+2.6,s.wall)
    for _,side in ipairs(Plan.edges(plan)) do Edge.new(k,side):course(y+2.1,y+2.9,0.35,s.trim) end
    local high = y+2.9+math.min(t.w,t.d)*0.72
    peak(k,plan,y+2.9,high,copper)
    k:tube(x,high-1.6,z,x,high+1.2,z,0.9,0.9,8,s.trim)
    k:tube(x,high+1.2,z,x,high+3.6,z,1.1,0,8,copper)
end

-- A colonnade around the lift house below a stepped lid.
function Crowns.temple(k,t,s)
    local x,z = middle(t.plan)
    local w,d,y = t.w*0.72,t.d*0.72,t.high
    local plan = Plan.rect(w,d,x,z)
    block(k,Plan.inset(plan,1.1),y,y+6,s.spandrel)
    for _,side in ipairs(Plan.edges(plan)) do
        local e = Edge.new(k,side)
        local count = math.max(2,math.floor(e.length/2.6+0.5))
        for i=0,count do
            local u = 0.5+i*(e.length-1)/count
            e:wall(u-0.5,u+0.5,y,y+6,0,s.wall)
            e:flank(u-0.5,y,y+6,-1,0,s.wall)
            e:flank(u+0.5,y,y+6,-1,0,s.wall,true)
        end
        e:course(y+5.4,y+6.5,0.3,s.trim)
        e:shelf(y+5.4,-1.1,0,s.wall,true)
    end
    peak(k,plan,y+6.5,y+6.5,felt)
    block(k,Plan.inset(plan,1.9),y+6.5,y+8.3,s.trim,felt)
    block(k,Plan.inset(plan,3.4),y+8.3,y+10,s.wall,felt)
end

-- Timber tanks on steel legs next to the lift house.
function Crowns.tanks(k,t,s)
    local x,z = middle(t.plan)
    local y = t.high
    block(k,Plan.rect(t.w*0.36,t.d*0.46,x-t.w*0.2,z),y,y+5.2,s.wall,felt)
    for i=-1,1,2 do
        local u,v = x+t.w*0.2,z+i*t.d*0.2
        for side=-1,1,2 do
            for other=-1,1,2 do k:box(u+side*1.1,y+1.5,v+other*1.1,0.24,3,0.24,steel) end
        end
        k:tube(u,y+3,v,u,y+7,v,1.9,1.9,12,timber)
        k:tube(u,y+7,v,u,y+8.5,v,2.1,0,12,zinc)
    end
end

return Crowns
