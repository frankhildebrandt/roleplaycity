local Panels = require("games.linden.vehicles.convertibles.panels")
local bumper = require("games.linden.vehicles.convertibles.bumper")
local profiles = require("games.linden.vehicles.convertibles.profiles")
local face = Panels.face
local ink, satin, white, red = 0x18202a, 0x53616b, 0xd6f3f5, 0xda2935
local spec = {
    name = "Sielbrand", category = "Sportroadster", smooth = 33,
    halfWidth = 1.07, halfLength = 2.06, height = 1.53,
    axle = 1.24, track = 0.79, radius = 0.33,
    seatX = -0.40, seatY = -0.065, seatZ = 0.135,
    frontZ = -2.026, rearZ = 2.026, plateY = 0.378,
    lightX = 0.54, lightY = 0.554, lightZ = -2.04,
    tailX = 0.565, tailY = 0.655, tailZ = 2.04, third = {0.822,2.01,0.46,0.023},
    indicators = {{0.679,0.541,-2.039,0.03,0.06}, {0.672,0.65,2.043,0.045,0.06}},
    stripeX = 0.896, stripeY = 0.485, stripeZ = -0.064, stripeLength = 1.176,
    paint = 0xe94e27, accent = 0x263346,
}

local model = {
    spec = spec, sport = true, floor = 0.105,
    screenZ = -0.82, screenY = 0.853, header = -0.335,
    shelf = 0.575, deck = 0.908, pivot = 0.981, joint = 0.535,
    wellStart = 0.736, wellEnd = 1.717,
    sections = {
        {spec.frontZ,0.735,0.54,0.631,0.636,0.61},
        {-1.934,0.844,0.61,0.717,0.692,0.636},
        {-1.66,0.915,0.72,0.808,0.77,0.708},
        {-1.24,0.934,0.791,0.849,0.823,0.785, well = true},
        {-0.82,0.896,0.737,0.865,0.853,0.855},
        {-0.14,0.896,0.708,0.825,0.818},
        {0.575,0.896,0.779,0.917,0.908,0.908},
        {0.736,0.912,0.8,0.95,0.908,0.908},
        {0.82,0.923,0.81,0.964,0.908},
        {1.24,0.95,0.839,0.981,0.908, well = true},
        {1.66,0.92,0.779,0.944,0.908},
        {1.717,0.91,0.772,0.931,0.908,0.908},
        {1.965,0.837,0.74,0.84,0.832,0.84},
        {spec.rearZ,0.766,0.692,0.776,0.786,0.788},
    },
}

-- A swept upper blade meets the amber marker at the outside corner.
local function nose(g, level, accent)
    face(g, -2.03, {0.332,0.57, 0.432,0.486, 0.679,0.497, 0.717,0.591, 0.64,0.63}, ink)
    face(g, spec.lightZ, {0.398,0.58, 0.442,0.517, 0.646,0.521, 0.666,0.595}, white)
    face(g, -2.031, {0,0.177, 0.456,0.177, 0.369,0.349, 0.272,0.313, 0,0.308}, ink)
    face(g, -2.031, {0.47,0.21, 0.689,0.217, 0.725,0.447, 0.561,0.433}, ink)
    if level ~= 0 then return end
    face(g, -2.042, {0.35,0.576, 0.654,0.594, 0.69,0.616}, 0xf6ffff)
    face(g, -2.036, {0.655,0.511, 0.677,0.509, 0.7,0.573, 0.682,0.573}, 0xf79128)
    face(g, -2.038, {0.487,0.228, 0.673,0.232, 0.683,0.267, 0.522,0.274}, accent)
    face(g, -2.038, {0.54,0.304, 0.697,0.3, 0.696,0.32, 0.55,0.33}, satin)
    for i = 1, 2 do
        local y = 0.193+i*0.044
        face(g, -2.038, {0,y, 0.423-i*0.026,y, 0.415-i*0.026,y+0.013, 0,y+0.013}, satin)
    end
    face(g, -2.036, {0.275,0.324, 0.36,0.357, 0.326,0.43, 0.275,0.431}, ink)
    face(g, -2.034, {0,0.472, 0.086,0.52, 0,0.507}, accent)
    bumper(g, level, -1, true, ink)
