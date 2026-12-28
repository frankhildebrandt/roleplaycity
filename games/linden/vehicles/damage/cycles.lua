local Marks = require("games.linden.vehicles.damage.marks")
local Zones = require("games.linden.vehicles.damage.zones")
local models = require("games.linden.vehicles.cycles")
local Cycles = {}
local steel, metal, rubber = 0x636e70, 0xc3c7be, 0x191f23

-- Follow the down tube, scooter deck, engine cover or crankcase on the struck side only.
local function flank(g, s, sign, stage, paint, detail)
    local x, y, z, w, h, slope = 0.199, 0.359, -0.012, 0.101, 0.056, 0
    if s.crank then
        x, y, z, w, h, slope = 0.033, 0.5585, -0.178, 0.219, 0.028, 0.945
    elseif s.electric then
        x, y, z, w, h = 0.105, 0.117, 0, 0.234, 0.031
    elseif s == models.moped then
        x, y, z, w, h = 0.281, 0.464, 0.521, 0.181, 0.071
    end
    local function point(u, v, d)
        return {sign*(x+d), y+v+sign*slope*u, z-sign*u}
    end
    if stage > 1 then Marks.fold(g, point, w, h, 0.012*stage, paint) end
    if detail then Marks.scuff(g, point, w*0.87, h*0.8, 0.004) end
    if s == models.scooter and stage == 3 then
        g:tube(sign*x,0.112,-0.24, sign*0.134,0.074,-0.11, 0.009,0.009,4,steel)
        g:tube(sign*0.134,0.074,-0.11, sign*0.162,0.047,0.045, 0.009,0.006,4,metal)
    end
end

-- The headlight lives in the steering frame. The rear light stays on the body.
function Cycles.build(g, s, zone, stage, paint, detail)
    if zone == Zones.left or zone == Zones.right then
        return flank(g, s, zone == Zones.left and -1 or 1, stage, paint, detail)
    end
    local front = zone == Zones.front
    local sign = front and -1 or 1
    local y = front and s.lightY-s.handleY or s.tailY
    local z = front and s.lightZ-s.handleZ or s.tailZ
    local w = front and s.lightRadius or s.tailWidth/2
    local h = front and w or s.tailHeight/2
    local function point(u, v, d)
        return {sign*u, y+v, z+sign*d}
    end
    if stage == 1 then return Marks.scuff(g, point, w, 0.67*h, 0.006) end
    Marks.lamp(g, point, w, h, not front, detail)
    if stage == 3 then
        local drop = math.max(0.06, 1.94*h)
        g:tube(w*0.6,y,z, w,y-drop,z+sign*0.039, 0.007,0.006,5,rubber)
        g:box(w,y-drop,z+sign*0.039, w*1.3, h*0.6,0.019, steel, 0,0.36,-0.5)
        g:box(w,y-drop,z+sign*0.05, w*1.1, h*0.36,0.008, front and metal or 0xbe3834, 0,0.36,-0.5)
    end
end

-- Bow a section of the rim out of true. The broken spokes rotate with the actual wheel.
function Cycles.rim(g, s, zone, stage, _, detail)
    local front, r = zone == Zones.front, s.radius
    local width = s.crank and 0.024 or s.electric and 0.04 or s == models.moped and 0.059 or front and 0.068 or 0.093
    local side = front and -1 or 1
    local lastX, lastY, lastZ
    for i = 0, 6 do
        local bend = math.sin(math.pi*i/6)
        local angle = 0.39 + 0.29*i
        local radius = r*(0.89 - bend*(stage == 3 and 0.32 or 0.11))
        local x = side*(width*0.72 + bend*r*(stage == 3 and 0.41 or 0.2))
        local y, z = radius*math.cos(angle), side*radius*math.sin(angle)
        if lastX then
            g:tube(lastX,lastY,lastZ, x,y,z, r*0.054,r*0.054,4, i == 4 and rubber or metal)
        end
        if detail and i%2 == 1 then
            g:tube(x,y,z, x*0.21,0.13*y,0.06*z, r*0.019,r*0.011,4,steel)
        end
        lastX, lastY, lastZ = x,y,z
    end
end

return Cycles
