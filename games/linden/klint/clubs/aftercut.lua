-- Aftercut's dance floor and working booth, measured from the Civic Avenue entrance.
local M = require("games.linden.scenery.materials")
local Live = require("games.linden.scenery.traces.models.live")
local Paint = require("games.linden.scenery.traces.paint")
local mixer = require("games.linden.klint.clubs.mixer")
local sleeves = require("games.linden.klint.clubs.sleeves")
local plinth = require("games.linden.klint.clubs.plinth")
local Trim = require("games.linden.klint.clubs.trim")
local Aftercut = {}
local steel,black = M.iron+0x666878,M.iron+0x191922
local violet = 0x9656ff
-- Meter level, tape colour and angle. The boots and replacement fader caps match the tape.
local rust,teal = 0xad594d,0x589289
local strips = {cue=1,{3,rust,6},{1},{4},{0},{2,teal,-3}}
local stacks = {-7.3,-12.7}
local benches = {{-6.39,-10.48,90},{-6.39,-12.58,90},{-4.25,-17.4,0},{4.25,-17.4,0}}
-- The rollers on the flight case stop just above its origin.
local caseY = 0.01-0.00274
local lid = caseY+0.796

-- Leave a working aisle behind the counter, open at both ends.
local function bar(site)
    local Shelves = require("games.linden.klint.clubs.shelves")
    site:row("kneipe_tresen",{x=-4.6,z=-3,count=3,dz=-1.8,yaw=90,lift=0.01})
    site:row("kneipe_barhocker",{x=-3.65,z=-3,count=4,dz=-1.2,yaw=-90,lift=0.01})
    site:place("kneipe_zapfanlage",{x=-4.78,z=-4.8,yaw=90,lift=1.066})
    -- Three at the serving end and a pair beside the taps, clear of Tess's left hand.
    for _,p in ipairs({{-4.84,-2.84,8},{-4.83,-2.97,-20},{-4.72,-2.92,16},{-4.85,-5.36,7},{-4.74,-5.41,-33}}) do
        site:place("kneipe_wasserglas",{x=p[1],z=p[2],lift=1.066,yaw=p[3]})
    end
    site:place("kneipe_pils",{x=-4.29,z=-3,lift=0.82})
    site:place("kneipe_knabberschale",{x=-4.31,z=-6.51,lift=0.82})
    for i,z in ipairs({-3.9,-5.7}) do
        Shelves.fill(site,-6.62,z,Shelves.aftercut[i])
    end
end

function Aftercut.furnish(site)
    bar(site)
    site:row("polizei_schliessfach",{x=6.57,z=-1.52,count=5,dz=-0.61,lift=0.01,yaw=-90})
    site:place("speicher_case",{x=4.5,z=-2.8,lift=caseY,yaw=-90})
    site:place("speicher_laptop",{x=4.58,z=-2.56,lift=lid,yaw=90})
    site:row("moewenhof_plattenspieler",{x=4.87,z=-10.64,count=2,dz=1.28,lift=1.02,yaw=90})
    site:place("speicher_laptop",{x=4.88,z=-8.77,lift=1.02,yaw=105})
    site:place("ton_rack",{x=6.45,z=-12.8,lift=0.01,yaw=-90})
    site:place("speicher_diffusor",{x=7,z=-10,lift=1.82,yaw=-90})
    site:row("speicher_absorber",{x=-7,z=-9.28,count=4,dz=-1.5,lift=1.22,yaw=90})
    for _,seat in ipairs(benches) do
        site:place("kneipe_polsterbank",{x=seat[1],z=seat[2],lift=0.01,yaw=seat[3]})
    end
    for s=-1,1,2 do
        site:place("speicher_traverse",{z=-10+s*2.45,lift=3.75,yaw=s>0 and 180 or 0})
        site:place("speicher_platten",{x=s*4.25,z=-18,lift=1.57})
        site:place("speicher_case",{x=s*4.52,z=-16.08,lift=caseY})
        site:place("kneipe_kaigold",{x=s*4.76,z=-16.16,lift=lid})
        site:place("kneipe_wasserglas",{x=s*4.49,z=-16.13,lift=lid})
    end
end

function Aftercut.solids(solid)
    solid(4.8,-10,0.98,3.54,1.01,0.01)
    for _,z in ipairs(stacks) do solid(4.2,z,0.82,0.92,2.36,0.01) end
end

-- Each half of the split record is a flush inlay. The grooves share their edges.
local function record(k,glow)
    local bands = {{0.13,black},{0.82,M.backlit+0x7759a2},{0.87,glow},{2.63,M.wear+0x242539},
                   {2.68,0x646081},{2.94,black},{3,glow}}
    local n = k.detail==0 and 24 or 12
    local u,v = 0,1
    for i=1,n do
        local a = math.pi*i/n
        local x,z = math.sin(a),math.cos(a)
        local r = 0
        for _,band in ipairs(bands) do
            local t,color = unpack(band)
            k:tri(u*r,0,v*r, u*t,0,v*t, x*t,0,z*t, color)
            if r>0 then k:tri(u*r,0,v*r, x*t,0,z*t, x*r,0,z*r, color) end
            r = t
        end
        u,v = x,z
    end
end

