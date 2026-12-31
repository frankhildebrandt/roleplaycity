local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
local Scenery = require("games.linden.scenery")
local Frame = require("games.linden.scenery.city.frame")
local Lamps = require("games.linden.placements.lamps")
local M = require("games.linden.scenery.materials")
local Glass = require("games.linden.klint.breakers.glazing")
local abs,max,min = math.abs,math.max,math.min

-- Read the two reserved chroma offsets as windows.vs does, independently of the visible tone.
local function coating(color)
    assert(color and color-color%0x1000000==M.pane,"Missing clear glass")
    local r,g,b = math.floor(color/65536)%256,math.floor(color/256)%256,color%256
    assert(r-b==2*(b-g) and (b-g==1 or b-g==2),"Unclassified pane in a glass pavilion")
    return b-g
end

-- Both chroma offsets must fit in their bytes without changing the material or the original tone.
local function checkTones(make,kind,low,high)
    for tone=0,255,0.5 do
        local ok,color = pcall(make,tone)
        assert(ok==(tone>=low and tone<=high and tone%1==0),tone)
        if ok then assert(coating(color)==kind and color%256==tone) end
    end
end

checkTones(Glass.screen,1,1,253)
checkTones(Glass.solar,2,2,251)

-- Estimate the unoccluded daylight at one point before volume filtering.
-- Face all openings towards the sample, including those behind another building.
local function daylight(p,x,y,z)
    local depth,across = abs(x-p.x),abs(z-p.z)
    if p.w>p.d then depth,across = across,depth end
    across = max(0,across-max(p.w,p.d)/2)
    local rise = max(0,abs(y-p.y)-p.h/2)
    local far = math.sqrt(depth^2+across^2+rise^2)
    local reach = min(13,2.5*p.h)
    if depth<=0.05 or far>=reach or rise>=0.75 then return 0 end
    local area = max(p.w,p.d)*p.h
    local fade,t = 1-(far/reach)^2,rise/0.75
    local direct = area*depth/(far*(3.1416*far^2+area))*fade^2
    return 0.22*(direct+0.45*area/(area+40)*fade)*(1-t*t*(3-2*t))
end

-- Include the fireplace in the actual day and night lists, without counting neighbours.
local function checkLamps(site,tiles,fixtures)
    for _,power in ipairs({0,1}) do
        local renderer,seen,count = {},{},0
        function renderer:light(x,y,z,r,color,gain)
            if not site.inside(x,z) then return end
            local key = ("%.3f %.3f %.3f"):format(x,y,z)
            assert(not seen[key],"Duplicate light at "..key)
            seen[key],count = true,count+1
            local r8,g8,b8 = math.floor(color/65536)%256,math.floor(color/256)%256,color%256
            assert(r8>g8 and g8>b8 and r<=5.35 and gain>0 and gain<0.6)
        end
        Scenery.lights(renderer,tiles,{lamps=power})
        Lamps.flicker(renderer,0)
        assert(count==fixtures)
    end
end

local function ignore() end

-- Stand on the final tread. Only the exposed stair enclosure should light this landing.
local function checkExit(site,openings)
    local floor = #site.levels
    local u,v = site.centre-site.width/2,(site.front or site.first)-0.14
    local roof = site.floor(floor)
    assert(site.height(floor,site.point(u,v))==roof)
    local sum = 0
    for _,p in ipairs(openings) do
        if p.y>roof then
            assert(min(p.w,p.d)==Glass.thickness and p.h>2,"Incorrect roof glazing")
            sum = sum+daylight(p,u,roof+1.65,v)
        end
    end
    assert(sum>0.20 and sum<0.40,"Roof exit daylight")
    return sum
end

-- Use the built geometry and registered sliding doors at the same local positions as the furnishings.
local function check(name,fixtures,expected,samples)
    local prefix = "games.linden.klint.breakers."..name
    local site = require(prefix..".site")
    local openings,tiles,joints = {},{},{}
    local mesh = {tube=ignore,triangle=ignore}
    function mesh:box(x,y,z,w,h,d,color)
        local material = color-color%0x1000000
        if material==M.concrete then
            local u,v = site.localPoint(x,z)
            for _,sample in ipairs(samples) do
                local _,n,a,b = unpack(sample)
                if abs(a-u)<w/2 and abs(b-v)<d/2 and abs(site.floor(n)-y-h/2)<0.0001 then sample.stone = true end
            end
        end
        if material~=M.pane or coating(color)==1 then return end
        assert(min(w,d)<0.05,"Both faces of a thick pane would light the room")
        local u,v = site.localPoint(x,z)
        openings[#openings+1] = {x=u,y=y,z=v,w=w,h=h,d=d}
    end
    function mesh:joint(x,y,z,w,d,darkness)
        assert(min(w,d)>0 and min(w,d)<0.01 and darkness>0 and darkness<0.5)
        local floor = math.floor((y-site.floor(0))/(site.floor(1)-site.floor(0))+0.5)
        assert(abs(y-site.floor(floor)-0.002)<0.0001)
        joints[floor] = (joints[floor] or 0)+1
    end
    local b = {x=site.x,y=site.base,z=site.z,yaw=site.yaw}
    require(prefix).draw(Frame.new(mesh,{x=0,z=0},b,1))
    world.grid:visit(site.x-48,site.z-48,site.x+48,site.z+48,function(cell)
        tiles[#tiles+1] = {cell=cell}
        for _,d in ipairs(cell.doors) do
            if d.style=="steel" and site.inside(d.x,d.z) then
                assert(coating(d.tint)==(d.floor==0 and 1 or 2))
                local leaf = d.leaves[1].box
                mesh:box(leaf.x,leaf.y+leaf.h/2,leaf.z,leaf.w,leaf.h,0.012,d.tint)
            end
        end
    end)

    assert(#openings==expected,name.." daylight openings")
    checkLamps(site,tiles,fixtures)
    print(("%s roof exit: open sky %.3f"):format(name,checkExit(site,openings)))
    for _,sample in ipairs(samples) do
        local room,n,u,v = unpack(sample)
        local sum = 0
        for _,p in ipairs(openings) do sum = sum+daylight(p,u,site.floor(n)+1,v) end
        assert(sample.stone and joints[n] and joints[n]>10,room.." floor")
        assert(sum>0.02 and sum<0.55,room.." daylight")
        print(("%s %s: %d openings, %d lamps, %d joints, open sky %.3f"):format(
            name,room,#openings,fixtures,joints[n],sum))
    end
end

check("flint",28,17,{{"dining",0,-4.75,2.88},{"kitchen",0,-6,-3},{"gallery",1,0,0}})
check("crown",29,21,{{"studio",2,-1,-2.36}})
