local M = require("games.linden.scenery.materials")
local Drain = {}
local steel = M.iron+0x363b3e
local bands = {M.iron+0x665549,M.iron+0x69716b,M.iron+0x484c4b}

-- The street frame includes 12 cm of trim. Rebuilt wings reach the full plot width.
function Drain.position(b,inset)
    local side = b.seed%2==0 and 1 or -1
    return side*(b.w/2-(inset or (b.residents and 0.228 or 0.28)))
end

-- Only the facets change at the first LOD boundary. Flush wings carry the pipe further out. Without a color it is dark iron.
function Drain.outlet(k,b,stop,color)
    local x = Drain.position(b,k.drainInset)
    local z = b.d/2+(k.drainInset and 0.10 or 0.045)
    local floor = k.drainFloor or 0
    k:tube(x,floor+0.14,z,x,stop or 3.722,z,0.059,0.059,k.detail==0 and 8 or 6,color or steel)
    return x,z,floor
end

-- A flared socket covers each joint. Its short fixing runs back into the masonry.
local function socket(k,x,y,z,wall,metal)
    k:tube(x,y-0.032,z,x,y+0.032,z,0.078,0.073,8,metal)
    k:box(x,y,(wall+z)/2-0.003,0.048,0.044,z-wall+0.006,metal)
end

-- Piers and projecting service bays take the leader behind the trim. Plain elevations
-- carry it over the belt course, with a swept connection to the same outlet below.
-- A scheme with a drain color keeps pipe and sockets in it.
function Drain.draw(k,wall,top,scheme)
    local b = k.b
    local hidden = scheme.piers or b.frontage and (b.style=="tenement" or b.style=="quay" or b.style=="mill")
    local lowBend = not hidden and (k.drainInset~=nil or k.drainFloor~=nil)
    local x,z,floor = Drain.outlet(k,b,lowBend and 3.39,scheme.drain)
    local backing = k.drainInset and b.d/2 or wall
    local pipe = scheme.drain or steel
    local metal = scheme.drain or bands[math.floor(b.seed/17)%#bands+1]
    socket(k,x,floor+0.34,z,backing,metal)
    socket(k,x,floor+2.93,z,backing,metal)
    if floor < -3 then socket(k,x,2.93,z,backing,metal) end
    if hidden then return end
    -- Swing clear below the projecting shop slab and return to the narrower upper wall.
    local upper = wall+(lowBend and 0.404 or 0.374)
    if lowBend then
        local u = Drain.position(b)
        k:tube(x,3.36,z,u,3.65,upper,0.059,0.059,8,pipe)
        x = u
    else
        k:tube(x,3.808,z,x,4.147,upper,0.059,0.059,8,pipe)
    end
    k:tube(x,lowBend and 3.62 or 4.135,upper,x,top-0.29,upper,0.059,0.059,8,pipe)
    socket(k,x,lowBend and 4.21 or 4.148,upper,wall,metal)
    -- Anchor the upper fixings at floor lines, below the boarded shutters.
    local rise = top-4.12
    local pitch = (b.style=="mill" or b.style=="loft") and 4 or 3.2
    local step = rise/math.max(1,math.floor(rise/pitch+0.5))
    for y=4.12+step,math.min(14,top-1),step do socket(k,x,y,upper,wall,metal) end
end

return Drain
