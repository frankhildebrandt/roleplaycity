local Lamps = require("games.linden.placements.lamps")

-- Derive the lights from the mounted fittings so they follow the venue rotation.
return function(put)
    local lights = {}
    local function lamp(item, x, y, z, radius, color, power, open)
        lights[#lights + 1] = {
            x = item.x + item.c*x + item.s*z, y = item.y+y, z = item.z - item.s*x + item.c*z,
            radius = radius, color = color, power = power, open = open,
        }
    end
    local function pendant(x, z)
        lamp(put("kneipe_haengelampe", x, z, 0, 4.088), 0, -.945, 0, 5.95, 0xffc887, .82)
    end
    local function cloud(x, z, yaw)
        lamp(put("speicher_lichtsegel", x, z, yaw, 4.088), 0, -.79, 0, 5.8, 0xffe6bc, .81)
    end
    local function rig(x, z, yaw, colors)
        local truss = put("speicher_traverse", x, z, yaw, 4.088)
        for i, color in ipairs(colors) do
            lamp(truss, (i-2.5)*1.427, -1.17, .22, 4.92, color, 1.25)
        end
    end
    for _, sign in ipairs({-1, 1}) do
        lamp(put("kneipe_wandlaterne", sign*1.53, .186, 0, 2.39), 0, .16, .62, 4.48, 0xffbe6a, .88, true)
        pendant(sign*5.49, -6.84)
        pendant(sign*10.36, -6.84)
    end
    for _, x in ipairs({-10, -5.4, 7.65, 10.75}) do cloud(x, -2.89, 90) end
    pendant(-1.41, -2.8)
    pendant(3.43, -1.96)
    pendant(0, -6.84)
    pendant(0, -10.57)
    pendant(0, -15.36)
    pendant(0, -19.46)
    cloud(-10.52, -11.11, 90)
    cloud(-5, -11.34)
    cloud(4.64, -11.34)
    cloud(10.12, -11.09, 90)
    cloud(-6.48, -15.95)
    cloud(4.45, -16.62, 90)
    rig(-7.74, -19.11, 0, {0xff5d47, 0x69cdff, 0xffac55, 0x38bdee})
    rig(8.57, -17.55, 180, {0xffa476, 0xc3eeff, 0xffdca4, 0x83ceff})
    return Lamps.all(lights)
end
