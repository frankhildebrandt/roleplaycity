local Panels = require("games.linden.vehicles.convertibles.panels")
local profiles = require("games.linden.vehicles.convertibles.profiles")
local face, quad = Panels.face, Panels.quad
local carbon, satin, white, red, glow = 0x171e24, 0x56636c, 0xd9f1f5, 0xd62531, 0xff6a50
local amber = 0xff9a2b

-- Two light blades sit above deep air ducts. The splitter reaches out below the number plate.
local function nose(g, s, level, accent)
    local z = s.frontZ+0.007
    face(g, z-0.004, {0,0.098, 0.77,0.098, 0.785,0.15, 0.785,0.3, 0.5,0.27, 0.36,0.42, 0,0.42}, carbon)
    face(g, z-0.008, {0.36,0.51, 0.45,0.478, 0.75,0.486, 0.783,0.545, 0.74,0.572}, carbon)
    face(g, s.lightZ, {0.49,0.516, 0.54,0.5, 0.735,0.506, 0.752,0.548, 0.7,0.556}, white)
    g:box(0,0.079,z+0.05, 1.7,0.022,0.25,carbon)
    if level ~= 0 then return end
    face(g, z-0.018, {0.4,0.512, 0.72,0.56, 0.7,0.566}, white)
    face(g, z-0.012, {0.756,0.3, 0.772,0.3, 0.772,0.4, 0.756,0.4}, amber)
    for i = 0, 2 do
        local y = 0.14+i*0.042
        face(g, z-0.01, {0.4,y, 0.76,y+0.012, 0.76,y+0.02, 0.4,y+0.008}, satin)
    end
    g:box(0,0.094,z-0.07, 1.62,0.008,0.012,accent)
    face(g, z-0.012, {0,0.455, 0.052,0.492, 0.03,0.492, 0,0.47}, satin)
end

-- One light bar spans the tail above the plate, the tailpipes and a finned diffuser.
local function stern(g, s, level, accent)
    local z = s.rearZ-0.007
    face(g, z+0.006, {0,0.69, 0.86,0.7, 0.875,0.82, 0,0.838}, carbon)
    face(g, s.tailZ-0.004, {0,0.756, 0.52,0.756, 0.7,0.73, 0.84,0.735, 0.845,0.79, 0.7,0.798, 0,0.774}, red)
    face(g, z+0.004, {0,0.098, 0.8,0.098, 0.83,0.27, 0.6,0.3, 0.42,0.455, 0,0.455}, carbon)
    g:box(0,0.886,z-0.02, 1.66,0.022,0.13,carbon,0,0.12)
    if level ~= 0 then return end
    face(g, s.tailZ, {0,0.762, 0.52,0.762, 0.7,0.742, 0.83,0.746, 0.83,0.757, 0.7,0.754, 0,0.769}, glow)
    for side = -1, 1, 2 do
        g:tube(side*0.34,0.365,z-0.02, side*0.34,0.365,z+0.045, 0.058,0.056,16,satin)
        g:tube(side*0.34,0.365,z+0.044, side*0.34,0.365,z+0.047, 0.046,0.046,16,0x0c1013)
        for i = 1, 3 do g:box(side*(0.16+i*0.17),0.15,z-0.02, 0.012,0.13,0.17,satin) end
        g:box(side*0.72,0.2,z+0.006, 0.05,0.02,0.012,red)
    end
    face(g, z+0.012, {0,0.6, 0.052,0.637, 0.03,0.637, 0,0.615}, satin)
end

-- The duct behind the door feeds the engine. A blade in the accent colour splits it.
local function flank(g, s, level, paint, accent)
    local x = s.stripeX+0.004
    quad(g, {x,0.33,0.43}, {x,0.66,0.47}, {x+0.03,0.76,0.72}, {x+0.03,0.36,0.78}, carbon)
    for side = -1, 1, 2 do g:box(side*0.955,0.115,0, 0.12,0.06,1.72,carbon) end
    if level ~= 0 then return end
    quad(g, {x+0.006,0.44,0.44}, {x+0.006,0.49,0.446}, {x+0.036,0.575,0.77}, {x+0.036,0.53,0.77}, accent)
    for side = -1, 1, 2 do g:box(side*1.012,0.138,0, 0.012,0.012,1.68,accent) end
end

-- The lower edge of both bumpers rises towards the ends of the car.
local function apron(g, model, level, first, finish)
    local rows = profiles(model, level)
    local from, to = rows.index[first], rows.index[finish]
    local wheel = math.min(math.abs(rows[from][1]), math.abs(rows[to][1]))
    local last
    for i = from, to do
        local z, w = rows[i][1], rows[i][2]
        local y = 0.15+0.3*(math.abs(z)-wheel)
        local line = {{w-0.041,model.floor,z}, {w+0.004,y,z}}
        if last then Panels.join(g, last, line, carbon) end
        last = line
    end
end

return function(g, model, level, paint, accent)
    local s = model.spec
    apron(g, model, level, 1, 3)
    apron(g, model, level, 10, 12)
    nose(g, s, level, accent)
    stern(g, s, level, accent)
    flank(g, s, level, paint, accent)
end
