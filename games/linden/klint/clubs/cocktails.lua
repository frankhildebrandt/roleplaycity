local M = require("games.linden.scenery.materials")
local clear,lip = M.pane+0xf4faf8,M.lacquer+0xdfe8e4
local nickel,brass = M.lacquer+0xa9adab,M.lacquer+0xc59b5d
local felt,rubber = M.wear+0x1d2f2c,M.wear+0x1b1b1f
local tau = 2*math.pi

-- One closed line of {radius, height}: up the outside of foot, stem and bowl, over the lip and down the inside.
local outside = {{0.0365,0.0004},{0.0365,0.0014},{0.03,0.0026},{0.016,0.0044},{0.007,0.0085},{0.0042,0.016},
    {0.0035,0.04},{0.0035,0.076},{0.0046,0.092},{0.009,0.0995},{0.022,0.1055},{0.04,0.1155},{0.055,0.131},
    {0.0635,0.148},{0.0675,0.166}}
local inside = {{0.0665,0.166},{0.0624,0.148},{0.0539,0.1318},{0.0389,0.1167},{0.0214,0.1069},{0,0.1042}}

-- Turn a profile around the upright axis. Rising lines face outwards, falling ones face the axis.
local function lathe(k,color,profile,sides)
    local start = k.g.smooth and k.g:triangles()
    for i=1,sides do
        local a,b = (i-1)*tau/sides,i%sides*tau/sides
        local c,s,u,v = math.cos(a),math.sin(a),math.cos(b),math.sin(b)
        for j=2,#profile do
            local r,y = unpack(profile[j-1])
            local q,h = unpack(profile[j])
            if q>0 then k:tri(r*c,y,r*s,q*c,h,q*s,q*u,h,q*v,color) end
            if r>0 then k:tri(r*c,y,r*s,q*u,h,q*v,r*u,y,r*v,color) end
        end
    end
    if start then k.g:smooth(50,start) end
end

