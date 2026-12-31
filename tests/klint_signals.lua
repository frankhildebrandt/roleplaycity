local Signals = require("games.linden.klint.signals")
local Street = require("games.linden.klint.streets")
local Stop = require("games.linden.klint.lanes.stop")
local Guide = require("games.linden.klint.expressway.guide")
local Feeds = require("games.linden.klint.expressway.feeds")
local Plan = require("games.linden.klint.plan")
local Width = require("games.linden.klint.expressway.width")
local Deck = require("games.linden.klint.expressway.deck")
local Profile = require("games.linden.klint.lanes.profile")
local abs = math.abs

-- Both directions share a phase. Check the changeovers as well as steady colours.
local function cycle(heads)
    local red,amber,green = 0,0,0
    for step=0,95 do
        local t = step/2
        local a,b = Signals.phase(heads[1],t),Signals.phase(heads[2],t)
        assert(a==Signals.phase(heads[3],t) and b==Signals.phase(heads[4],t))
        assert(a=="red" or b=="red")
        if a=="red" and b=="red" then red=red+1 end
        if a=="green" then green=green+1 end
        if a=="amber" then amber=amber+1 end
        if a=="green" and Signals.phase(heads[1],t-0.5)=="red" then
            assert(Signals.phase(heads[2],t-1)=="red" and Signals.phase(heads[2],t-1.5)=="amber")
        end
    end
    assert(red==4 and amber==6 and green==40)
end

local function label(module,cell)
    local text = {}
    local font = {width=function(_,name) return #name end}
    function font:sign(name,x,y,z,size,yaw)
        text[#text+1] = {name=name,x=x,z=z,yaw=yaw}
    end
    module.label({bold=font},cell)
    return text
end

-- From the middle of the incoming lane the lit lens must be on the far side, directly ahead.
local function approach(world,cell,x,z,head)
    local c,s = head.c,head.s
    assert(head.x==cell.lamp.x and head.z==cell.lamp.z and world:height(head.x,head.z)>0.1)
    local eye = {x=x+4*c+18*s,y=1.5,z=z-4*s+18*c}
    assert(world:height(eye.x,eye.z)<0.06)
    local meshes = {red=5.69,amber=5.31,green=4.93}
    local seen = 0
    local function draw(_,mesh,u,y,v,yaw)
        if yaw~=head.yaw or abs(u-x)>9 or abs(v-z)>9 then return end
        assert(abs((u-eye.x)*c-(v-eye.z)*s)<0.01 and (u-x)*s+(v-z)*c < -6)
        assert(mesh==y and mesh==meshes[Signals.phase(head,0)])
        seen = seen+1
    end
    Signals.lenses(meshes,{draw=draw},eye,0)
    assert(seen==1)
    local text = label(Street,cell)
    if s==0 then
        assert(#text==1 and text[1].yaw==head.yaw and text[1].name==head.street)
    else
        assert(#text==0)
    end
end

local function ramp(sign)
    for _,path in ipairs(Feeds.paths) do
        local a,b = path[#path-1],path[#path]
        local rail = Width.rail+Width.flare(a.y)
        if b.y==0 and (sign.x-a.x)^2+(sign.z-a.z)^2<rail^2+0.01 then
            local c,s = math.cos(sign.yaw),math.sin(sign.yaw)
            assert((b.x-a.x)*s+(b.z-a.z)*c>1.99)
            assert(abs((sign.x-a.x)*c-(sign.z-a.z)*s-rail)<0.001)
            return
        end
    end
    error("Do not enter sign outside an off-ramp")
end

-- The gantry crosses both carriageways. Its supports must leave all four lanes clear.
local function gantry(world,cell)
    local p = cell.guide
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local function blocked(u,h)
        local function point(v)
            return {x=p.x+c*u+s*v,y=p.y+h,z=p.z-s*u+c*v}
        end
        return world:trace(point(2),point(-2))<1
    end
    for side=-1,1,2 do
        assert(blocked(side*Deck.rail,3),"Missing shoulder support")
        for _,u in ipairs({2,7}) do
            assert(not blocked(side*u,5) and blocked(side*u,6.8),"Gantry clearance")
        end
    end
    local text = label(Guide,cell)
    assert(#text==2 and text[1].yaw==p.yaw and text[2].yaw==p.yaw)
    assert(text[1].name~=text[2].name and p.rows[1][2]==0 and p.rows[2][2]==1)
end

return function(world)
    local crossings,stops,exits,count,allWay = {},0,0,0,0
    local bridges,west = 0,false
    local b = Plan.bounds
    world.grid:visit(b.left,b.top,b.right,b.bottom,function(cell)
        if cell.guide then
            gantry(world,cell)
            bridges = bridges+1
            local p = cell.guide
            if p.x< -76 and p.z>12100 and math.sin(p.yaw)<0 then
                assert(p.rows[2][1]=="Ironhook")
                west = true
            end
        end
        for _,p in ipairs(cell.lanes or {}) do
            if p.stop then
                local text = label(Stop,p)
                assert(text[1].name=="STOP" and text[2].name=="ALL WAY")
                allWay = allWay+1
            end
        end
        if cell.noEntry then
            ramp(cell.noEntry)
            local text = label(Guide,cell)
            assert(text[1].name=="DO NOT" and text[2].name=="ENTER" and text[1].yaw==cell.noEntry.yaw)
            exits = exits+1
        end
        if not cell.signal and not cell.stopSign then return end
        local x,z = cell.x+24*cell.sx,cell.z+24*cell.sz
        local p = cell.stopSign
        if p then
            local text = label(Street,cell)
            assert(not cell.signal and #text==1 and text[1].name=="STOP")
            local c,s = math.cos(text[1].yaw),math.sin(text[1].yaw)
            assert(abs((p.x-x)*s+(p.z-z)*c-Profile.stop)<0.01 and (p.x-x)*c-(p.z-z)*s>Profile.road)
            assert(world:height(p.x,p.z)>0.1 and world:blocked(p.x,p.z,0.32))
            stops = stops+1
        else
            local heads = crossings[x+z*2048] or {}
            local head = cell.signal
            approach(world,cell,x,z,head)
            heads[1+math.floor(head.yaw*2/math.pi+0.5)] = head
            crossings[x+z*2048] = heads
        end
    end)
    for _,heads in pairs(crossings) do
        assert(#heads==4)
        cycle(heads)
        count = count+1
    end
    assert(count==28 and stops==8 and exits==6 and allWay==5)
    assert(bridges==9 and west)
    print(("Klint · %d signalized junctions, %d park stops, %d signed exits, %d gantries"):format(count,stops,exits,bridges))
end
