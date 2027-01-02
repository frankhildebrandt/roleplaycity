local yellow, red, grey = 0xf2b01e, 0xd23f26, 0x2a363b
-- Yellow poles and rails between the seats, with straps and buttons that ask for the next stop.
local Rails = {}

local function pole(body, x, z, low)
    local g = body.g
    g:tube(x,low or 0.4,z, x,2.61,z, 0.0175,0.0175,body:steps(9, 4),yellow)
    if not body.near then return end
    g:tube(x,low or 0.4,z, x,(low or 0.4)+0.012,z, 0.035,0.035,9,grey)
    g:box(x,1.4,z, 0.05,0.11,0.055,grey)
    g:tube(x,1.405,z-0.027, x,1.405,z-0.036, 0.018,0.016,9,red)
end

local function strap(body, x, z)
    local g = body.g
    g:box(x,2.13,z, 0.006,0.2,0.03,grey)
    g:tube(x,2.03,z-0.06, x,2.03,z+0.06, 0.012,0.012,6,yellow)
    for side = -1, 1, 2 do g:tube(x,2.03,z+side*0.06, x,2.1,z, 0.008,0.008,5,yellow) end
end

function Rails.build(body)
    local g = body.g
    for side = -1, 1, 2 do
        local x = side > 0 and 0.507 or -0.19
        local from, to = side > 0 and -2.66 or -1.62, 1.72
        for _, z in ipairs(side > 0 and {-2.66, -1.62, 0.15, 1.72} or {-1.62, 0.05, 1.72}) do pole(body, x, z) end
        g:tube(x,2.235,from, x,2.235,to, 0.0165,0.0165,body:steps(8, 3),yellow)
        if body.near then
            for i = 0, 3 do strap(body, x, -1.3 + i*0.75 + (i > 1 and 0.12 or 0)) end
            g:tube(side*0.52,1.93,2.72, side*0.52,1.93,3.55, 0.016,0.016,7,yellow)
        end
        pole(body, side*0.52, 2.72, 0.945)
    end
    if not body.near then return end
    -- A rail keeps those who stand beside the rear entrance off the seats, another the front one.
    for _, z in ipairs({0.15, -2.66}) do
        g:tube(0.507,1.2,z, 1.05,1.2,z, 0.0165,0.0165,8,yellow)
        g:box(0.78,0.82,z, 0.5,0.66,0.012,0x3e9fb4b6)
    end
end

return Rails
