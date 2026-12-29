local Parts = require("games.linden.character.accessories.salzgold.parts")
local Armwear = require("games.linden.character.armwear")
local length = require("games.linden.character.armwear.length")
local sin, cos, pi = math.sin, math.cos, math.pi
local gold, light, bronze = 0xd99a48, 0xffe6a3, 0x935027
local black, steel, ice = 0x171820, 0x8497a4, 0xe7f5ff

local function strap(mesh, r, fit, w, leather, lining)
    mesh:loft({
        {-w, r-3.4, r-3.4}, {-w, r, r, lining}, {1-w, r+.6, r+.6, lining},
        {w-1, r+.6, r+.6, leather}, {w, r, r, lining}, {w, r-3.4, r-3.4, lining},
        {-w, r-3.4, r-3.4, black},
    }, 48, fit)
end

-- Twelve o'clock follows the strap. A separate small seconds dial sits at six.
local function watch(mesh, r, fit, at)
    strap(mesh, r, fit, 9.5, 0x512c28, 0x2d1f24)
    for sign = -1, 1, 2 do
        local x = sign*16
        mesh:tube(at(pi-sign*19/r, -10, 0), at(pi-sign*19/r, 10, 0), 2.4, bronze, nil, 10)
        for y = -10, 10, 20 do
            mesh:tube({x, y, r+1}, at(pi-sign*19/r, y, 0), 2.8, gold, 2.2, 8)
        end
        for i = 0, 3 do
            local a = pi + sign*(23+4*i)/r
            for y = -7, 7, 14 do
                mesh:tube(at(a, y, .7), at(a+sign*2/r, y, .7), .48, light, nil, 4)
            end
        end
    end
    local function point(x, y, out) return {x, y, r+out} end
    Parts.plate(mesh, point, {
        {-1.6, 0, 0}, {-1.6, 17, 13, bronze}, {1.5, 18.4, 14.8, gold},
        {3.8, 18.4, 14.8, bronze}, {4.8, 17.6, 14, light}, {4.8, 16.4, 12.8, gold},
        {6, 15.6, 12, light}, {6, 14, 10.4, bronze}, {5, 13.5, 9.9, light}, {5, 0, 0, 0x102452},
    })
    mesh:tube(point(0, -14, 2), point(0, -16.3, 2), 2.5, gold, 2.7, 12)
    mesh:oval(0, -16.5, r+2, 2.2, 1.25, 2.2, 0x185891, 10)
    mesh:tube(point(-7, 0, 5), point(-7, 0, 5.32), 3.32, gold, 3.28, 16)
    mesh:tube(point(-7, 0, 5.32), point(-7, 0, 5.49), 2.91, 0x274175, nil, 16)
    for hour = 0, 11 do
        local a = -hour*pi/6
        local x, y = cos(a), sin(a)
        local reach = 1/math.max(math.abs(x)/11.6, math.abs(y)/8.2)
        local quarter = hour%3 == 0
        mesh:box(x*reach, y*reach, r+5.23, 2.22, quarter and 1.45 or .85, .4, light, a)
        if quarter then mesh:box(-7+x*2.4, y*2.4, r+5.55, .72, .32, .16, gold, a) end
    end
    mesh:tube(point(-7, 0, 5.61), point(-8.8, 1.8, 5.61), .44, ice, .16)
    mesh:tube(point(0, 0, 5.8), point(3.57, 5.10, 5.8), .9, light, .34, 8)
    mesh:tube(point(0, 0, 6.43), point(4.5, -7.79, 6.43), .72, ice, .22, 8)
    mesh:tube(point(0, 0, 5), point(0, 0, 7.3), 1.16, gold, .86, 10)
end

-- Two riveted leather tabs pass through the centre of the loose steel ring.
local function cuff(mesh, r, fit, at)
    local oxblood = 0x9e2335
    strap(mesh, r, fit, 14.5, black, oxblood)
    local function point(x, y, out) return at(pi-x/r, y, out) end
    Parts.eye(mesh, function(x, y, out) return point(x, y, out+4.1) end, 10.8, 2.45, steel, ice, 28)
    for sign = -1, 1, 2 do
        local last
        for _, bend in ipairs({{7, .3, 9, .3}, {5.9, 4.5, 8, 4.5}, {7.5, 7.8, 8.5, 5.9},
                               {13, 7.8, 12.5, 6.1}, {16, 3, 15, .3}, {21, 3, 21, .3},
                               {26, 3, 26, .3}, {30, 1.8, 30, .3}, {31, .3, 30.8, .2}}) do
            local x, out, back, inside = unpack(bend)
            local row = {point(sign*x, -5, out), point(sign*x, 5, out),
                         point(sign*back, 5, inside), point(sign*back, -5, inside)}
            row[5] = row[1]
            if last then
                if sign < 0 then mesh:strip(row, last, 0x393039) else mesh:strip(last, row, 0x393039) end
            end
            last = row
        end
        for _, x in ipairs({19, 25}) do
            mesh:tube(point(sign*x, 0, 2.5), point(sign*x, 0, 5), 2.45, steel, 2, 10)
            mesh:tube(point(sign*x, 0, 5), point(sign*x, 0, 5.42), 1.9, ice, 1.35, 10)
        end
    end
