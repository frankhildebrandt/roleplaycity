local Panels = require("games.linden.vehicles.convertibles.panels")
local profiles = require("games.linden.vehicles.convertibles.profiles")
local bumper = require("games.linden.vehicles.convertibles.bumper")
local face = Panels.face
local nickel, glass, red, grille = 0xc6ceca, 0xfff0cc, 0xd33937, 0x243b41
local spec = {
    name = "Strandhafer", category = "Küstencabrio", smooth = 42,
    halfWidth = 1.06, halfLength = 2.24, height = 1.61,
    axle = 1.345, track = 0.77, radius = 0.32,
    seatX = -0.395, seatY = 0.005, seatZ = -0.03,
    frontZ = -2.189, rearZ = 2.189, plateY = 0.412,
    lightX = 0.557, lightY = 0.663, lightZ = -2.217,
    tailX = 0.624, tailY = 0.688, tailZ = 2.213, third = {0.808,2.203,0.304,0.027},
    indicators = {{0.557,0.489,-2.2,0.14,0.045}, {0.624,0.629,2.219,0.112,0.034}},
    stripeX = 0.879, stripeY = 0.516, stripeZ = -0.18, stripeLength = 1.22,
    paint = 0x47b5ac, accent = 0xffe6b1,
}

local model = {
    spec = spec, floor = 0.174,
    screenZ = -0.935, screenY = 0.929, header = -0.515,
    shelf = 0.472, deck = 0.969, pivot = 1.155, joint = 0.576,
    wellStart = 0.797, wellEnd = 1.995,
    sections = {
        {spec.frontZ,0.738,0.693,0.781,0.796,0.777},
        {-2.094,0.834,0.729,0.824,0.838,0.819},
        {-1.755,0.893,0.758,0.871,0.875,0.863},
        {-1.345,0.902,0.779,0.91,0.908,0.915, well = true},
        {-0.935,0.879,0.787,0.928,0.929,0.94},
        {-0.232,0.879,0.773,0.901,0.891},
        {0.472,0.879,0.79,0.951,0.969,0.969},
        {0.797,0.878,0.801,0.974,0.969,0.969},
        {0.935,0.88,0.807,0.988,0.969},
        {1.345,0.908,0.818,1.012,0.969, well = true},
        {1.755,0.889,0.809,0.991,0.969},
        {1.995,0.858,0.768,0.968,0.969,0.969},
        {2.082,0.823,0.744,0.901,0.908,0.897},
        {spec.rearZ,0.736,0.7,0.823,0.829,0.812},
    },
}

-- A soft oval surround with a flat lens for the illuminated insert.
local function oval(g, x, y, z, width, height, count, color, rim)
    local last, outer, inner
    local center = {x,y,z}
    for i = 0, count do
        local angle = (z < 0 and -1 or 1)*i*2*math.pi/count
        local u, v = math.cos(angle), math.sin(angle)
        local lens = {x+width*u,y+height*v,z}
        if last then Panels.triangle(g, center, last, lens, color) end
        if rim then
            local edge = {x+(width+rim)*u,y+(height+rim)*v,z < 0 and spec.frontZ-0.002 or spec.rearZ+0.002}
            local fillet = {x+(width+rim*0.68)*u,y+(height+rim*0.68)*v,z+(z < 0 and 0.005 or -0.005)}
            if outer then
                Panels.quad(g, outer, edge, fillet, inner, nickel)
                Panels.quad(g, inner, fillet, lens, last, nickel)
            end
            outer, inner = edge, fillet
        end
        last = lens
    end
end

local function spine(g)
    local last
    local rows = profiles(model, 0)
    for i = 1, rows.index[5] do
        local row = rows[i]
        local z, y, w = row[1], row[6]+0.004, 0.031-(row[1]-spec.frontZ)*0.016
        local rib = {{w,y,z},{0,y+0.017,z}}
        if last then Panels.join(g, last, rib, nickel) end
        last = rib
    end
end

local function nose(g, level, accent)
    local n = level == 0 and 24 or 10
    oval(g, spec.lightX, spec.lightY, spec.lightZ, 0.13, 0.091, n, glass, level == 0 and 0.034)
    face(g, -2.193, {0,0.512, 0.264,0.512, 0.377,0.644, 0.336,0.688, 0,0.699}, grille)
    if level ~= 0 then return end
    spine(g)
    for i = 0, 3 do
        local y = 0.538+i*0.041
        face(g, -2.2, {0,y, 0.281+i*0.023,y, 0.289+i*0.023,y+0.013, 0,y+0.015}, nickel)
    end
    face(g, -2.203, {0,0.53, 0.053,0.615, 0,0.707}, accent)
    face(g, -2.22, {0.477,0.708, 0.623,0.723, 0.553,0.744, 0.504,0.732}, 0xffffff)
    oval(g, spec.lightX, 0.489, -2.197, 0.086, 0.032, 14, 0xe58931)
end

local function stern(g, level)
    local n = level == 0 and 24 or 10
    oval(g, spec.tailX, spec.tailY, spec.tailZ, 0.098, 0.112, n, red, level == 0 and 0.017)
    if level ~= 0 then return end
    oval(g, spec.tailX, 0.629, 2.216, 0.066, 0.022, 14, glass)
    face(g, 2.216, {0.558,0.744, 0.69,0.747, 0.651,0.78, 0.602,0.78}, 0xfa7055)
    face(g, 2.194, {0,0.675, 0.467,0.668, 0.462,0.691, 0,0.715}, nickel)
    face(g, 2.197, {0,0.644, 0.064,0.705, 0,0.743}, grille)
    g:box(0,0.808,2.184, 0.304,0.027,0.033,red)
end

function model.trim(g, level, accent)
    nose(g, level, accent)
    stern(g, level)
    for sign = -1, 1, 2 do
        bumper(g, level, sign, false, nickel, grille)
        g:box(sign*0.872,0.244,0, 0.044,0.047,1.87,nickel)
    end
    if level == 0 then
        Panels.band(g, model, 2, 13, 0.013, 0.022, accent)
        Panels.band(g, model, 2, 4, 0.038, 0.009, nickel)
    end
end

function model.decal(g, level, color)
    if level == 2 then return end
    Panels.stripe(g, spec, -0.79, -0.285, 0.374, 0.374, 0.037, color)
    Panels.stripe(g, spec, 0.013, 0.43, 0.374, 0.374, 0.037, color)
    local x = spec.stripeX + 0.004
    for i = -1, 1 do
        local z = -0.136+i*0.094
        Panels.quad(g, {x,0.392,z-0.042}, {x,0.448,z}, {x,0.392,z+0.042}, {x,0.336,z}, color)
    end
end

return model
