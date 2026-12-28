local quad = require("games.linden.vehicles.surfaces").quad
local Cab = {}
local carbon, vinyl, cloth = 0x142127, 0x31434b, 0x47616d

function Cab.seat(g, spec, x, insert, near)
    local y, z = spec.seatY, spec.seatZ
    g:box(x,y+0.775,z+0.18, 0.532,0.64,0.156,vinyl, 0,0.12)
    g:box(x,y+1.205,z+0.225, 0.35,0.2,0.134,cloth, 0,0.09)
    if not near then return end
    g:box(x,y+0.332,z-0.085, 0.533,0.256,0.518,vinyl)
    g:box(x,y+0.445,z-0.094, 0.422,0.042,0.483,cloth)
    g:box(x,y+0.79,z+0.104, 0.386,0.56,0.031,cloth, 0,0.12)
    g:box(x,y+1.01,z+0.123, 0.393,0.053,0.025,insert, 0,0.12)
    for s = -1, 1, 2 do
        g:box(x+s*0.095,y+1.103,z+0.215, 0.019,0.104,0.019,0x899799)
        g:box(x+s*0.234,y+0.763,z+0.107, 0.08,0.519,0.087,vinyl, 0,0.12,s*0.045)
    end
end

-- Leave space in front of the instrument hood for the fleet's dials, needles and steering wheel.
function Cab.controls(g, spec, insert)
    local x, y, z = spec.seatX, spec.seatY, spec.seatZ
    g:box(x,y+0.854,z-0.806, 0.755,0.257,0.222,vinyl)
    g:box(x,y+0.956,z-0.733, 0.423,0.16,0.099,carbon)
    g:box(x,y+1.034,z-0.696, 0.443,0.022,0.163,vinyl, 0,0.062)
    g:tube(x,y+0.86,z-0.723, x,y+0.955,z-0.45, 0.053,0.046,8,carbon)
    g:box(x,y+0.819,z-0.683, 0.734,0.034,0.03,insert)
    for s = -1, 1, 2 do
        local u = x+s*0.283
        g:box(u,y+0.918,z-0.685, 0.096,0.089,0.043,carbon)
        for i = -1, 1 do
            local h, v = y+0.915+0.022*i, z-0.658
            quad(g, {u-0.041,h,v}, {u+0.041,h,v}, {u+0.041,h+0.006,v}, {u-0.041,h+0.006,v}, 0x758588)
        end
    end
end

function Cab.radio(g, x, y, z)
    g:box(x,y,z, 0.308,0.192,0.113,carbon)
    g:box(x,y+0.026,z+0.059, 0.254,0.086,0.016,0x214955)
    local function bar(a, b, w, h, color)
        local u, v, r = x+a, y+b, z+0.069
        quad(g, {u,v,r}, {u+w,v,r}, {u+w,v+h,r}, {u,v+h,r}, color)
    end
    bar(-0.109, 0.04, 0.14, 0.009, 0x0170c2b9)
    for i = 0, 5 do bar(-0.109+i*0.024, 0.008, 0.018, 0.015, i < 4 and 0x0170c2b9 or 0x416575) end
    for i = 0, 2 do bar(0.066+i*0.014, 0.012, 0.009, 0.011+0.011*i, 0x01df9227) end
    for i = -2, 2 do
        g:box(x+i*0.048,y-0.054,z+0.061, 0.04,0.023,0.015,i == 2 and 0xda652e or 0x819295)
    end
end

function Cab.wipers(g, y, z)
    for s = -1, 1, 2 do
        g:tube(s*0.22,y,z, s*0.5,y+0.082,z-0.021, 0.014,0.01,5,carbon)
        g:box(s*0.492,y+0.086,z-0.025, 0.702,0.023,0.022,carbon, 0,0,s*0.035)
    end
end

return Cab
