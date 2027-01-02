local Path = require("games.linden.klint.beach.path")
local Tides = require("games.linden.klint.tides.grounds")
local Saltlight = require("games.linden.klint.saltlight.grounds")
local Harbour = require("games.linden.klint.harbour")
local smooth = require("games.linden.ease")
local max,abs,sin = math.max,math.abs,math.sin
local Grounds = {left=540,right=1330,top=12660,bottom=13140,x=882,sea=-3}

-- Signed distance to the old cliff edge, positive on the land behind it.
Grounds.bluff = require("games.linden.island.outline")({Harbour.bluff})

-- House and garden of 15 Net Loft Road keep their surveyed ground. The sand starts right behind the lawn.
local plot = {x=1152,z=12815.5,w=40,d=47}

-- Sand runs from Belmont Drive around the south and the east up to the rocks north of Saltlight.
local function along(x,z)
    if x>900 then return smooth((z-12694+14*smooth((x-1150)/30))/40) end
    return smooth((x-572)/36)*smooth((z-12872)/34)
end

-- One in the middle of the cove, where the sand reaches far inland, and zero in the gardens of South Reach.
local function cove(x,z)
    local side = abs(x-Grounds.x)
    return smooth((51-side+1.6*sin(z/6.7)+4.2*sin(z/9+x/30))/27)*smooth((z-12980+1.3*sin(x/5.1)+3*sin(x/11))/14)
end

-- Swimmers wade out over a shallow bed. The sand climbs to a level terrace, in the cove below a grassy dune.
local function profile(x,z,d,dune)
    if d<0 then return Grounds.sea+0.07*d end
    if d<20 then return Grounds.sea+0.07*d+1.6*smooth(d/20) end
    return 0.016*(d-20)+dune*(0.95+0.3*sin(x/6.3+z/9))*smooth((d-30)/8)
end

-- Bed the boards into the slope with room for their joists. In places the wind has piled the sand up to the boards.
local function bedded(x,z,y)
    local gap,top = Path.nearest(x,z)
    local drift = 0.09*max(0,sin(x/1.9+z/2.7)*sin(z/4.1-x/3.3))
    return y+(top-0.15+drift-y)*smooth((4.4-gap)/3.6),gap
end

local function beside(x,z)
    return max(abs(x-plot.x)-plot.w/2,abs(z-plot.z)-plot.d/2)
end

function Grounds.near(x,z)
    return x>Grounds.left and x<Grounds.right and z>Grounds.top and z<Grounds.bottom
end

-- "edge" is the distance to the old cliff and "gap" the one to the nearest lot. "y" and "cover" describe the ground
-- without the beach. Lots stay as they are and loose sand lies wherever it has levelled the cliff.
function Grounds.sample(x,z,d,edge,gap,y,cover)
    local reach = along(x,z)
    if d<0 then return y+(profile(x,z,d,0)-y)*reach*smooth((62+d)/42),cover end
    local dune = cove(x,z)
    local lots = smooth((gap-1)/8)*smooth((beside(x,z)-0.3)/4)
    local band = smooth((31+2.5*sin(x/9+z/13)-edge)/29)*reach*lots
    local w = max(dune,band)
    y = y+(profile(x,z,d,dune)-y)*w
    if w>(d<9 and 0.95 or 0.5) then cover = "sand" end
    if Tides.near(x,z) then return Tides.bed(x,z,y,cover) end
    if Saltlight.near(x,z) then return Saltlight.bed(x,z,y,cover,profile(x,z,d,0)) end
    if not Path.near(x,z) then return y,cover end
    y,gap = bedded(x,z,y)
    return y,gap<1.1 and "sand" or cover
end

return Grounds
