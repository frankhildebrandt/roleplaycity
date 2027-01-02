local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Patina = require("games.linden.scenery.traces.models.patina")
local drape = require("games.linden.klint.clubs.velvet")
local Walls = {}
local steel,zinc,black = M.iron+0x4b4652,M.iron+0x8a8f96,M.iron+0x1b1b24
local teal,bare = M.iron+0x1f6f6c,0x7b7478
local columns = {{-4.5,-8.3},{-4.5,-14.9},{4.5,-15.3},{4.5,-5.62}}
-- A shelf for bottles runs along the wall at elbow height. Centre along Z, length and side.
local ledges = {{-15.55,2.5,-1},{-16.3,2.3,1}}
local ledge = {y=1.07,d=0.24}
local tubes = {{6.94,-5.9,1},{6.94,-15.5,1},{-6.94,-7.7,-1},{-6.94,-16,-1}}

function Walls.furnish(site)
    for i,l in ipairs(ledges) do
        local x = l[3]*6.86
        site:place("kneipe_kaigold",{x=x,z=l[1]-0.72,lift=ledge.y,yaw=40*i})
        site:place("kneipe_kaigold",{x=x+0.03,z=l[1]-0.6,lift=ledge.y,yaw=190})
        site:place("kneipe_wasserglas",{x=x-0.03,z=l[1]+0.38,lift=ledge.y})
    end
end

function Walls.solids(solid)
    for _,c in ipairs(columns) do solid(c[1],c[2],0.24,0.24,3.75) end
    for _,l in ipairs(ledges) do solid(l[3]*6.88,l[1],ledge.d,l[2],ledge.y) end
end

-- A riveted factory column. Paint protects the lower part, and elbows and cases have worn through it.
local function column(k,x,z,glow)
    local f = k:at(x,0,z)
    for s=-1,1,2 do f:box(s*0.1,1.88,0,0.022,3.74,0.22,steel) end
    f:box(0,1.88,0,0.18,3.74,0.018,steel)
    for s=-1,1,2 do f:box(s*0.1,0.66,0,0.028,1.3,0.226,teal) end
    f:box(0,0.66,0,0.17,1.3,0.026,teal)
    if k.detail>0 then return end
    f:box(0,0.022,0,0.34,0.024,0.34,steel)
    f:box(0,3.43,0,0.36,0.03,0.3,steel)
    for s=-1,1,2 do
        for t=-1,1,2 do
            f:post(s*0.14,0.034,t*0.14,0.016,0.022,zinc,nil,6)
            f:rod(s*0.113,3.1,t*0.07,s*0.121,3.1,t*0.07,0.014,steel,6)
            f:rod(s*0.113,3.25,t*0.07,s*0.121,3.25,t*0.07,0.014,steel,6)
        end
        local face = f:at(s*0.1145,0,0,s*90)
        for i=1,6 do
            Paint.face(face,-0.07+i*37%11*0.014,0.25+i*0.17,0.001,0.03+i%3*0.018,0.012+i%4*0.008,bare,i*23)
        end
        f:box(0,0.06,s*0.16,0.13,0.05,0.07,black)
        f:box(0,0.088,s*0.16,0.11,0.008,0.052,glow)
    end
end

local function shelf(k,z,length,s)
    k:box(s*6.875,ledge.y-0.018,z,ledge.d,0.036,length,M.planks+0x4a3b38)
    k:box(s*(6.995-ledge.d),ledge.y-0.018,z,0.012,0.05,length+0.01,steel)
    if k.detail>0 then return end
    for t=-1,1 do
        local u = z+t*(length/2-0.16)
        k:rod(s*6.98,ledge.y-0.28,u,s*(7.03-ledge.d),ledge.y-0.045,u,0.013,steel,6)
        k:box(s*6.985,ledge.y-0.16,u,0.02,0.3,0.05,steel)
    end
end

-- A fluorescent fitting with its cage, and conduit that turns up to the cable ladder.
local function tube(k,x,z,s,color)
    k:box(x,2.52,z,0.07,0.1,1.3,zinc)
    k:rod(x-s*0.062,2.52,z-0.58,x-s*0.062,2.52,z+0.58,0.02,color,8)
    if k.detail>0 then return end
    for t=-1,1,2 do k:box(x-s*0.055,2.52,z+t*0.61,0.07,0.075,0.05,black) end
    for i=-3,3 do k:cord(0.005,zinc,{x-s*0.03,2.565,z+i*0.17, x-s*0.1,2.555,z+i*0.17, x-s*0.1,2.485,z+i*0.17, x-s*0.03,2.475,z+i*0.17}) end
    k:cord(0.011,zinc,{x+s*0.03,2.52,z-0.65, x+s*0.03,2.52,z-0.9, x+s*0.03,3.5,z-0.9})
    for _,y in ipairs({2.75,3.2}) do k:box(x+s*0.03,y,z-0.9,0.03,0.016,0.05,zinc) end