-- The drink follows the bowl half a millimetre inside the glass and climbs a little where it meets the wall.
local function pour(k,body,top,level)
    local side,edge = {},nil
    for i=#inside,2,-1 do
        local low,high = inside[i],inside[i-1]
        side[#side+1] = {math.max(0,low[1]-0.0005),low[2]+0.0004}
        if high[2]>=level then
            local t = (level-low[2])/(high[2]-low[2])
            edge = low[1]+(high[1]-low[1])*t-0.0005
            break
        end
    end
    side[#side+1] = {edge,level}
    lathe(k,body,side,24)
    lathe(k,top,{{edge,level},{edge-0.0025,level-0.0008},{0,level-0.0008}},24)
end

-- Fine bright beads mark the lip, the foot and the core of the stem, where real crystal gathers the light.
local function coupe(k,drink)
    k:post(0,0,0,0.05,0.003,felt,0.049,24)
    k = k:at(0,0.003,0)
    k:post(0,0.006,0,0.0012,0.09,lip,nil,6)
    pour(k,M.lacquer+drink.body,M.lacquer+drink.top,drink.level)
    lathe(k,clear,inside,24)
    lathe(k,clear,outside,24)
    lathe(k,lip,{{0.0675,0.166},{0.067,0.1666},{0.0665,0.166}},24)
    lathe(k,lip,{{0.0365,0.0004},{0.0368,0.0009},{0.0365,0.0014}},24)
    drink.garnish(k,drink.level)
end

-- A peel winds from the drink to the lip. The lowest points of its first and last turn lie on them.
-- The pale pith shows on the inside of each turn.
local function twist(k,level)
    local start = k.g.smooth and k.g:triangles()
    local peel,pith = M.wear+0xe0a92e,M.wear+0xf0e2b8
    local n,r = 32,0.006
    local x,y,run = 0.012,level+0.0055,0.053
    local rise = 0.1724-y
    local length = math.sqrt(rise^2+run^2)
    local ax,ay = run/length,rise/length
    -- Two points across the strip, "inset" metres below the skin.
    local function across(i,inset)
        local t,a = i/n,(0.5+i*2.03/n)*tau
        local out,side = (r-inset)*math.cos(a),(r-inset)*math.sin(a)
        local u,v = x+run*t-ay*out,y+rise*t+ax*out
        local w = 0.0052*math.sin(math.pi*(0.16+0.68*t))
        return u-ax*w,v-ay*w,side,u+ax*w,v+ay*w,side
    end
    local function strip(i,inset,color,outer)
        local a,b,c,d,e,f = across(i-1,inset)
        local p,q,s,u,v,w = across(i,inset)
        if outer then a,b,c,d,e,f,p,q,s,u,v,w = d,e,f,a,b,c,u,v,w,p,q,s end
        k:tri(a,b,c,d,e,f,u,v,w,color)
        k:tri(a,b,c,u,v,w,p,q,s,color)
    end
    for i=1,n do
        strip(i,0,peel,true)
        strip(i,0.0007,pith,false)
    end
    if start then k.g:smooth(60,start) end
end

-- The pick bridges the bowl. Both ends lie on the lip and the cherries hang clear of the drink.
local function cherries(k)
    k:rod(-0.0535,0.1676,-0.0415,0.0535,0.1676,0.0415,0.0009,brass,6)
    k:oval(-0.0535,0.1676,-0.0415,0.0021,0.0021,0.0021,8,brass)
    for i=0,1 do k:oval(0.004+i*0.0142,0.1674,0.0031+i*0.011,0.0086,0.0082,0.0086,14,M.lacquer+0x6d1322) end
end

-- A dried slice floats on the foam beside three drops of bitters.
local function slice(k,level)
    local s = k:at(-0.016,level-0.0012,0.008,17)
    lathe(s,M.wear+0xb8662a,{{0.0205,0},{0.021,0.0012},{0.0205,0.0024},{0.0188,0.0025}},20)
    lathe(s,M.wear+0xe9c98f,{{0.0188,0.0025},{0,0.0025}},20)
    for i=1,8 do
        local a = i*tau/8
        local c,d,u,v = math.cos(a+0.08),math.sin(a+0.08),math.cos(a+0.7),math.sin(a+0.7)
        s:tri(0.0025*math.cos(a+0.39),0.0027,0.0025*math.sin(a+0.39),
            0.0172*u,0.0027,0.0172*v,0.0172*c,0.0027,0.0172*d,M.wear+0xcf7d2c)
    end
    for i=0,2 do k:oval(0.021+i*0.009,level-0.0006,-0.022+i*0.0135,0.0028-i*0.0005,0.0004,0.0024-i*0.0004,8,
        M.lacquer+0x6b2a1b) end
end

local drinks = {
    {x=-1.41,z=0.205,turn=-24,level=0.1505,body=0xd9a45a,top=0xf0dfba,garnish=slice},
    {x=0,z=0.18,turn=12,level=0.1465,body=0x9f3322,top=0xb9452c,garnish=cherries},
    {x=1.36,z=0.165,turn=-148,level=0.1395,body=0xc39a48,top=0xe4cd92,garnish=twist},
}

-- Shaker and jigger wait on the rubber mat to the left of the bartender.
local function tools(k)
    k:bevel(0.785,0.002,-0.14,0.35,0.004,0.19,rubber,0.014,0.001,true)
    local s = k:at(0.69,0.004,-0.14)
    lathe(s,nickel,{{0.041,0},{0.0435,0.003},{0.0475,0.05},{0.054,0.115},{0.0595,0.16},{0.061,0.181}},24)
    lathe(s,brass,{{0.061,0.181},{0.0624,0.1825},{0.0624,0.1885},{0.061,0.19}},24)
    lathe(s,nickel,{{0.061,0.19},{0.0585,0.205},{0.049,0.222},{0.036,0.234},{0.0305,0.239}},24)
    lathe(s,brass,{{0.0305,0.239},{0.0315,0.241},{0.0305,0.266},{0.0265,0.275},{0.015,0.2795},{0,0.2805}},24)
    lathe(k:at(0.885,0.004,-0.105),brass,{{0.0205,0},{0.0212,0.001},{0.0075,0.047},{0.0075,0.05},{0.0236,0.103},
        {0.0226,0.103},{0.0066,0.0525},{0,0.0515}},20)
end

-- Lemons for the next peel lie in a shallow brass bowl.
local function citrus(k)
    lathe(k,brass,{{0.034,0},{0.035,0.003},{0.032,0.007},{0.058,0.019},{0.082,0.041},{0.088,0.056},
        {0.0868,0.0562},{0.0806,0.042},{0.057,0.0206},{0,0.0145}},28)
    for i=0,2 do
        local a = 0.4+i*tau/3
        local x,z = 0.037*math.cos(a),0.037*math.sin(a)
        k:oval(x,0.0485,z,0.0285,0.0265,0.0275,14,M.wear+0xe3b92f)
        k:oval(x+0.027*math.cos(a+1.2),0.0505,z+0.027*math.sin(a+1.2),0.0065,0.0055,0.0065,8,M.wear+0xd3a628)
    end
end

-- Everything keeps out of the space where the bartender smooths the napkin and offers the drink.
return function(k)
    for _,drink in ipairs(drinks) do coupe(k:at(drink.x,0,drink.z,drink.turn),drink) end
    tools(k)
    citrus(k:at(-0.83,0,-0.13))
end
