local Chassis = require("games.linden.vehicles.chassis")
local Clocks = require("games.linden.scenery.clocks")
local backlit = require("games.linden.scenery.materials").backlit
local Interior = {}
local cabin, leather, fabric, piping = 0x273337, 0x704338, 0xb7784d, 0xe7be82

local function seat(g, x, near)
    local z = Chassis.seatZ
    g:box(x, 0.776, z+0.172, 0.522, 0.64, 0.144, leather, 0, 0.12)
    g:box(x, 1.215, z+0.217, 0.348, 0.186, 0.136, leather, 0, 0.08)
    if not near then return end
    g:box(x, 0.364, z-0.085, 0.528, 0.21, 0.518, leather)
    g:box(x, 0.785, z+0.099, 0.39, 0.543, 0.024, fabric, 0, 0.12)
    g:box(x, 1.214, z+0.15, 0.293, 0.141, 0.025, fabric, 0, 0.08)
    for sign = -1, 1, 2 do
        local side = x + sign*0.087
        g:box(side, 1.11, z+0.202, 0.019, 0.1, 0.019, 0xb4bbb5)
        g:box(x+sign*0.196, 0.778, z+0.085, 0.009, 0.55, 0.013, piping, 0, 0.12)
    end
    for i = 0, 4 do
        g:box(x, 0.64+i*0.08, z+0.066+i*0.0096, 0.35, 0.007, 0.011, leather, 0, 0.12)
    end
end

function Interior.dials(g, spec)
    local y, z = spec.seatY + 0.927, spec.seatZ - 0.612
    for sign = -1, 1, 2 do
        local x = spec.seatX + sign*0.087
        g:tube(x,y,z-0.138, x,y,z-0.012, 0.084,0.082,20,0x35444a)
        g:tube(x,y,z-0.013, x,y,z, 0.067,0.067,20,backlit + 0xf5ebca)
        for i = -4, sign > 0 and 7 or 4 do
            local a = i*math.pi/6
            g:box(x-0.054*math.sin(a),y+0.054*math.cos(a),z+0.002, 0.004,0.012,0.004,0x2a3737,0,0,a)
        end
    end
end

local function dashboard(g)
    g:box(0, 0.474, -0.944, 1.636, 0.592, 0.049, cabin)
    g:box(0, 0.199, -0.825, 1.541, 0.048, 0.398, cabin)
    g:box(0, 0.795, -0.859, 1.6, 0.246, 0.25, cabin)
    g:box(0, 0.916, -0.926, 1.635, 0.052, 0.123, cabin)
    g:box(0, 0.862, -0.717, 1.515, 0.053, 0.042, fabric)
    g:box(0, 0.823, -0.71, 0.268, 0.136, 0.062, 0x152226)
    g:box(0, 0.843, -0.674, 0.238, 0.06, 0.015, 0x30676c)
    Interior.dials(g, Chassis)
    for sign = -1, 1, 2 do
        g:tube(sign*0.087,0.795,-0.684, sign*0.087,0.795,-0.664, 0.019,0.019,8,0xd3cdb3)
    end
    g:box(0,0.345,-0.16, 0.177,0.26,1.08,cabin)
    g:tube(0,0.463,-0.37, 0,0.628,-0.31, 0.025,0.018,8,0xb7bbb4)
    g:oval(0,0.637,-0.31, 0.041,0.041,0.046,8,leather)
    g:tube(Chassis.seatX,0.88,-0.74, Chassis.seatX,Chassis.steeringY,Chassis.steeringZ,
           0.062,0.047,10,cabin)
end

function Interior.needle(g)
    g:box(0, 0.023, 0, 0.006, 0.056, 0.005, backlit + 0xb64c2e)
    g:tube(0,0,0, 0,0,0.005, 0.009,0.008,8,cabin)
end

function Interior.hour(g)
    g:box(0, 0.016, 0, 0.008, 0.034, 0.003, cabin)
end

-- The left instrument reads 0–280 km/h and stops at its end. The right shares Lindenholm's civic clock.
function Interior.gauges(renderer, cache, car, pitch, roll, stamp)
    local spec = car.spec or Chassis
    local h, d = spec.seatY + 0.927, spec.seatZ - 0.599
    local x, y, z = Chassis.mount(car, pitch, roll, spec.seatX-0.087, h, d)
    local fraction = math.min(1, math.abs(car.speed)*3.6/280)
    renderer:draw(cache.needle, x, y, z, car.yaw, pitch, roll + (1 - 2*fraction)*2*math.pi/3)
    local hour, minute = Clocks.angles(stamp)
    x, y, z = Chassis.mount(car, pitch, roll, spec.seatX+0.087, h, d)
    renderer:draw(cache.needle, x, y, z, car.yaw, pitch, roll + minute)
    x, y, z = Chassis.mount(car, pitch, roll, spec.seatX+0.087, h, d+0.006)
    renderer:draw(cache.hour, x, y, z, car.yaw, pitch, roll + hour)
end

function Interior.build(g, near)
    for side = -1, 1, 2 do seat(g, side*Chassis.seatX, near) end
    g:box(0, 0.815, 1.057, 1.416, 0.58, 0.167, leather, 0, 0.16)
    if not near then return end
    g:box(0, 0.421, 0.852, 1.386, 0.124, 0.485, fabric)
    g:box(0, 0.788, 0.968, 1.308, 0.449, 0.026, fabric, 0, 0.16)
    g:box(0, 0.877, 1.473, 1.5, 0.078, 0.702, cabin)
    dashboard(g)
end

function Interior.steering(g)
    local x, y = 0.168, 0
    for i = 1, 18 do
        local a = i * math.pi/9
        local u, v = 0.168*math.cos(a), 0.168*math.sin(a)
        g:tube(x,y,0, u,v,0, 0.015,0.015,6,0x171f20)
        x, y = u, v
    end
    g:box(0, 0, 0, 0.326, 0.031, 0.022, cabin)
    g:box(0, -0.088, 0, 0.035, 0.152, 0.024, cabin)
    g:tube(0,0,-0.015, 0,0,0.024, 0.059,0.05,12,cabin)
    g:box(0, 0, 0.027, 0.039, 0.014, 0.008, piping)
end

return Interior
