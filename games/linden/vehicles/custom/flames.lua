local Mounts = require("games.linden.vehicles.custom.mounts")
local backfire = require("games.linden.vehicles.backfire")
local bright = 0x18000000
local Flames = {}

-- Each flame is a wide collar round a longer, brighter tip: radius and length in metres, then the colour.
local shapes = {
    nitro = {{0.082, 0.24, 0x3a86ff}, {0.056, 0.74, 0xa8dcff}},
    spit = {{0.100, 0.22, 0xff6a14}, {0.066, 0.46, 0xffd070}},
}

-- A loud exhaust spits for a moment when it shifts under load.
function Flames.watch(car)
    car.pops = car.pops or {}
    if backfire(car.pops, car) then car.flare = clock.now() + 0.11 end
end

-- What burns at the tailpipes right now and which of the two steps of its flicker.
function Flames.lit(car, time)
    if not Mounts[car.kind] then return end
    local name = car.burning and "nitro" or car.flare and time < car.flare and "spit"
    if name then return name, math.floor(time * 38) % 2 end
end

-- One big pipe sits on the right, all other exhausts end on both sides.
function Flames.build(g, kind, fit, name, step)
    local mount = Mounts[kind]
    local x, y = unpack(mount.pipe)
    for side = fit.exhaust == 2 and 1 or -1, 1, 2 do
        for _, cone in ipairs(shapes[name]) do
            local radius, length, color = unpack(cone)
            length = length * (step == 0 and 1 or 0.72)
            local z = mount.ends + 0.05
            g:tube(side * x, y, z, side * x, y, z + 0.25 * length, 0.7 * radius, radius, 10, bright + color)
            g:tube(side * x, y, z + 0.25 * length, side * x, y, z + length, radius, 0.004, 10, bright + color)
        end
    end
end

return Flames
