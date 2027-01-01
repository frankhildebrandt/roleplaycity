local M = require("games.linden.scenery.materials")
local Lanterns = {}
local iron, navy, verdigris = M.iron + 0x294345, M.iron + 0x314d60, M.iron + 0x44796c
local brass, copper = 0xcda265, 0xb86c43

-- Local height and reach of the light under the lens, radius, glass colour and output.
local market = {3.94, 0, 6.15, 0xffbf79, 1.55}
local harbour = {3.69, 0.94, 8.4, 0xffdfb8, 1.05}
local street = {3.69, 0.72, 7.35, 0xffd49a, 1.13}
Lanterns.market = market
Lanterns.garden = {3.8, 0.72, 8.4, 0xffbc73, 1}

-- Use world coordinates so neighbouring tiles share a style at every level of detail. An item may bring its own.
function Lanterns.forItem(item)
    if item.bulb then return item.bulb end
    local x, z = item.x, item.z
    if (math.abs(x + 3560) < 82 and math.abs(z + 700) < 90)
        or (math.abs(x - 434) < 160 and math.abs(z - 3466) < 138) then return harbour end
    if math.abs(x) < 108 and z > -120 and z < -24 then return market end
    return item.kind == "lantern" and Lanterns.garden or street
end

-- One face of the hexagonal casting. Adjacent slopes meet without hidden end caps.
local halfFace = math.tan(math.pi/6)
local function facet(k, y, z, top, reach, color)
    local a, b = z*halfFace, reach*halfFace
    k:tri(-a,y,z, a,y,z, b,top,reach, color)
    k:tri(-a,y,z, b,top,reach, -b,top,reach, color)
end

-- A small nick on the raised lip leaves a tapering stain on the paint below it.
local function wear(k, seed, band)
    local x = (seed%13-6)*0.004
    local width, y = 0.013 + seed%5*0.003, 0.472 - seed%7*0.008
    k:tri(x-width,0.546,0.1235, x+0.013,0.546,0.1235, x+0.004,0.552,0.1193, 0xe4ba82)
    k:tri(x-0.006,0.528,0.114, x+0.002,y,0.114+(0.53-y)*0.044, x+0.004,0.528,0.114,
        band == copper and 0x4c766b or 0x794e36)
end

local function mast(k, top, metal, band, seed)
    if k.detail > 0 then
        k:box(0,top/2-0.05,0, 0.145,top+0.1,0.145,metal)
        return
    end
    k:post(0,0.569,0, 0.096,top-0.569,metal,0.058,6)
    for i = 0, 5 do
        local face = k:at(0,0,0,i*60)
        facet(face,-0.11,0.155, 0.05,0.155,metal-0x0e1110)
        facet(face,0.05,0.155, 0.073,0.132,metal)
        facet(face,0.073,0.132, 0.53,0.112,metal)
        facet(face,0.53,0.112, 0.541,0.125,metal-0x0e1110)
        facet(face,0.541,0.125, 0.623,0.067,band)
        if (seed+i)%3 == 0 then wear(face,seed+11*i,band) end
    end
end

-- The fork leaves an opening directly below the four flared panes.
local function square(k, y, glass, seed)
    mast(k,y-0.15,iron,brass,seed)
    for s = -1, 1, 2 do
        k:rod(0,y-0.19,0, s*0.215,y+0.097,0, 0.034,iron,3)
    end
    k:post(0,y+0.036,0, 0.22,0.45,glass,0.324,4)
    if k.detail > 0 then return k:post(0,y+0.461,0, 0.444,0.42,verdigris,0,4) end
    k:post(0,y+0.461,0, 0.444,0.323,verdigris,0.092,4)
    for s = -1, 1, 2 do
        k:rod(s*0.226,y+0.06,0, s*0.322,y+0.482,0, 0.021,iron,3)
        k:rod(0,y+0.06,s*0.226, 0,y+0.482,s*0.322, 0.021,iron,3)
    end
    k:post(0,y+0.056,0, 0.244,0.047,iron,0.263,4)
    k:post(0,y+0.442,0, 0.427,0.04,M.lacquer+brass,0.451,4)
    k:post(0,y+0.769,0, 0.108,0.082,iron,0.079,4)
    k:post(0,y+0.838,0, 0.098,0.142,brass,0,4)
end

local sides = {[0] = 8, 5, 4}

-- A braced jib holds the enamel reflector and its four protective cage bars.
local function dock(k, y, z, glass, seed)
    local n = sides[k.detail] or 4
    mast(k,y+0.648,navy,copper,seed)
    k:bevel(0,y+0.582,z/2, 0.126,0.119,z+0.13,navy,0.014)
    k:post(0,y+0.034,z, 0.156,0.315,glass,0.188,n)
    k:post(0,y+0.322,z, 0.456,0.232,navy,k.detail > 1 and 0 or 0.108,n)
    if k.detail > 1 then return end
    k:rod(0,y-0.062,0, 0,y+0.588,z*0.54, 0.036,navy,3)
    if k.detail > 0 then return end
    k:post(0,y+0.303,z, 0.423,0.034,M.lacquer+0xe4dabe,0.426,8)
    k:post(0,y+0.073,z, 0.177,0.041,copper,0.186,8)
    for s = -1, 1, 2 do
        k:rod(s*0.17,y+0.088,z, s*0.217,y+0.332,z, 0.017,navy,3)
        k:rod(0,y+0.088,z+s*0.17, 0,y+0.332,z+s*0.217, 0.017,navy,3)
    end
end

-- A shallow bonnet shields the top half of the opal bowl along quieter streets.
local function bowl(k, y, z, glass, garden, seed)
    local n = sides[k.detail] or 4
    local metal, hood = garden and 0x315549 or iron, garden and 0x597c69 or verdigris
    mast(k,y+0.37,metal,brass,seed)
    k:rod(0,y+0.292,0, 0,y+0.363,z, 0.053,metal,k.detail == 0 and 6 or 3)
    k:oval(0,y+0.186,z, 0.243,0.15,0.243,math.min(6,n),glass)
    k:post(0,y+0.228,z, 0.371,0.159,hood,k.detail > 1 and 0 or 0.101,n)
    if k.detail > 0 then return end
    k:post(0,y+0.209,z, 0.36,0.037,garden and brass or M.lacquer+brass,0.38,8)
    k:post(0,y+0.323,0, 0.101,0.124,hood,0,6)
    k:rod(0,y-0.084,0, 0,y+0.327,z*0.51, 0.026,metal,3)
end

function Lanterns.draw(k, item)
    local bulb = Lanterns.forItem(item)
    local y, z, _, color = unpack(bulb)
    local glass = 0x18000000 + color
    local seed = math.floor(item.seed)
    if bulb == market then return square(k,y,glass,seed) end
    if bulb == harbour then return dock(k,y,z,glass,seed) end
    bowl(k,y,z,glass,bulb == Lanterns.garden,seed)
end

return Lanterns
