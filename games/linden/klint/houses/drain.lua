local M = require("games.linden.scenery.materials")
local Drain = {}
local steel = M.iron+0x363b3e
local bands = {M.iron+0x665549,M.iron+0x69716b,M.iron+0x484c4b}

-- The street frame includes 12 cm of trim beyond each end of the actual wall.
function Drain.position(b)
    local side = b.seed%2==0 and 1 or -1
    return side*(b.w/2-(b.residents and 0.228 or 0.28))
end

-- A flared socket covers each joint. Its short fixing runs back into the masonry.
local function socket(k,x,y,z,wall,metal)
    k:tube(x,y-0.032,z,x,y+0.032,z,0.078,0.073,8,metal)
    k:box(x,y,(wall+z)/2-0.003,0.048,0.044,z-wall+0.006,metal)
end

-- Piers and projecting service bays take the leader behind the trim. Plain elevations
-- carry it over the belt course, with a swept connection to the same outlet below.
function Drain.draw(k,wall,top,scheme)
    local b = k.b
    local x,z = Drain.position(b),wall+0.165
    local metal = bands[math.floor(b.seed/17)%#bands+1]
    k:tube(x,0.14,z,x,3.722,z,0.059,0.059,8,steel)
    socket(k,x,0.34,z,wall,metal)
    socket(k,x,2.93,z,wall,metal)
    if scheme.piers or b.frontage and (b.style=="tenement" or b.style=="quay" or b.style=="mill") then return end
    local upper = wall+0.374
    k:tube(x,3.808,z,x,4.147,upper,0.059,0.059,8,steel)
    k:tube(x,4.135,upper,x,top-0.29,upper,0.059,0.059,8,steel)
    socket(k,x,4.148,upper,wall,metal)
    -- Anchor the upper fixings at floor lines, below the boarded shutters.
    local rise = top-4.12
    local pitch = (b.style=="mill" or b.style=="loft") and 4 or 3.2
    local step = rise/math.max(1,math.floor(rise/pitch+0.5))
    for y=4.12+step,math.min(14,top-1),step do socket(k,x,y,upper,wall,metal) end
end

return Drain
