local Site = require("games.linden.klint.hospital.site")
local Ceiling = require("games.linden.klint.fitout.ceiling")
local vinyl,lining,sill = 0x9ba59c,0xe2e1d6,0x9f7657
local shades = {0xd9d5c4,0xd0d3c8,0xdcd6cb}

-- The floor around both stairwells in rectangles that never cross an opening.
local function bays(visit)
    local start,back = Site.start,Site.back
    visit(0,0,48,start)
    visit(0,back,48,45)
    local left = 0
    for _,x in ipairs(Site.cores) do
        visit(left,start,x-Site.width,back)
        left = x+Site.width
    end
    visit(left,start,48,back)
end

local function fixtures(b,y)
    for _,x in ipairs({5,15,23,31.5,42.5}) do
        b:part(Ceiling.diffuser,x+2.1,y,8.2)
        b:part(Ceiling.sprinkler,x-1.6,y,2.9)
        b:part(Ceiling.diffuser,x-2.1,y,37.6)
        b:part(Ceiling.sprinkler,x+1.6,y,42.2)
    end
    for _,x in ipairs({9,19,29,39}) do
        b:part(Ceiling.detector,x,y,11.5)
        b:part(Ceiling.speaker,x-1.1,y,26.4)
        b:part(Ceiling.diffuser,x,y,29)
        b:part(Ceiling.sprinkler,x+1.4,y,33.2)
    end
    for _,x in ipairs({5,43}) do
        for _,z in ipairs({14.2,20.2,26.2}) do b:part(Ceiling.diffuser,x,y,z) end
    end
end

-- Board the concrete below and above the glass. Roller shades hang between the piers, each at the height someone left it.
-- The surgical storey keeps its north side covered.
local function windows(b,side,line,length,dir)
    local low = b.floor==0 and 0.34 or 0.93
    local function strip(u,y,w,h,depth,at,color)
        if side then b:box(line+dir*at,y,u,depth,h,w,color) else b:box(u,y,line+dir*at,w,h,depth,color) end
    end
    strip(length/2,low/2,length,low,0.04,0.19,lining)
    strip(length/2,3.81,length,0.28,0.04,0.2,lining)
    strip(length/2,0.07,length,0.14,0.05,0.2,0x125359)
    strip(length/2,low+0.02,length,0.04,0.11,0.215,sill)
    local surgery = b.floor==1 and not side and line==0
    local n = math.ceil(length/3)
    local pitch = length/n
    for i=1,n do
        local seed = (i*7+b.floor*5+(side and 3 or 0)+line)%9
        local drop = surgery and 2.34 or b.floor==0 and 0.3+seed%3*0.16 or 0.42+seed*0.17
        local u = pitch*(i-0.5)
        strip(u,3.45-drop/2,pitch-0.44,drop,0.008,0.1,shades[seed%3+1])
        strip(u,3.45-drop,pitch-0.44,0.022,0.018,0.1,0x8d8f88)
    end
end

return function(b)
    local top = b.floor==Site.top
    local y = 3.93
    bays(function(a,c,d,e)
        b:box((a+d)/2,0.0025,(c+e)/2,d-a,0.003,e-c,vinyl)
        if not top then Ceiling.grid(b,a,c,d,e,y) end
    end)
    if top then Ceiling.grid(b,0,0,48,45,y) end
    fixtures(b,y)
    windows(b,false,0,48,1)
    windows(b,false,45,48,-1)
    windows(b,true,0,45,1)
    windows(b,true,48,45,-1)
end