end

local function louvers(g)
    local rows = profiles(model, 0)
    local function rib(i)
        local row = rows[i]
        local w = 0.581+0.039*(row[1]+1.66)/0.42
        local y = row[5]+(row[6]-row[5])*0.73
        local edge = y+(row[5]-y)*(w-0.43)/(0.744-0.43)
        return {{w,edge+0.005,row[1]}, {0.43,y+0.005,row[1]}}
    end
    for i = rows.index[4]-3, rows.index[4]-1 do
        local a, b = rib(i), rib(i+1)
        local function slat(t, lift)
            local line = {}
            for j = 1, 2 do
                local u, v = a[j], b[j]
                line[j] = {u[1]+t*(v[1]-u[1]), u[2]+t*(v[2]-u[2])+lift, u[3]+t*(v[3]-u[3])}
            end
            return line
        end
        Panels.join(g, a, b, ink)
        Panels.join(g, slat(0.29,0.003), slat(0.59,0.012), satin)
    end
end

local function hoops(g)
    local last
    local function rib(x, y, u, v)
        local row = {{u,v,0.604},{x,y,0.604},{x,y,0.67},{u,v,0.67},{u,v,0.604}}
        if last then Panels.join(g, last, row, satin) end
        last = row
    end
    rib(0.161,0.908,0.225,0.908)
    for sign = -1, 1, 2 do
        local center = 0.4+sign*0.112
        for i = 0, 4 do
            local a = math.pi*(i-2+2*sign)/8
            local x, y = math.sin(a), math.cos(a)
            rib(center+0.105*x, 1.135+0.105*y, center+0.045*x, 1.135+0.045*y)
        end
    end
    rib(0.639,0.908,0.575,0.908)
end

local function stern(g, level, accent)
    face(g, 2.031, {0,0.605, 0.666,0.567, 0.733,0.724, 0,0.69}, ink)
    face(g, spec.tailZ, {0.175,0.652, 0.669,0.597, 0.704,0.699, 0.405,0.689}, red)
    face(g, 2.03, {0,0.106, 0.71,0.106, 0.736,0.31, 0.43,0.28, 0,0.262}, ink)
    if level ~= 0 then return end
    face(g, 2.042, {0.206,0.662, 0.693,0.691, 0.699,0.699}, 0xff7350)
    face(g, 2.04, {0.517,0.601, 0.646,0.586, 0.65,0.604}, white)
    face(g, 2.038, {0.006,0.609, 0.069,0.65, 0.006,0.637}, accent)
    g:box(0,0.822,1.995, 0.46,0.023,0.026,red)
    for sign = -1, 1, 2 do
        local x = sign*0.574
        g:tube(x,0.217,2.025, x,0.217,2.051, 0.079,0.068,16,satin)
        g:tube(x,0.217,2.05, x,0.217,2.053, 0.053,0.052,16,0x101419)
        g:box(sign*0.323,0.185,2.027, 0.03,0.131,0.048,accent)
    end
end

function model.trim(g, level, accent)
    nose(g, level, accent)
    stern(g, level, accent)
    if level > 0 then return end
    louvers(g)
    hoops(g)
    Panels.band(g, model, 1, 2, 0.013, 0.024, 0xf79128)
    Panels.band(g, model, 12, 14, 0.021, 0.033, red)
    for sign = -1, 1, 2 do
        g:box(sign*0.873,0.151,0, 0.087,0.083,1.655,ink)
        g:box(sign*0.918,0.18,0, 0.011,0.02,1.621,accent)
    end
    Panels.quad(g, {0.9,0.368,-0.718}, {0.9,0.63,-0.768},
                    {0.9,0.605,-0.677}, {0.9,0.43,-0.693}, ink)
end

function model.decal(g, level, color)
    if level == 2 then return end
    Panels.stripe(g, spec, -0.652, 0.32, 0.33, 0.34, 0.033, color)
    Panels.stripe(g, spec, 0.32, 0.524, 0.34, 0.378, 0.033, color)
    if level == 0 then Panels.stripe(g, spec, -0.531, 0.298, 0.379, 0.395, 0.009, color) end
end

return model
