local Path = require("games.linden.klint.beach.path")
local min,max,abs,sin = math.min,math.max,math.abs,math.sin
local Grounds = {left=800,right=970,top=12944,bottom=13120,x=882,sea=-3}

local function smooth(t)
    t = min(1,max(0,t))
    return t*t*(3-2*t)
end

-- Swimmers wade out over a shallow bed. The sand climbs to a level terrace below the grassy dune.
local function profile(x,z,d)
    if d<0 then return Grounds.sea+0.07*d end
    if d<20 then return Grounds.sea+0.07*d+1.6*smooth(d/20) end
    return 0.016*(d-20)+(0.95+0.3*sin(x/6.3+z/9))*smooth((d-30)/8)
end

-- One in the middle of the cove, zero on the headlands and in the gardens of South Reach.
local function share(x,z,d)
    local side = abs(x-Grounds.x)
    if d<0 then return smooth((60-side)/30)*smooth((62+d)/42) end
    return smooth((51-side+1.6*sin(z/6.7)+4.2*sin(z/9+x/30))/27)*smooth((z-12980+1.3*sin(x/5.1)+3*sin(x/11))/14)
end

-- The wind has worn the headlands down towards the cove.
local function worn(x,z,y)
    return y*(1-0.62*smooth((70-abs(x-Grounds.x))/26)*smooth((z-12972)/24))
end

-- Bed the boards into the slope with room for their joists.
local function bedded(x,z,y)
    local gap,top = Path.nearest(x,z)
    return y+(top-0.15-y)*smooth((4.4-gap)/3.6)
end

function Grounds.near(x,z)
    return x>Grounds.left and x<Grounds.right and z>Grounds.top and z<Grounds.bottom
end

-- Steep ground stays rock. Loose sand lies where the cove has levelled the cliff and along the boards.
function Grounds.sample(x,z,d,y,cover)
    local w = share(x,z,d)
    if d>0 then y = worn(x,z,y) end
    y = y+(profile(x,z,d)-y)*w
    if d<0 then return y,cover end
    if w>(d<7 and 0.9 or 0.5) or Path.nearest(x,z)<1.1 then cover = "sand" end
    return bedded(x,z,y),cover
end

return Grounds
