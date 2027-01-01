local Mount = require("games.linden.klint.motors.highside.mount")
local spec = require("games.linden.vehicles.cycles.motorbike")
local parts = spec.parts
local Machine = {}

local function level(k)
    return math.min(k.detail,1)
end

function Machine.wheel(k,x,y,z,yaw,front)
    spec.wheel(Mount.new(k,x,y,z,yaw),level(k),front)
end

-- The whole machine. Missing pieces are named in `off`: tank, seat, front or rear.
function Machine.draw(k,y,pitch,paint,accent,off)
    local g,l = Mount.new(k,0,y,0,0,pitch),level(k)
    off = off or {}
    parts.engine(g,l,accent)
    parts.chassis(g,l,accent)
    if not off.tank then parts.tank(g,l,paint,accent) end
    if not off.seat then parts.seat(g,l,paint,accent) end
    spec.handlebar(g:at(0,spec.handleY,spec.handleZ),l,paint,accent)
    if not off.front then spec.wheel(g:at(0,spec.radius,-spec.axle),l,true) end
    if not off.rear then spec.wheel(g:at(0,spec.radius,spec.axle),l,false) end
end

-- The bare engine, its silencer already removed.
function Machine.engine(k,y,accent)
    parts.engine(Mount.new(k,0,y,0,0),level(k),accent,true)
end

function Machine.frame(k,y,pitch,color)
    parts.chassis(Mount.new(k,0,y,0,0,pitch),level(k),color)
end

return Machine
