-- Shallow brick arches over the windows. The bricks cover the corners of the glass, which itself stays straight.
local Surface = require("games.linden.klint.houses.industrial.surface")
local Heads = {}

function Heads.rise(w) return math.min(0.62,0.3*w) end

-- A ring of burnt bricks around the head. Its outer edge loses a corner at a distance.
local function ring(k,s,x,top,z,w,rise,near,color)
    local edge,knee,low,bend = x+s*w/2,x+s*w/4,top-rise,top-rise/4
    local a,b = x+s*(w/2+0.16),x+s*(w/4+0.07)
    local function part(...) Surface.tip(k,...) end
    part(edge,low,z,a,low+0.14,knee,bend,color,color)
    if near then
        part(a,low+0.14,z,knee,bend,b,bend+0.25,color,color)
        part(knee,bend,z,b,bend+0.25,x,top,color,color)
        part(b,bend+0.25,z,x,top,x,top+0.28,color,color)
    else
        part(a,low+0.14,z,knee,bend,x,top+0.28,color,color)
        part(knee,bend,z,x,top,x,top+0.28,color,color)
    end
end

-- The underside follows the curve from the left spring to the right one.
local function under(wall,x,top,w,rise,near)
    local color,steps = wall.look.ring,near and {-0.5,-0.25,0,0.25,0.5} or {-0.5,0,0.5}
    local function height(t) return top-rise*4*t*t end
    for i=2,#steps do
        local a,b = steps[i-1],steps[i]
        Surface.soffit(wall.k,x+a*w,height(a),x+b*w,height(b),wall.z,wall:field(),color)
    end
end

-- Two slopes per side come close enough to a curve, from afar one does.
function Heads.arch(wall,x,top,w)
    local k,z,color,near = wall.k,wall:field(),wall.look.pier,wall.front and wall.k.detail==0
    local rise = Heads.rise(w)
    for s=-1,1,2 do
        local edge,knee,low,bend = x+s*w/2,x+s*w/4,top-rise,top-rise/4
        if k.detail==2 then Surface.tip(k,edge,top,z,edge,low,x+s*w*0.1,top,color,color)
        else
            Surface.tip(k,edge,top,z,edge,low,knee,bend,color,color)
            Surface.tip(k,edge,top,z,knee,bend,x,top,color,color)
        end
        if not (wall.narrow or wall.look.plain) and (k.detail==0 or wall.front and k.detail==1) then
            ring(k,s,x,top,z+wall.s*0.012,w,rise,near,wall.look.ring)
        end
    end
    if not wall.lean then under(wall,x,top,w,rise,near) end
end

return Heads
