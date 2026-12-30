local T = {}
local pi, sin, cos = math.pi, math.sin, math.cos
local gold, white, ink, silver = 0xe7bd74, 0xfff1de, 0x192331, 0xbfcbd7

local function cord(mesh, steps, path, radius, color, sides)
    local last = path(0)
    for i = 1, steps do
        local point = path(i/steps)
        mesh:tube(last, point, radius, color, nil, sides or 5)
        last = point
    end
end

function T.pin(m, far, cloth, shade)
    m:box(96, 51, 0, 5, 23, 26, shade)
    m:tube({99, 44, -15}, {99, 60, 16}, 2, gold)
    m:oval(99, 60, 16, 3, 5, 5, white)
end

function T.buckle(m)
    m:box(0, 58, -122, 42, 18, 5, gold)
    m:box(0, 58, -125, 35, 12, 3, ink)
    m:box(-6, 58, -127, 24, 3, 2, gold)
end

function T.flower(m, far, cloth, shade, seam)
    for i = 0, 7 do
        local a = i*pi/4
        m:oval(-95, 78+17*sin(a), 17*cos(a), 10, 13, 13, i%2 == 0 and seam or cloth, far and 5 or 10)
    end
    m:oval(-103, 78, 0, 8, 11, 11, gold)
end

function T.pearls(m, far)
    for i = -10, 10 do
        local a = i*.106
        m:oval(97*sin(a), 59+23*math.abs(a), -125*cos(a), 5, 5, 5, white, far and 5 or 8)
    end
    m:oval(0, 66, -131, 12, 17, 7, gold)
end

function T.comb(m, far, cloth, shade, seam)
    for i = -5, 5 do
        local a = i*.24
        m:tube({0, 44+97*cos(a), 110*sin(a)}, {0, 44+157*cos(a), 160*sin(a)}, 13,
               i%2 == 0 and seam or silver, 1, far and 4 or 8)
    end
end

function T.diamonds(m, far, cloth, shade, seam, accent)
    for i = -3, 3 do
        local a = i*.28
        local x, z = 96*sin(a), -123*cos(a)
        m:oval(x, 56-z*.08, z, 10, 13, 9, i%2 == 0 and accent or seam, 4)
    end
end

function T.slot(m, far, cloth)
    m:box(0, 64, -122, 60, 14, 4, ink)
    for i = -3, 3 do m:oval(i*7, 64, -125, 2, 2, 2, cloth, 6) end
    m:box(21, 64, -126, 8, 17, 4, silver)
end

function T.knots(m, far, cloth, shade, seam)
    for s = -1, 1, 2 do
        m:oval(59*s, 141, 0, 28, 21, 25, shade)
        m:oval(68*s, 162, 0, 31, 31, 32, cloth)
        m:oval(74*s, 171, -9, 21, 19, 25, seam)
    end
end

function T.rings(m, far, cloth, shade)
    for s = -1, 1, 2 do
        for z = -21, 21, 21 do
            m:tube({86*s, 78, z}, {95*s, 78, z}, 6, silver)
            m:tube({95*s, 78, z}, {96*s, 78, z}, 4, shade)
        end
    end
end

function T.stem(m, far, cloth, shade)
    m:tube({34, 144, -8}, {39, 165, -12}, 7, shade, 5)
end

function T.braid(m, far, cloth, shade, seam)
    for s = -1, 1, 2 do
        cord(m, far and 45 or 128, function(t)
            local a = t*pi*2
            local r = s*3*cos(15*a)
            return {(96+r)*sin(a), 56+9*cos(a)+s*6*sin(15*a), -(123+r)*cos(a)}
        end, 3.8, s == 1 and seam or shade, far and 3)
    end
end

function T.ears(m, far, cloth, shade, seam)
    for s = -1, 1, 2 do
        m:oval(93*s, 21, 5, 17, 49, 39, cloth)
        m:oval(105*s, 16, 4, 9, 34, 29, shade)
        m:tube({96*s, -21, 0}, {92*s, -63, 5}, 4, seam)
        m:oval(92*s, -65, 5, 9, 13, 9, seam)
    end
end

function T.bolts(m, far, cloth, shade, seam, accent)
    for i = -1, 1 do
        m:box(16*i, 79, -117, 7, 27, 8, accent, -.45)
    end
end

function T.vents(m, far, cloth, shade, seam)
    for s = -1, 1, 2 do
        for i = 0, 2 do
            m:oval(99*s, 85+i*9, -35+i*31, 7, 6, 18, ink)
        end
        m:tube({36*s, 98, -110}, {36*s, 151, -42}, 7, seam)
        m:tube({36*s, 151, -42}, {29*s, 148, 57}, 7, seam, 3)
    end
end

function T.guard(m, far, cloth, shade)
    for s = -1, 1, 2 do
        m:box(97*s, 65, 3, 14, 38, 40, shade)
        m:tube({97*s, 65, 3}, {109*s, 65, 3}, 13, silver)
        m:box(110*s, 65, 3, 3, 5, 20, ink)
    end
    m:box(0, 91, -120, 53, 20, 10, ink)
    m:box(0, 91, -126, 41, 12, 4, 0xf3ee97)
end

function T.tape(m, far)
    for i = -3, 3 do
        local a = i*.32
        m:tube({96*sin(a), 53+10*cos(a), -122*cos(a)}, {97*sin(a), 62+10*cos(a), -123*cos(a)}, 5, white)
    end
end

function T.rosette(m, far, cloth, shade)
    m:oval(0, 111, -172, 26, 26, 6, shade, 12)
    m:oval(0, 111, -178, 19, 19, 4, white)
    m:oval(0, 111, -182, 11, 11, 3, gold)
end

function T.bow(m, far, cloth, shade)
    for s = -1, 1, 2 do
        m:tube({95, 55, 0}, {96, 58, 35*s}, 6, shade, 18, 6)
    end
    m:box(97, 55, 0, 19, 22, 14, gold)
end

function T.buttons(m)
    for i = 0, 2 do m:oval(0, 59+i*12, -121, 5, 5, 5, white) end
end

function T.silk(m, far, cloth, shade, seam)
    for i = 0, 1 do
        m:tube({-96, 52, 4}, {-142-i*32, 63, 42-i*39}, 8, i == 0 and shade or seam, 14, 5)
    end
    m:oval(-99, 54, 4, 14, 14, 14, seam)
end

function T.tails(m, far, cloth, shade)
    m:oval(0, 42, 123, 19, 15, 15, shade)
    for s = -1, 1, 2 do
        m:tube({0, 42, 122}, {26*s, 13, 137}, 9, cloth, 14, 5)
        m:tube({26*s, 13, 137}, {36*s, -45+s*15, 128}, 14, cloth, 2, 5)
    end
end

function T.shell(m)
    for i = -3, 3 do
        m:tube({0, 52, -124}, {i*6, 77-i*i, -122}, 1.6, white, 4)
    end
end

function T.spiral(m, far)
    cord(m, far and 60 or 150, function(t)
        local a = t*6*pi
        local u = 177*t
        local w = 98-74*t*t-24*t
        return {39*t*t+w*sin(a), 62+u+.1*w*cos(a), 8*t*t-w*1.25*cos(a)}
    end, 5, gold)
end

function T.rod(m)
    m:tube({0, 199, 0}, {0, 242, 0}, 6, gold, 2)
    m:oval(0, 240, 0, 10, 10, 10, white)
end

return T
