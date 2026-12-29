local Site = require("games.linden.klint.kcpd.site")
local Ramp = {x=Site.x,z=Site.z,base=Site.heights[4],run=38,left=39,right=48}
local transition, top = 4,0.03
local grade = (top-Ramp.base)/(Ramp.run-transition)

-- Two four-metre transitions ease the tyres onto the constant grade between them.
function Ramp.slope(d)
    if d <= 0 then return top end
    if d >= Ramp.run then return Ramp.base end
    if d < transition then return top-grade*d*d/(2*transition) end
    if d > Ramp.run-transition then return Ramp.base+grade*(Ramp.run-d)^2/(2*transition) end
    return top-grade*(d-transition/2)
end

function Ramp.entry(x,z)
    return z>=Ramp.z and z<Ramp.z+Ramp.run and x>=Ramp.x+Ramp.left and x<=Ramp.x+Ramp.right
end

function Ramp.height(x,z)
    if z<Ramp.z or z>Ramp.z+65 or x<Ramp.x-18 or x>Ramp.x+Ramp.right then return end
    if x>=Ramp.x+Ramp.left then return Ramp.slope(z-Ramp.z) end
    return Ramp.base
end

function Ramp.layer(x,y,z)
    local height = Ramp.height(x,z)
    return height and math.abs((y or 0)-height)<0.8
end

-- Lower the two-metre terrain grid and sight lines under the slab, not the water table.
function Ramp.excavated(x,z)
    return z>=11986 and z<=12052 and x>=610 and x<=678
end

return Ramp
