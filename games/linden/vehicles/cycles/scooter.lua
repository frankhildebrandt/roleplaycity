local Controls = require("games.linden.vehicles.cycles.controls")
local Forms = require("games.linden.vehicles.cycles.forms")
local Lamps = require("games.linden.vehicles.cycles.lamps")
local Wheels = require("games.linden.vehicles.cycles.wheels")
local black, metal, rubber = 0x263138, 0x9ca9aa, 0x18242b

local scooter = {
    name = "Kaimücke", category = "E-Scooter", electric = true,
    halfWidth = 0.30, halfLength = 0.61, height = 1.24,
    axle = 0.465, radius = 0.13, seatY = 0.165, seatZ = 0.055,
    handleY = 0.31, handleZ = -0.465, gripX = 0.225, gripY = 1.19, gripZ = -0.36,
    lightY = 1.146, lightZ = -0.434, lightRadius = 0.029,
    tailY = 0.257, tailZ = 0.58, tailWidth = 0.06, tailHeight = 0.024,
    paint = 0x5548b2, accent = 0xc3ee4e, wheel = Wheels.scooter,
}

-- Leave the deck flat from heel to toe, with the folding latch ahead of both feet.
function scooter.build(g, level, paint, accent)
    if level == 2 then
        g:box(0, 0.122, 0, 0.206, 0.086, 0.636, paint)
    else
        Forms.hull(g, {
            {-0.33,0.062,0.103,0.157}, {-0.266,0.104,0.075,0.156},
            {0.269,0.104,0.075,0.156}, {0.325,0.081,0.1,0.153},
        }, paint, black)
        g:box(0, 0.158, 0, 0.182, 0.014, 0.59, rubber)
        Forms.guard(g, level, 0.13, 0.465, 0.151, 0.055, -1.4, 1.04, black)
        Lamps.rear(g, scooter)
    end
    local n = level == 0 and 8 or 4
    for s = -1, 1, 2 do
        local x = s*0.073
        g:tube(x,0.128,0.277, x,0.13,0.465, 0.028,0.022,n,black)
        g:tube(s*0.03,0.122,-0.294, s*0.03,0.29,-0.308, 0.028,0.032,n,paint)
        g:tube(s*0.03,0.285,-0.305, s*0.021,0.344,-0.461, 0.032,0.027,n,paint)
        if level == 0 then
            g:oval(s*0.03,0.287,-0.307, 0.032,0.032,0.032,8,paint)
            g:box(s*0.104, 0.112, 0, 0.005, 0.013, 0.51, accent)
            g:tube(s*0.048,0.13,0.465, s*0.102,0.13,0.465, 0.017,0.016,6,metal)
            g:box(s*0.097, 0.13, 0.368, 0.009, 0.021, 0.078, 0xfa9033)
            for i = 1, 3 do
                g:box(s*0.021*i, 0.165, 0, 0.008, 0.001, 0.531, black)
            end
        end
    end
    g:tube(0,0.292,-0.465, 0,0.361,-0.465, 0.048,0.048,n,black)
    if level == 0 then
        g:tube(-0.055,0.33,-0.465, 0.055,0.33,-0.465, 0.02,0.02,8,metal)
        g:box(0, 0.332, -0.417, 0.044, 0.059, 0.016, accent, 0, 0.19)
    end
end

function scooter.handlebar(g, level, paint, accent)
    local n = level == 0 and 10 or 4
    for s = -1, 1, 2 do
        g:tube(s*0.066,-0.18,0, s*0.067,-0.036,0, 0.019,0.022,n,paint)
    end
    g:tube(-0.069,-0.025,0, 0.069,-0.025,0, 0.02,0.02,n,black)
    g:tube(0,0.035,0, 0,0.878,0.105, 0.033,0.026,n,paint)
    Controls.bar(g, scooter, level, 0, 0, black, accent)
    if level == 2 then return end
    Forms.guard(g, level, -0.18, 0, 0.151, 0.051, -0.94, 0.92, black)
    g:tube(0,0.052,0, 0,0.16,0.016, 0.039,0.037,n,black)
    g:tube(0,0.149,0.014, 0,0.175,0.017, 0.038,0.038,n,accent)
    g:box(0, 0.874, 0.106, 0.113, 0.062, 0.094, black, 0, 0.45)
    Lamps.head(g, scooter, level, black)
    if level == 1 then return end
    g:box(0, 0.905, 0.121, 0.09, 0.01, 0.068, rubber, 0, 0.45)
    for i = 1, 4 do
        g:box(0.015*i-0.0375, 0.911, 0.124, 0.011, 0.004, 0.022, accent, 0, 0.45)
    end
    g:tube(-0.151,0.862,0.063, -0.121,0.639,0.021, 0.005,0.005,5,accent)
    g:tube(-0.121,0.639,0.021, -0.022,0.463,0.04, 0.005,0.005,5,accent)
    g:tube(0,0.241,0.022, 0,0.536,0.059, 0.034,0.032,n,black)
    g:tube(0,0.547,0.063, 0,0.576,0.067, 0.032,0.032,n,accent)
end

return scooter
