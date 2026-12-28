local Panels = require("games.linden.vehicles.utility.panels")
local bar, face = Panels.bar, Panels.face
local rubber, iron, chrome = 0x182329, 0x566268, 0xced3ca
local lens, amber, red = 0xeae6cd, 0xfda72a, 0xd53929

local function grille(g, car, s, accent)
    local f = car.lightZ
    bar(g,s,f, chrome, 0.565,0.94, 0.821,0.966)
    bar(g,s,f, chrome, 0.821,0.735, 0.854,0.966)
    for i = 0, 3 do
        local x = 0.156+i*0.095
        face(g,s,f+0.006, iron, x,0.708, x+0.041,0.708, x+0.008,0.961, x-0.033,0.961)
    end
    bar(g,s,f, rubber, 0,0.754, 0.117,0.927)
    face(g,s,f-0.003, chrome, 0,0.776, 0.062,0.776, 0.104,0.815, 0,0.815)
    g:box(s*0.434,0.516,car.frontZ-0.001, 0.091,0.14,0.031, accent)
    g:box(s*0.434,0.516,car.frontZ-0.012, 0.048,0.087,0.022, rubber)
    bar(g,s,car.frontZ-0.002, rubber, 0.596,0.468, 0.856,0.591)
    bar(g,s,car.frontZ-0.005, lens, 0.647,0.491, 0.805,0.562)
end

local function gate(g, car, s)
    local z = car.tailZ
    bar(g,s,z, amber, 0.672,0.941, 0.865,0.986)
    bar(g,s,z, red, 0.673,0.694, 0.863,0.73)
    bar(g,s,z, red, 0.865,0.743, 0.881,0.99)
    bar(g,s,car.bodyZ+0.002, rubber, 0.625,0.66, 0.637,1.016)
    bar(g,s,car.bodyZ+0.003, iron, 0.271,0.692, 0.556,0.71)
    bar(g,s,car.rearZ+0.003, red, 0.618,0.501, 0.822,0.553)
    g:box(s*0.414,0.676,car.bodyZ+0.017, 0.139,0.042,0.044, rubber)
end

return function(g, car, level, accent)
    local f,z = car.lightZ, car.tailZ
    bar(g,1,f+0.029, rubber, -0.886,0.676, 0.886,1.005)
    for s = -1, 1, 2 do
        local x,y = car.lightX,car.lightY
        bar(g,s,f, lens, x-0.121,y-0.046, x+0.121,y+0.046)
        x,y = car.tailX,car.tailY
        bar(g,s,z, red, x-0.094,y-0.054, x+0.094,y+0.054)
        if level ~= 2 then
            Panels.corner(g, car, level, s, -1, amber, 0.769,0.798,0.119)
            Panels.corner(g, car, level, s, 1, red, 0.898,0.919,0.124)
            g:box(s*car.lightX,0.85,f+0.022, 0.335,0.291,0.04, iron)
            g:box(s*x,0.84,z-0.023, 0.245,0.339,0.042, rubber)
            bar(g,s,f, amber, 0.569,0.739, 0.814,0.791)
            bar(g,s,f+0.003, accent, 0,0.807, 0.493,0.856)
            bar(g,s,z, chrome, 0.673,0.744, 0.863,0.803)
        end
        if level == 0 then
            grille(g, car, s, accent)
            gate(g, car, s)
        end
    end
    if level ~= 0 then return end
    face(g,1,f-0.003, chrome, -0.07,0.83, 0.012,0.83, 0.012,0.908, -0.013,0.89)
    face(g,1,f-0.003, chrome, 0.029,0.83, 0.085,0.83, 0.047,0.867, 0.029,0.88)
    g:box(0,0.938,car.bodyZ+0.012, 0.43,0.089,0.038, rubber)
    g:box(0,0.957,car.bodyZ+0.035, 0.292,0.022,0.026, chrome)
    g:box(0,0.398,car.frontZ+0.023, 1.198,0.103,0.07, iron, 0,-0.36)
    g:box(0,0.377,car.rearZ-0.013, 0.93,0.069,0.062, iron)
end