end

-- Turn short barrels from a laminated deck, threading them along the measured wrist.
local function maple(mesh, r, _, at)
    local count = math.floor(2*pi*r/10+.5)
    local step = 2*pi/count
    local dye = {0xef592f, 0x175c79, 0x1ac7ad, 0x212734, 0xffb729}
    for i = 1, count do
        local a = pi+i*step
        local color = dye[i%#dye+1]
        mesh:loft({
            {-.5, 4.7, 3.8}, {-.39, 6.1, 4.8, color},
            {-.18, 6.4, 5, 0xffc073}, {-.05, 6.45, 5.2, 0x9a4930},
            {.16, 6.45, 5.2, 0xffdc99}, {.35, 6.28, 4.85, color},
            {.5, 4.7, 3.8, 0xd58045},
        }, 12, function(x, t, z) return at(a+t*step, x, z+2) end)
    end
end

-- Leave a gap for the bow and its transverse threaded pin instead of drawing rope through the clasp.
local function shackle(mesh, r, _, at)
    local function point(x, y, out) return at(pi-x/r, y, out) end
    for sign = -1, 1, 2 do
        local last
        for i = 0, 40 do
            local a = pi+12/r+(2*pi-24/r)*i/40
            local row = {}
            for j = 0, 8 do
                local b = pi*j/4
                row[j+1] = at(a, sign*3.25+3.1*sin(b), 1+3.1*cos(b))
            end
            if last then mesh:strip(row, last, sign < 0 and 0x133858 or 0x178783) end
            last = row
        end
        local orange = 0xe85827
        mesh:loft({
            {-4.5, 0, 0}, {-4.5, 6.3, 3.3, orange}, {-3.7, 6.9, 3.9, orange},
            {-2.1, 6.6, 3.7, orange}, {-1, 7, 4, light}, {1, 7, 4, light},
            {2.1, 6.6, 3.7, light}, {3.7, 6.9, 3.9, orange}, {4.5, 6.3, 3.3, orange},
            {4.5, 0, 0, orange},
        }, 12, function(x, t, z) return point(sign*16.5+t, x, 1-z) end)
    end
    local bow = {{-10, -7, 2.7}}
    for i = 0, 10 do
        local a = pi*i/10
        bow[#bow+1] = {4.5+7*sin(a), -7*cos(a), 2.7}
    end
    bow[#bow+1] = {-10, 7, 2.7}
    Parts.wire(mesh, point, bow, 2.25, gold)
    mesh:tube(point(-10, -10, 2.7), point(-10, 11, 2.7), 2.1, ice, nil, 10)
    for y = -7, 7, 14 do
        mesh:tube(point(-10, y-2, 2.7), point(-10, y+2, 2.7), 3.48, light, nil, 10)
    end
    Parts.eye(mesh, function(x, y, out) return point(x-10, y+13.5, out+2.7) end, 2.45, 1.1, steel, ice, 12)
end

local Wrists = {[13] = watch, [14] = cuff, [15] = maple, [16] = shackle}

-- Measured extra radii in millimetres over the glove section, including the open cuffs.
local ease = {[2] = 6, [4] = 6, [5] = 4, [7] = 5, [11] = 6, [12] = 5, [15] = 6,
              [19] = 6, [21] = 4, [22] = 7, [33] = 3, [34] = 6}

-- Only the storm cuff rolls over long oilskin sleeves. Leave flared hems over the band.
function Wrists.allowance(look, sign)
    if look.duty or look.studio or (look.armwear or 1) == 1 then return 0 end
    if (look.armSide or 1) ~= 1 and look.armSide ~= (sign < 0 and 2 or 3) then return 0 end
    local glove = Armwear.gloves[look.armwear]
    if length(look, sign) >= (glove and glove.storm and 1.9 or 1.7) then return 0 end
    return ease[look.armwear] or (look.armwear <= 22 and 3 or 0)
end

return Wrists