end

-- Blackout cloth frames both shop windows from inside.
local function blackout(k)
    for s=-1,1,2 do
        k:rod(s*2.25,2.86,-0.3,s*6.95,2.86,-0.3,0.016,zinc,6)
        for _,x in ipairs({2.62,6.56}) do
            k:box(s*x,1.45,-0.262,0.72,2.78,0.008,0x0c0c12)
            drape(k:at(s*x,0,-0.32,180),0,0.05,0,0.76,2.8,0.045,6,0x1a1826,M.velvet)
        end
    end
end

-- Bills pile up beside the passage until somebody tears the last layer off.
local function bills(k)
    local wall = k:at(0,0,-17.994)
    for _,p in ipairs({{"schattenspiel",-1.55,1.05,-2},{"kinobogen",-2.25,1.2,1},{"druckreste",-1.9,0.55,0},
        {"tapetenwechsel",1.5,1.2,2},{"abrisszettel",1.95,1.1,-1},{"schattenspiel",2.42,1.02,1},{"druckreste",1.72,0.6,0}}) do
        Posters[p[1]](wall:at(p[2],p[3],0.002*(1+math.abs(p[4]))))
    end
    for i,p in ipairs({{-1.24,1.5},{-1.27,1.83},{1.25,1.72},{1.28,1.2}}) do
        Patina[i%2==0 and "wellensticker" or "sternaufkleber"](wall:at(p[1],p[2],0.0075))
    end
end

-- Saw cuts divide the slab into bays. Spilled drinks, tape and dragged cases leave the rest.
local function slab(k)
    local y = 0.0115
    for i=1,5 do Paint.sheet(k,0,y,-i*3,13.9,0.012,0x17161d) end
    for s=-1,1,2 do Paint.sheet(k,s*3.5,y,-9,0.012,17.8,0x17161d) end
    local edge = {1,0.72,1.2,0.85,1.1,0.64,0.95,1.24}
    for i,p in ipairs({{-2.9,-3.6,0.7,0.45},{-2.4,-6.1,0.5,0.8},{1.8,-3.4,0.9,0.5},{2.9,-14.6,0.6,0.5},
        {-1.9,-15.3,0.8,0.5},{-5.6,-14.6,0.5,0.8},{0.5,-16.6,1,0.4},{5.4,-5.8,0.5,0.6}}) do
        Paint.spot(k,p[1],y+i*0.0002,p[2],p[3],p[4],M.concrete+(i%3==0 and 0x3a3b47 or 0x2e2f3a),edge)
    end
    for i=1,9 do
        Paint.sheet(k,2.5-i*0.13,y+0.002,-3.9-i*0.07,0.5+i%3*0.3,0.008,0x54535c,-34+i%4*3)
    end
    for s=-1,1,2 do
        for i=0,2 do Paint.sheet(k,2.95,y+0.002,-7.3-i*0.35+s*0.1-5.4*(1+s)/2,0.05,0.24,0xa89a4c,s*40) end
    end
    k:box(-3.08,0.0125,-4.8,0.13,0.005,5.5,black)
    for i=0,54 do k:box(-3.08,0.0155,-2.07-i*0.1,0.11,0.004,0.03,zinc) end
end

function Walls.draw(k,glow,violet)
    for i,c in ipairs(columns) do column(k,c[1],c[2],i%2==0 and glow or violet) end
    for _,l in ipairs(ledges) do shelf(k,unpack(l)) end
    for i,t in ipairs(tubes) do tube(k,t[1],t[2],t[3],i%2==0 and glow or violet) end
    if k.detail>0 then return end
    blackout(k)
    bills(k)
    slab(k)
end

-- The spotlights at the foot of two columns graze the steel and the dark corners behind them.
function Walls.lights(lamp)
    lamp(-4.5,0.75,-14.62,2.6,0x3bded7,0.62)
    lamp(4.5,0.75,-5.34,2.3,0x3bded7,0.5)
end

return Walls
