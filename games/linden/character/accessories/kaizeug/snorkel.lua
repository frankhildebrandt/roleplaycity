local strap = require("games.linden.character.accessories.kaizeug.strap")
local pi, cos, sin = math.pi, math.cos, math.sin
local ink, rubber, sea = 0x182338, 0x0c1721, 0x207e89
local mint, ember, foam = 0x54ddcd, 0xff8051, 0xd8fff5

-- Leave both lenses open and turn the soft skirt back towards the cheeks.
local function rim(mesh, far, sign, depth)
    local n, previous = far and 16 or 36
    for _, row in ipairs({
        {0, -8}, {0, 0, ink}, {2, 1, foam}, {6, 1, sea}, {8, -1, mint},
        {9, -6, sea}, {9, -12, ink}, {12, -23, rubber},
    }) do
        local size, lift, color = unpack(row)
        local line = {}
        for i = 0, n do
            local a = sign*2*pi*i/n
            local u, v = cos(a), sin(a)
            local x = 36+(24+size)*u+7*math.max(0, -v)*math.max(0, -u)
            local y = (20+size)*v-3*u+2
            line[i+1] = {sign*x, y, -depth-lift+0.0039*x*x}
        end
        if previous then mesh:strip(line, previous, color) end
        previous = line
    end
    mesh:box(sign*75, 4, 39-depth, 16, 29, 21, ink)
    mesh:box(sign*83, 4, 39-depth, 4, 19, 14, ember)
end

-- Sweep the corrugated elbow out of the mouthpiece towards the upright tube.
local function tube(mesh, far, depth, width)
    local n = far and 7 or 14
    local function hose(a, b, radius, color, tip)
        mesh:tube(a, b, radius, color, tip, n)
    end
    hose({0, -65, 50-depth}, {0, -70, -5-depth}, 12, rubber, 16)
    hose({0, -70, -5-depth}, {0, -70, -12-depth}, 16, mint, 13)
    local function bend(t)
        local a = t*pi/2
        return {width*sin(a), -70-23*sin(2*a)+41*t*t, -depth+12+76*(1-cos(a))}
    end
    local steps = far and 6 or 14
    for j = 1, steps do
        local p, q = (j-1)/steps, j/steps
        hose(bend(p), bend(q), 11.5, rubber)
        if not far then hose(bend(p+0.3/steps), bend(p+0.63/steps), 13.2, sea) end
    end
    local joint = {width, 5, 65-depth}
    local tip = {width+17, 162, 100-depth}
    hose(bend(1), joint, 13, ink)
    hose(joint, tip, 12, sea)
    hose({76, 5, 41-depth}, joint, 9, ink)
    hose({width, -5, 70-depth}, {width+1, 13, 67-depth}, 16, ember)
    hose({width+16, 150, 97-depth}, {width+18, 168, 102-depth}, 13.5, mint)
    hose(tip, {width+20, 198, 108-depth}, 17, ember, 15)
    hose({width+20, 198, 108-depth}, {width+20, 203, 109-depth}, 15, ink, 12)
    if not far then
        for y = 0, 2 do
            local z = 86+1.5*y-depth
            mesh:box(width+18, 173+7*y, z, 17, 3, 10, rubber)
        end
    end
end

return function(mesh, look, far)
    local depth = (look.body == 1 and 194 or look.profile == 2 and 167 or 177)+look.depth-4
    local width = (look.body == 1 and 105 or 101)+1.5*math.max(0, 5-look.shape)
    strap(mesh, look, far, {78, 4, 45-depth}, {-78, 4, 45-depth}, 14, 11, ink, mint)
    for sign = -1, 1, 2 do rim(mesh, far, sign, depth) end
    mesh:box(0, 19, 7-depth, 28, 12, 12, sea)
    mesh:box(0, 19, -depth, 21, 8, 3, mint)
    mesh:loft({
        {-51, 0, 0}, {-47, 19, 12, ink}, {-40, 23, 18, sea},
        {-35, 23, 18, mint}, {-22, 16, 15, sea}, {4, 10, 11, sea}, {16, 0, 0, ink},
    }, far and 10 or 20, function(x, y, z)
        return {x, y, z+9-depth+0.26*y-look.bridge}
    end)
    tube(mesh, far, depth, width)
end
