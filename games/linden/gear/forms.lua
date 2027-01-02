-- Plain shapes for goods without a model of their own. Each stands on its floor and measures metres.
local Frame = require("games.linden.scenery.city.frame")
local Meal = require("games.linden.klint.gateway.hoppers.meal")
local Forms = {}
local sin, cos = math.sin, math.cos
local glass, cork, paper, crust = 0x4d6b4a, 0xd8c49a, 0xf0e9da, 0xb97a3a

function Forms.bottle(k, label)
    k:post(0, 0, 0, 0.033, 0.135, glass, 0.033, 14)
    k:post(0, 0.135, 0, 0.033, 0.035, glass, 0.012, 14)
    k:post(0, 0.170, 0, 0.012, 0.050, glass, 0.012, 10)
    k:post(0, 0.214, 0, 0.0135, 0.014, cork, 0.0135, 10)
    k:post(0, 0.040, 0, 0.0336, 0.060, label, 0.0336, 14)
end

-- A lidded paper cup with a sleeve for hot or cold contents.
function Forms.cup(k, color)
    k:post(0, 0, 0, 0.029, 0.110, paper, 0.039, 14)
    k:post(0, 0.034, 0, 0.0335, 0.042, color, 0.0374, 14)
    k:post(0, 0.110, 0, 0.041, 0.009, 0x3a3532, 0.038, 14)
end

function Forms.packet(k, color)
    k:box(0, 0.044, 0, 0.057, 0.088, 0.024, color)
    k:box(0, 0.073, 0, 0.0574, 0.004, 0.0244, paper)
end

-- A rolled bandage with its paper band.
function Forms.roll(k)
    k:post(0, 0, 0, 0.030, 0.070, 0xfffaf0, 0.030, 16)
    k:post(0, 0.024, 0, 0.0306, 0.022, 0x6a3b1d, 0.0306, 16)
    k:post(0, 0.0695, 0, 0.011, 0.001, 0xc9c2ae, 0.011, 10)
end

-- A flat tin whose lid carries a wide ring.
function Forms.tin(k)
    k:post(0, 0, 0, 0.040, 0.016, 0xd3a24a, 0.040, 20)
    k:post(0, 0.016, 0, 0.041, 0.010, 0xa8cfc0, 0.041, 20)
    k:post(0, 0.026, 0, 0.030, 0.0006, 0xfffaf0, 0.030, 20)
end

-- A flat medicine box with the colour of its maker.
function Forms.carton(k, color)
    k:box(0, 0.042, 0, 0.056, 0.084, 0.026, 0xfffaf0)
    k:box(0, 0.070, 0, 0.0564, 0.016, 0.0264, color)
    for side = -1, 1, 2 do k:box(0, 0.054, side * 0.0131, 0.036, 0.004, 0.0006, 0x9fb1b7) end
end

-- A small medicine bottle with a white label and cap.
function Forms.jar(k, color)
    k:post(0, 0, 0, 0.024, 0.066, color, 0.024, 16)
    k:post(0, 0.014, 0, 0.0245, 0.036, 0xfffaf0, 0.0245, 16)
    k:post(0, 0.066, 0, 0.018, 0.018, 0xd3dfe2, 0.018, 14)
end

-- A prescription. The band tells the kinds apart.
function Forms.sheet(k, color)
    k:box(0, 0.074, 0, 0.105, 0.148, 0.0012, 0xfffaf0)
    k:box(0, 0.136, 0, 0.1052, 0.016, 0.0016, color)
    for line = 0, 3 do k:box(-0.006, 0.108 - line * 0.016, 0, 0.074, 0.003, 0.0016, 0x9fb1b7) end
end