-- Two bass cabinets and a horn, with bare metal showing at the lifting corners.
local function speaker(k,glow)
    for i=0,1 do
        local y = 0.45+i*0.9
        k:bevel(0,y,0,0.92,0.9,0.78,M.wear+0x1e1d29,0.032,0.024,true)
        local n = k.detail==0 and 24 or 12
        k:tube(0,y,0.389,0,y,0.409,0.366,0.354,n,black)
        k:rod(0,y,0.407,0,y,0.414,0.318,M.wear+0x363545,n)
        k:oval(0,y,0.415,0.124,0.124,0.036,n/2,black)
        if k.detail==0 then
            k:loop(0,y,0.421,0.314,0.314,0.026,M.wear+0x211f2a,true,n)
            for s=-1,1,2 do
                k:bevel(s*0.414,y-0.401,0.384,0.084,0.088,0.04,steel,0.011)
                k:rod(s*0.414,y-0.401,0.404,s*0.414,y-0.401,0.409,0.011,black,6)
                k:box(s*0.46,y,0,0.014,0.11,0.24,0x090914)
                k:rod(s*0.469,y,-0.12,s*0.469,y,0.12,0.018,steel,8)
            end
        end
    end
    k:bevel(0,2.08,0,0.87,0.56,0.7,black,0.033,0.024,true)
    k:bevel(0,2.11,0.351,0.68,0.23,0.041,M.wear+0x080910,0.016)
    k:box(0.31,1.88,0.357,0.08,0.018,0.017,glow)
end

-- The jack plates sit against the back panels. The rubber boots taper into the leads.
local function plug(k,x,y,z,color)
    k:box(x,y,z+0.003,0.026,0.026,0.006,steel)
    k:tube(x,y,z+0.006,x,y,z+0.041,0.01,0.005,6,color)
    return x,y,z+0.041
end

-- Each lead leaves both boots straight and sags onto the worktop. Leave more slack on the laptop side.
local function lead(k,s,slack,color)
    local ax,ay,az = plug(k,s*0.198,0.048,0.163,color)
    local bx,by,bz = plug(k,s*0.534,0.038,0.1205,color)
    local x,y,z = ax,ay,az
    for i=1,8 do
        local a = i*math.pi/8
        local t = (1-math.cos(a))/2
        local u = ax+(bx-ax)*t
        local v = 0.005+(ay+(by-ay)*t-0.005)*(1-2*t)^4
        local w = az+(bz-az)*t+slack*math.sin(a)
        k:rod(x,y,z,u,v,w,0.005,0x171820,4)
        x,y,z = u,v,w
    end
end

local function booth(k,brand,glow)
    k:bevel(0,0.47,0,3.48,0.92,0.9,M.wear+brand.color,0.04,0.024,true)
    k:bevel(0,0.975,0,3.54,0.09,0.98,steel,0.044,0.013,true)
    k:box(0,0.87,0.451,3.39,0.024,0.016,glow)
    mixer(k:at(0,1.02,-0.05),0.55,black,M.lacquer+0xc0c6d3,glow,strips)
    if k.detail>0 then return end
    local top = k:at(0,1.02,0)
    sleeves(top:at(-1.32,0,0))
    lead(top,-1,0.171,rust)
    lead(top,1,0.229,teal)
    Paint.stroke(top,0.001,0.004,0x464858,{-1.48,0.203,-1.42,0.219,-1.37,0.222})
    Paint.sheet(top,-1.43,0.001,0.225,0.051,0.003,0x898893,-13)
    Paint.face(k,-1.43,0.997,0.491,0.119,0.006,0x43424e,3)
    Paint.face(k,-1.39,0.989,0.491,0.046,0.003,0x8e8d92,6)
    Paint.face(k,0.61,1.001,0.491,0.083,0.004,0x464651,-2)
end

function Aftercut.draw(k,p)
    local glow = 0x01000000+p.brand.ink
    Trim.power(k,stacks)
    for _,seat in ipairs(benches) do plinth(k,unpack(seat)) end
    booth(k:at(4.8,0,-10,-90),p.brand,glow)
    for _,z in ipairs(stacks) do speaker(k:at(4.2,0.01,z,-90),glow) end
    for s=-1,1,2 do
        record(k:at(s*0.27,0.015,-10+s*0.45,s<0 and 180 or 0),s<0 and glow or 0x01000000+violet)
        k:box(s*4.25,2.85,-17.94,2.62,0.047,0.12,0x01000000+violet)
        k:rod(-4.72,2.8,-4.8+s*1.95,-4.72,3.75,-4.8+s*1.95,0.014,steel)
    end
    k:bevel(-4.72,2.75,-4.8,0.25,0.13,4.92,black,0.032)
    k:box(-4.72,2.68,-4.8,0.21,0.026,4.86,0x01ffba84)
    k:box(-4.14,0.755,-4.8,0.022,0.027,5.34,glow)
    k:box(6.39,2.094,-2.74,0.07,0.041,2.97,glow)
    if k.detail==0 then Live.konzertband(k:at(4.49,lid,-3.12,79)) end
end

function Aftercut.lights(lamp)
    lamp(-4.72,2.47,-4.8,5.8,0xffba84,1.35)
    lamp(4.88,2.35,-2.74,4.6,0x8fe6dc,1.15)
    -- Follow the 25° axes 126 mm past the rear glass and 96 mm past the front.
    -- The extra clearance at the rear keeps the side flag out of the path to the west benches.
    lamp(-0.7135,2.619792,-12.302084,8.1,0x89dbf5,0.41)
    lamp(2.1405,2.64698,-7.68524,6.65,0xff7855,2.43)
    lamp(4.25,2.67,-16.96,5.2,violet,1.24)
end

return Aftercut
