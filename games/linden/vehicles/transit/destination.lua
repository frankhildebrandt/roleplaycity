local face = require("games.linden.vehicles.transit.bodywork").face
local lens = require("games.linden.vehicles.transit.frames").lens
local sign = require("games.linden.vehicles.transit.signs")
local amber, dark = 0x01df9227, 0x0b191d

-- The far body has a shallower header. Place the lettering just outside each fascia.
return function(g, level, display)
    if level == 2 and not display then
        sign(g, "7", 0.789,2.491,-4.111, 0.223,amber)
        face(g, -0.143,2.491,-4.111, 1.414,0.088,0x01a76b20)
        return
    end
    local number = display and display.number or "7"
    local name = display and display.name or "WESTHAFEN"
    local front = level == 2 and -4.077 or -4.116
    local rear = level == 2 and 4.167 or 4.179
    if level == 0 or not display then
        lens(g, 0,2.496,front, 1.933,0.289,0.043,dark)
        lens(g, 0.701,2.504,rear, 0.346,0.257,0.036,dark)
    else
        face(g, 0,2.496,front, 1.933,0.289,dark)
        face(g, 0.701,2.504,rear, 0.346,0.257,dark)
    end
    sign(g, number, 0.789,2.491,front-0.008, 0.223,amber,nil,0.28)
    sign(g, name, display and -0.189 or -0.143,2.491,front-0.008, 0.193,amber,nil,display and 1.38)
    face(g, 0.619,2.489,front-0.007, 0.012,0.205,0x80552c)
    sign(g, number, 0.701,2.507,rear+0.007, 0.193,amber,nil,0.287)
    if level == 0 then
        g:box(1.151,2.486,-1.944, 0.065,0.248,1.66,dark)
    elseif display then
        face(g, 1.1835,2.486,-1.944, 1.66,0.248,dark,1)
    else
        return
    end
    sign(g, number, 1.189,2.486,-1.282, 0.18,amber,1,0.262)
    sign(g, name, 1.189,2.486,display and -2.104 or -2.047, 0.161,amber,1,display and 1.19)
end
