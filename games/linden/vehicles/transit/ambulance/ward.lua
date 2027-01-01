-- The box of the ambulance. Its walls are panels, so that people see the sick bay through the open doors.
local Surfaces = require("games.linden.vehicles.surfaces")
local Body = require("games.linden.vehicles.transit.bodywork")
local Ward = {}
local metal, iron, lining, linoleum, steel = 0xbac6c6, 0x243138, 0xe4e7e1, 0x6f8d8e, 0x93a2a5
local cushion, lamp, frosted = 0x1f5f66, 0x01f4f6ee, 0xc9dcdd
local front, rear, base, eaves = -1.23, 3.43, 1.0, 2.86

local function seat(g, x, y, z)
    g:box(x,y+0.43,z+0.02, 0.46,0.1,0.44,cushion)
    g:box(x,y+0.78,z+0.25, 0.44,0.6,0.09,cushion, 0,0.1)
    g:box(x,y+1.17,z+0.29, 0.28,0.17,0.08,cushion, 0,0.1)
    g:box(x,y+0.19,z+0.05, 0.12,0.38,0.2,steel)
    g:box(x,y+0.02,z+0.05, 0.36,0.04,0.34,steel)
end

-- Cupboards, the monitor and the oxygen line the wall beside the stretcher. The attendants sit across from it.
local function furniture(g, spec, accent, near)
    local y = spec.floorY
    for _, z in ipairs(Ward.seats) do seat(g, Ward.seatX, y, z) end
    g:box(0.93,y+0.45,1.85, 0.26,0.9,2.7,lining)
    g:box(0.91,y+0.92,1.85, 0.3,0.04,2.74,accent)
    g:box(0.9,y+1.56,1.45, 0.34,0.36,3.3,lining)
    g:box(0,2.842,1.1, 0.2,0.02,3.6,lamp)
    if not near then return end
    for i = 0, 3 do
        g:box(0.795,y+0.45,0.85+0.67*i, 0.012,0.78,0.62,0xd3dad5)
        g:box(0.785,y+0.72,0.85+0.67*i, 0.02,0.025,0.2,steel)
        g:box(0.725,y+1.56,0.22+0.82*i, 0.012,0.3,0.77,0xc4d6d6)
    end
    g:box(0.88,y+1.08,1.25, 0.22,0.26,0.34,0x2c3a40)
    g:box(0.765,y+1.09,1.25, 0.014,0.18,0.26,0x0178e3a8)
    g:box(0.88,y+1.05,1.75, 0.24,0.2,0.3,0xd9652f)
    g:tube(0.9,y+0.96,2.5, 0.9,y+1.3,2.5, 0.07,0.07,10,0xe9ece8)
    g:oval(0.9,y+1.33,2.5, 0.05,0.05,0.05,8,0x2f6fa8)
    g:tube(-0.14,2.79,-0.2, -0.14,2.79,2.9, 0.016,0.016,6,steel)
end

local function corner(g, x, z, paint, sides)
    g:tube(x,base,z, x,eaves,z, 0.05,0.05,sides,paint)
end

-- Both flanks with their frosted windows. The sliding door is cut out of the right one later.
local function walls(g, paint, near)
    local height, length = eaves-base, rear-front
    for s = -1, 1, 2 do
        g:box(s*1.1,base+height/2,(front+rear)/2, 0.04,height,length-0.13,paint)
        Body.face(g, s*1.0795,base+height/2,(front+rear)/2, length-0.14,height,lining,-s)
        for _, z in ipairs({-0.53, 2.35}) do
            if s > 0 or z > 0 then
                Body.face(g, s*1.1212,2.32,z, 0.78,0.56,iron,s)
                Body.face(g, s*1.1222,2.32,z, 0.71,0.49,frosted,s)
                Body.face(g, s*1.078,2.32,z, 0.71,0.49,frosted,-s)
            end
        end
        corner(g, s*1.0685, front+0.05, paint, near and 12 or 6)
        corner(g, s*1.0685, rear-0.05, paint, near and 12 or 6)
        g:box(s*1.1,base+0.035,(front+rear)/2, 0.045,0.07,length-0.1,metal)
    end
    g:box(0,base+height/2,front+0.02, 2.13,height,0.04,paint)
    Body.face(g, 0,base+height/2,front+0.041, 2.1,height,lining)
    g:box(0,1.03,1.1, 2.16,0.06,4.6,linoleum)
    g:box(0,2.845,rear-0.02, 2.13,0.03,0.05,paint)
end

function Ward.body(g, spec, paint, accent, level)
    local near = level == 0
    walls(g, paint, near)
    Surfaces.shell(g, {
        {eaves,1.12,-1.245,3.446,0.057}, {2.93,1.12,-1.245,3.446,0.057,metal}, {2.985,1.06,-1.187,3.396,0.072,paint},
    }, paint, near and 3 or 1)
    furniture(g, spec, accent, near)
    -- The step below the rear doors and the lamp bar above the cab. Its blue lights are drawn on their own.
    g:box(0,0.86,3.44, 1.9,0.05,0.16,metal)
    g:box(0,2.995,-0.98, 1.9,0.03,0.3,iron)
    for s = -1, 1, 2 do
        g:box(s*0.99,3.0,3.24, 0.17,0.03,0.17,iron)
        Ward.domes(g, s, 0x2a63c9, near)
    end
end

-- Both covers of one side: a long one above the cab and a small one at the back.
function Ward.domes(g, s, color, near)
    g:box(s*0.56,3.07,-0.98, 0.68,0.12,0.24,color)
    if near ~= nil then g:box(s*0.99,3.07,3.24, 0.13,0.11,0.13,color) end
end

Ward.seatX, Ward.seats = -0.8, {0.3, 1.75}
return Ward
