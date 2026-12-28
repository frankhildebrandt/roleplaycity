local Cab = require("games.linden.vehicles.transit.cab")
local quad = require("games.linden.vehicles.surfaces").quad
local rail, trim, floor = 0xffb526, 0x223238, 0x526265
local fabric, shellColor = 0x236182, 0x163b50

-- Leave a clear low aisle between the two wheel housings.
local function floorPan(g, bus, near)
    g:box(0,0.335,-0.063, 0.984,0.125,7.953,floor)
    g:box(0,0.334,-3.365, 2.217,0.13,1.345,floor)
    g:box(0,0.334,0, 2.217,0.13,3.33,floor)
    g:box(0,0.334,3.324, 2.217,0.13,1.26,floor)
    g:box(bus.seatX,0.549,-3.375, 0.914,0.309,1.348,trim)
    g:box(0,0.642,3.351, 2.225,0.605,1.32,floor)
    for s = -1, 1, 2 do
        for axle = -1, 1, 2 do
            local x, z = s*0.798, axle*bus.axle
            g:box(x,0.919,z, 0.626,0.052,1.034,trim)
            g:box(s*0.482,0.631,z, 0.049,0.574,1.028,trim)
            if near then
                for a = -1, 1, 2 do g:box(x,0.642,z+a*0.496, 0.62,0.598,0.041,trim) end
            end
        end
    end
    if not near then return end
    for i = 1, 2 do
        local z, y = 2.027+i*0.264, 0.397+i*0.18
        g:box(0,y-0.09,z, 0.922,0.18,0.271,floor)
        g:box(0,y,z-0.121, 0.896,0.013,0.025,rail)
    end
    g:box(0,0.948,2.71, 0.9,0.015,0.032,rail)
end

-- Each row specifies backrest height, half-width, rake offset and upholstery.
local profile = {
    {0.379,0.199,0.093}, {0.854,0.203,0.15,fabric}, {0.899,0.203,0.155,0x68b8b0},
    {0.969,0.151,0.163,shellColor},
}

local function seat(g, x, y, z)
    g:box(x,y+0.19,z, 0.094,0.376,0.205,trim)
    g:box(x,y+0.397,z-0.028, 0.407,0.09,0.397,fabric)
    local a, b, c, d
    for _, row in ipairs(profile) do
        local h, w, v = y+row[1], row[2], z+row[3]
        local p, q = {x-w,h,v}, {x+w,h,v}
        local r, t = {x+w,h,v+0.089}, {x-w,h,v+0.089}
        if a then
            quad(g, a,p,q,b,row[4])
            quad(g, b,q,r,c,shellColor)
            quad(g, c,r,t,d,row[4])
            quad(g, d,t,p,a,shellColor)
        end
        a, b, c, d = p, q, r, t
    end
    quad(g, a,d,c,b,shellColor)
end

-- Four pairs on the left leave space opposite for a second doorway.
local function passengers(g, near)
    for i = 0, 3 do
        local z = -1.12+i*0.777
        if near then
            seat(g, -0.864, 0.399, z)
            seat(g, -0.428, 0.399, z)
            if i < 2 then seat(g, 0.857, 0.399, z) end
        else
            g:box(-0.644,1.072,z+0.163, 0.822,0.55,0.094,fabric)
            if i < 2 then g:box(0.857,1.072,z+0.163, 0.399,0.55,0.094,fabric) end
        end
    end
    for s = -1, 1, 2 do
        if near then
            for i = 0, 2 do seat(g, s*0.826, 0.945, 2.179+i*0.734) end
            seat(g, s*0.277, 0.945, 3.647)
        else
            g:box(s*0.826,1.61,2.34, 0.4,0.55,0.089,fabric)
            g:box(s*0.557,1.61,3.795, 1.014,0.55,0.089,fabric)
        end
    end
end

local function handrails(g, near)
    for s = -1, 1, 2 do
        local x = s == 1 and 0.507 or -0.19
        g:box(x,2.223,-0.288, 0.036,0.036,5.336,rail)
        for _, z in ipairs({-2.773, -1.633, 0.147, 1.558}) do
            g:box(x,1.381,z, 0.036,1.966,0.036,rail)
            if near then
                g:box(x,1.365,z, 0.052,0.116,0.054,trim)
                g:box(x,1.382,z-0.025, 0.038,0.042,0.023,0xd94627)
            end
        end
        if near then
            for i = 0, 3 do
                local z = -1.19+i*0.762
                g:box(x,2.121,z, 0.027,0.214,0.034,trim)
                g:box(x,2.016,z, 0.034,0.032,0.152,rail)
            end
            g:box(s*0.723,2.321,0.1, 0.113,0.064,7.09,trim)
            for i = -1, 1 do
                g:box(s*0.723,2.287,0.1+2.35*i, 0.079,0.013,1.81,0x18e1dec6)
            end
        end
    end
end

local function console(g, bus, paint)
    Cab.controls(g, bus, paint)
    Cab.radio(g, -0.074,1.408,-3.868)
    g:box(-0.109,0.953,-3.863, 0.337,0.506,0.286,trim)
    g:box(-0.084,1.247,-3.87, 0.368,0.111,0.374,floor)
    g:box(0.103,1.362,-3.817, 0.105,0.257,0.134,rail)
    g:box(0.16,1.409,-3.819, 0.014,0.109,0.107,trim)
    g:box(0.17,1.425,-3.819, 0.011,0.043,0.083,0x0153b8a4)
    for i = 1, 3 do
        g:box(-0.218+0.064*i,1.308,-3.744, 0.047,0.026,0.057,i < 3 and rail or 0xda5b39)
    end
end

return function(g, bus, paint, near)
    floorPan(g, bus, near)
    Cab.seat(g, bus, bus.seatX, rail, near)
    g:box(0,0.715,-4.01, 2.157,0.677,0.076,trim)
    g:box(-0.545,0.927,-3.993, 1.085,0.483,0.167,trim)
    g:box(-0.513,1.285,-3.975, 1.159,0.255,0.243,trim)
    g:box(-0.615,1.021,-2.761, 0.861,1.246,0.062,trim)
    passengers(g, near)
    handrails(g, near)
    if near then console(g, bus, paint) end
end