-- A defibrillator in its case, with a handle on the far side and the heartbeat on its screen.
function Forms.defi(k)
    k:bevel(0, 0.032, 0, 0.210, 0.064, 0.160, 0xe8714f, 0.022, 0.008)
    k:box(0, 0.030, 0, 0.214, 0.006, 0.164, 0x9c3f2a)
    k:box(0, 0.032, -0.100, 0.090, 0.018, 0.012, 0x8c3a28)
    for side = -1, 1, 2 do k:box(side * 0.045, 0.032, -0.088, 0.012, 0.018, 0.030, 0x8c3a28) end
    k:box(0, 0.0645, -0.018, 0.130, 0.003, 0.074, 0x17303a)
    k:box(-0.037, 0.0665, -0.018, 0.036, 0.001, 0.005, 0x91e2c6)
    k:box(-0.014, 0.0665, -0.018, 0.006, 0.001, 0.046, 0x91e2c6)
    k:box(0.022, 0.0665, -0.018, 0.062, 0.001, 0.005, 0x91e2c6)
    k:box(0, 0.0645, 0.050, 0.060, 0.003, 0.018, paper)
end

-- Two slices with their filling in a paper wrap.
function Forms.bread(k)
    k:bevel(0, 0.012, 0, 0.130, 0.024, 0.085, crust, 0.016, 0.005)
    k:box(0, 0.027, 0, 0.126, 0.007, 0.088, 0xf0c04a)
    k:box(0, 0.032, 0, 0.130, 0.004, 0.090, 0x7ca348)
    k:bevel(0, 0.045, 0, 0.130, 0.022, 0.085, crust, 0.016, 0.005)
    k:box(0.030, 0.029, 0, 0.074, 0.060, 0.094, paper)
end

-- An open cable tie, bent a little, with its lock at the top and the teeth on one side.
function Forms.ziptie(k)
    local x, y, count = 0.006, 0.010, 10
    for i = 1, count do
        local u, v = 0.006 + 0.05 * (i / count - 0.35)^3, 0.010 + i * 0.026
        k:tube(x, y, 0, u, v, 0, 0.0036, 0.0036, 4, 0x202427)
        x, y = u, v
    end
    k:box(x, y + 0.005, 0.001, 0.0070, 0.0130, 0.0120, 0x2c3236)
end

-- A hank of rope, held at the turns around its middle.
function Forms.rope(k)
    local hemp, strand = 0xb49a72, 0x97805a
    for ring = 1, 5 do
        local z, wide, high = (ring - 3) * 0.0075, 0.034 + 0.007 * (ring % 3), 0.135 - 0.008 * (ring % 2)
        local x, y = 0, 0.150 - high
        for i = 1, 16 do
            local a = i * math.pi / 8
            local u, v = -sin(a) * wide * (0.45 + 0.55 * math.abs(cos(a))), 0.150 - high * cos(a)
            k:rod(x, y, z, u, v, z * (1 + 0.5 * cos(2 * a)), 0.0046, i % 2 == 0 and hemp or strand, 6)
            x, y = u, v
        end
    end
    for turn = -3, 3 do k:post(0, 0.146 + turn * 0.009, 0, 0.026, 0.009, turn % 2 == 0 and hemp or strand, 0.026, 10) end
    k:rod(0.020, 0.120, 0.018, 0.030, 0.075, 0.024, 0.0046, hemp, 6)
    k:rod(0.030, 0.075, 0.024, 0.031, 0.062, 0.024, 0.0062, 0xd6c6a4, 6)
end

for _, dish in ipairs({"burger", "fries", "cola"}) do
    Forms[dish] = dish == "cola" and Meal.cup or Meal[dish]
end

for name, draw in pairs(require("games.linden.consume.forms")) do Forms[name] = draw end

local built = {}

-- Build each shape once per colour and share of it that is left, and use it for all hands.
function Forms.mesh(name, color, left)
    local key = name .. (color or "") .. (left and (":%.2f"):format(left) or "")
    if not built[key] then
        local g = Geometry.new()
        Forms[name](Frame.new(g, {x = 0, z = 0}, {x = 0, y = 0, z = 0, yaw = 0}, 0), color, left)
        g:upload()
        built[key] = g
    end
    return built[key]
end

return Forms
