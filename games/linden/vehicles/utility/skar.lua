local Panels = require("games.linden.vehicles.utility.panels")
local Inserts = require("games.linden.vehicles.utility.inserts")
local bar, face = Panels.bar, Panels.face
local black, silver, lens = 0x15212a, 0xa2b4ba, 0xdef4f6
local red, glow = 0x8e1927, 0xf03b3a

-- The two climbing strokes of the badge repeat in the daytime lights.
local function front(g, car, s, accent)
    local f, z = -car.bodyZ-0.006, car.lightZ
    face(g,s,f, black, 0,0.583, 0.348,0.583, 0.493,0.882, 0,0.882)
    face(g,s,f, black, 0.369,0.595, 0.834,0.555, 0.837,0.883, 0.511,0.883)
    for i = 0, 3 do
        local y = 0.626+i*0.058
        face(g,s,f-0.004, 0x45535d, 0.086,y, 0.352+i*0.028,y+0.009,
             0.361+i*0.028,y+0.024, 0.086,y+0.015)
    end
    face(g,s,f-0.009, accent, 0,0.698, 0.078,0.774, 0.078,0.811, 0,0.735)
    face(g,s,z, lens, 0.513,0.826, 0.817,0.85, 0.835,0.88, 0.535,0.858)
    face(g,s,z, lens, 0.777,0.729, 0.799,0.729, 0.817,0.85, 0.792,0.848)
    bar(g,s,z, 0xe59a48, 0.562,0.684, 0.746,0.7)
    face(g,s,car.frontZ-0.003, black, 0.51,0.396, 0.8,0.396, 0.8,0.526, 0.59,0.526)
    bar(g,s,car.frontZ-0.005, silver, 0.61,0.48, 0.774,0.501)
end

local function rear(g, car, s, accent)
    local z = car.tailZ
    face(g,s,z-0.009, red, 0.311,0.845, 0.833,0.732, 0.833,0.893, 0.367,0.893)
    face(g,s,z, glow, 0.756,0.75, 0.79,0.75, 0.822,0.851, 0.787,0.851)
    bar(g,s,z, silver, 0.581,0.721, 0.71,0.748)
    face(g,s,z, accent, 0,0.813, 0.067,0.875, 0.067,0.899, 0,0.841)
    bar(g,s,car.rearZ+0.003, red, 0.609,0.472, 0.792,0.502)
    bar(g,s,car.rearZ+0.003, silver, 0.542,0.382, 0.772,0.446)
    bar(g,s,car.rearZ+0.005, black, 0.556,0.39, 0.758,0.438)
end

return function(g, car, level, accent)
    if level ~= 2 then
        g:box(0,0.807,car.bodyZ+0.009, 1.674,0.21,0.022, black)
        g:box(0,0.736,-car.bodyZ-0.002, 1.674,0.289,0.007, black)
    end
    for s = -1, 1, 2 do
        local x,y,z = car.lightX,car.lightY,car.lightZ
        if level ~= 2 then
            g:box(s*x,y,z+0.014, 0.266,0.089,0.026, 0x45535d)
        end
        Inserts.lens(g, s, level, lens, x,y,z, 0.234,0.062,0.015)
        x,y,z = car.tailX,car.tailY,car.tailZ
        Inserts.lens(g, s, level, glow, x,y,z, 0.226,0.074,0.017)
        if level ~= 2 then
            Panels.corner(g, car, level, s, -1, lens, 0.866,0.877,0.167)
            Panels.corner(g, car, level, s, 1, glow, 0.867,0.882,0.233)
            face(g,s,-car.bodyZ-0.009, accent, 0.337,0.582, 0.363,0.582, 0.514,0.882, 0.487,0.882)
            face(g,s,z, glow, 0.116,0.864, 0.822,0.851, 0.822,0.885, 0.131,0.887)
        end
        if level == 0 then
            front(g, car, s, accent)
            rear(g, car, s, accent)
        end
    end
    if level ~= 0 then return end
    for _, z in ipairs({car.frontZ, car.rearZ}) do
        g:box(0,0.349,z*0.994, 0.972,0.073,0.041, silver, 0,z*0.096)
    end
    g:box(0,0.695,car.bodyZ+0.015, 0.431,0.029,0.038, accent)
end
