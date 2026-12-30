local Lamps = {}

-- The light cone uses vehicle coordinates. Both front meshes share the steering pivot.
local function anchor(spec)
    return spec.lightY-spec.handleY, spec.lightZ-spec.handleZ, spec.lightRadius
end

function Lamps.head(g, spec, level, paint)
    local y, z, r = anchor(spec)
    local n = level == 0 and 16 or 8
    if level == 2 then
        g:tube(0,y,z+r*1.72, 0,y,z, r*0.7,r,6,0xc3cecb)
        return
    end
    g:tube(0,y,z+r*1.72, 0,y,z+r*0.31, r*0.7,r*1.21,n,paint)
    g:tube(0,y,z+r*0.33, 0,y,z+r*0.09, r*1.24,r*1.18,n,0xc3cecb)
    g:tube(0,y,z+r*0.11, 0,y,z, r,r*0.93,n,0xd3e0dc)
end

function Lamps.rear(g, spec)
    local y, z, w, h = spec.tailY, spec.tailZ, spec.tailWidth, spec.tailHeight
    g:box(0, y, z-0.022, w+0.018, h+0.015, 0.027, 0x263336)
    g:box(0, y, z-0.006, w, h, 0.012, 0xbb2c24)
end

-- Draw the emitting surfaces only when the vehicle is occupied. The colour of the brake light replaces the tail light.
function Lamps.attach(spec)
    function spec.headlight(g)
        local y, z, r = anchor(spec)
        g:tube(0,y,z, 0,y,z-0.003, r*0.89,r*0.86,16,0x18fff2d6)
        g:box(0, y+r*0.22, z-0.004, 1.49*r, 0.17*r, 0.004, 0x01fffdf0)
    end

    function spec.lights(g, stop)
        local y, z, w, h = spec.tailY, spec.tailZ, spec.tailWidth, spec.tailHeight
        g:box(0, y, z+0.001, w*0.96, h*0.9, 0.003, stop or 0x18781913)
        if stop then return end
        g:box(0, y, z+0.003, w*0.85, h*0.29, 0.003, 0x18a83c28)
    end
end

return Lamps
