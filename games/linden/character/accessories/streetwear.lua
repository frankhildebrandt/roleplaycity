local Mesh = require("games.linden.character.accessories.mesh")
local Streetwear = {}
local sin, cos, pi = math.sin, math.cos, math.pi

-- Sunglasses pushed up into the hair, with both temples curving behind the ears.
function Streetwear.shades(mesh, far, frame, lining, piping)
    local sides = far and 12 or 32
    for _, sign in ipairs({-1, 1}) do
        local centre, last = {sign*37, 89, -91}
        for i = 0, sides do
            local angle = i*2*pi/sides
            local u, v = cos(angle), sin(angle)
            local point = {sign*(37 + 33*u), 89 + 16*v + 3*u, -91 + 9*v + 11*u}
            if last then
                mesh:tube(last, point, 2.8, frame, nil, 6)
                if sign == 1 then mesh:triangle(point, last, centre, 0x12141b)
                else mesh:triangle(last, point, centre, 0x12141b) end
            end
            last = point
        end
        mesh:tube({sign*70, 92, -80}, {sign*92, 70, -16}, 3.1, frame)
        mesh:tube({sign*92, 70, -16}, {sign*83, 37, 42}, 2.8, lining, 2)
        mesh:oval(sign*70, 92, -81, 3.3, 3.5, 3.5, piping)
        if not far then
            mesh:tube({sign*26, 99, -88}, {sign*52, 99, -81}, 1.55, 0x686976, 0.6)
        end
    end
    mesh:tube({-7, 91, -101}, {7, 91, -101}, 2.2, frame)
end

-- Keep the headphones on the collarbone as the wearer turns their head.
local headset = Mesh.cached(function(mesh, look, far)
    local white, trim = 0xf3f2ef, 0xcacdd0
    local last
    local n = far and 10 or 26
    for i = 0, n do
        local a = (i / n - 0.5) * 4.6
        local point = {104 * sin(a), 35 + 8 * cos(a), 101 * cos(a)}
        if last then mesh:tube(last, point, 10, white, nil, far and 6 or 12) end
        last = point
    end
    for _, sign in ipairs({-1, 1}) do
        mesh:tube({80*sign, 30, -67}, {71*sign, -1, -115}, 9.5, trim)
        local a, b = {71*sign, -2, -96}, {67*sign, -6, -136}
        mesh:tube(a, b, 41, trim, 39, far and 10 or 24)
        mesh:tube(b, {65*sign, -8, -150}, 40, white, 37, far and 10 or 24)
        if not far then mesh:oval(65*sign, -8, -151, 28, 28, 4, 0xe7e6e2, 16) end
    end
end)

function Streetwear.headset(renderer, pose, look, far)
    local model = headset(look, far and 1 or 2, far)
    renderer:attach(model, pose, "spine_03", 0, look.body == 1 and 1.459 or 1.368, -0.024, 0, 0, 0)
end

return Streetwear
