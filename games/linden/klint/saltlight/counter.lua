local Site = require("games.linden.klint.saltlight.site")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
-- The long bar of the northern wing. Guests stand on its seaward side, the bartender in the aisle behind it.
local Counter = {u=4.2,v1=-17.5,v2=-8.5,half=0.36,top=1.066}
local floor = Site.levels.deck
local tints = {0x7c9a74,0xc88d4c,0x9fc0bd,0x6b2f2b,0xd9c89a,0x35566a}

local function body(k)
    local c,y = Counter,floor+Counter.top
    local v,length = (c.v1+c.v2)/2,c.v2-c.v1
    k:box(c.u,floor+0.5,v,2*c.half-0.1,1,length-0.1,F.night)
    k:bevel(c.u,y-0.033,v,2*c.half,0.066,length,F.stone,0.03,0.012)
    k:box(c.u+c.half-0.02,y-0.09,v,0.03,0.04,length-0.06,F.brass)
    if k.detail>1 then return end
    k:box(c.u+c.half-0.045,floor+0.09,v,0.02,0.03,length-0.2,F.glow)
    local n = k.detail==0 and 60 or 20
    for i=0,n-1 do
        k:box(c.u+c.half-0.04,floor+0.52,c.v1+0.12+(length-0.24)*(i+0.5)/n,0.05,0.8,(length-0.24)/n*0.62,F.timber)
    end
    k:rod(c.u+c.half+0.14,floor+0.2,c.v1+0.2,c.u+c.half+0.14,floor+0.2,c.v2-0.2,0.022,F.brass,8)
end

-- Bottles stand in lit niches. Their order repeats only after several metres.
local function shelves(k)
    local v,length = (Counter.v1+Counter.v2)/2,Counter.v2-Counter.v1
    k:box(0.58,floor+0.45,v,0.52,0.9,length,F.dark)
    k:box(0.58,floor+0.92,v,0.56,0.04,length+0.04,F.stone)
    k:box(0.36,floor+1.9,v,0.06,1.9,length,F.night)
    for level=0,2 do
        local y = floor+1.34+level*0.5
        k:box(0.52,y,v,0.3,0.03,length-0.1,F.wood)
        k:box(0.4,y+0.03,v,0.02,0.02,length-0.2,F.glow)
        local n = k.detail==0 and 42 or 0
        for i=0,n-1 do
            if (i*7+level*3)%11~=0 then
                local z = Counter.v1+0.25+(length-0.5)*i/(n-1)
                local tall = 0.2+0.05*((i*5+level)%3)
                k:post(0.54,y+0.015,z,0.036,tall,tints[(i*i+level)%#tints+1],0.034,6)
                k:post(0.54,y+0.015+tall,z,0.013,0.08,F.brass,nil,4)
            end
        end
    end
end

local function glasses(k)
    local y = floor+Counter.top
    for i,v in ipairs({-16.8,-15.2,-11.3,-9.6}) do
        k:box(4.02,y+0.01,v,0.28,0.02,0.44,F.timber)
        for j=0,7 do k:post(3.93+j%2*0.11,y+0.02,v-0.17+math.floor(j/2)*0.11,0.03,0.12+i%2*0.03,M.pane+0xe2ecea,0.037,8) end
    end
end

-- Pendants hang low above the counter.
local function pendants(b)
    for i=0,4 do
        local v = Counter.v1+0.9+i*1.8
        b:draw(Counter.u,v,1,function(k)
            k:rod(Counter.u,Site.hall.ceiling,v,Counter.u,floor+2.35,v,0.008,F.iron,4)
            k:post(Counter.u,floor+2.1,v,0.17,0.26,F.brass,0.05,k.detail==0 and 14 or 7)
            k:post(Counter.u,floor+2.085,v,0.13,0.02,F.glow,0.13,10)
        end)
        if i%2==0 then b:light(Counter.u,floor+1.95,v,4.6,F.warm,0.95,true) end
    end
end

function Counter.build(b)
    local c,v = Counter,(Counter.v1+Counter.v2)/2
    b:draw(c.u,v,2,body)
    b:draw(0.5,v,1,shelves)
    b:draw(c.u,v,0,glasses)
    b:solid(c.u-c.half,c.u+c.half,c.v1,c.v2,floor,floor+c.top)
    b:solid(0.3,0.86,c.v1,c.v2,floor,floor+2.9)
    pendants(b)
end

return Counter
