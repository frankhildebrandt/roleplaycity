-- Food that gets smaller with every bite, and what belongs to it. The food stands along the thumb, +X is its side at the
-- palm and +Z points along the knuckles. "left" runs from 1 for a whole piece down to 0. Lengths are in metres.
local Food = require("games.linden.consume.food")
local Forms = {
    burgerBitten = Food.burgerBitten, sandwichBitten = Food.sandwichBitten, croissantBitten = Food.croissantBitten,
}
local crust, crumb, paper, wood, ash = 0xc99052, 0xf3dfb0, 0xf0e9da, 0xc89b62, 0xb9b6b0
local sqrt, max, ceil = math.sqrt, math.max, math.ceil

-- The waist of the apple shrinks to the core.
function Forms.appleBitten(k, _, left)
    local skin, flesh = 0xc8362e, 0xf4e6bd
    local outline = {{-0.034, 0.016}, {-0.026, 0.029}, {-0.012, 0.036}, {0.006, 0.037}, {0.020, 0.032}, {0.030, 0.018}}
    for i = 1, #outline - 1 do
        local a, b = outline[i], outline[i + 1]
        local function bitten(ring)
            local middle = max(0, 1 - (ring[1] / 0.027)^2)
            return ring[2] * (1 - 0.68 * (1 - left) * sqrt(middle))
        end
        local eaten = left < 1 and i > 1 and i < #outline - 1
        k:post(0, a[1], 0, bitten(a), b[1] - a[1], eaten and flesh or skin, bitten(b), 16)
    end
    k:rod(0, 0.028, 0, 0.004, 0.046, 0, 0.0016, 0x5a3a20, 5)
end

-- The crust lies in the hand, the tip goes first and the topping looks along the knuckles.
function Forms.pizzaSlice(k, _, left)
    local low, high, step = -0.080, 0.070, 0.006
    for i = 1, ceil((high - low) * (0.16 + 0.84 * left) / step) do
        local y = low + (i - 0.5) * step
        local wide = 0.104 * (0.074 - y) / 0.154
        k:box(0, y, 0, wide, step, 0.005, crumb)
        k:box(0, y, 0.003, wide * 0.94, step, 0.002, 0xc23a22)
        k:box(0, y, 0.0045, wide * 0.84, step, 0.002, 0xf2c14e)
    end
    for i = 0, 3 do
        local y = low + 0.022 + i * 0.030
        if y < low + (high - low) * (0.16 + 0.84 * left) - 0.006 then
            k:rod((i % 2 - 0.5) * 0.030 * (1 - i / 4), y, 0.005, (i % 2 - 0.5) * 0.030 * (1 - i / 4), y, 0.0068, 0.0095, 0xa83226, 10)
        end
    end
    k:box(0, -0.082, 0.002, 0.108, 0.014, 0.014, crust)
end

-- A bottle without its cork.
function Forms.openBottle(k, label)
    local glass = 0x4d6b4a
    k:post(0, 0, 0, 0.033, 0.135, glass, 0.033, 14)
    k:post(0, 0.135, 0, 0.033, 0.035, glass, 0.012, 14)
    k:post(0, 0.170, 0, 0.012, 0.048, glass, 0.012, 12)
    k:post(0, 0.210, 0, 0.0138, 0.008, glass, 0.0138, 12)
    k:post(0, 0.040, 0, 0.0336, 0.060, label, 0.0336, 14)
end

function Forms.fry(k)
    k:box(0, 0, 0, 0.0085, 0.066, 0.0085, 0xf1c653)
end

-- A paper bowl with stew up to its rim.
function Forms.bowl(k)
    k:post(0, 0, 0, 0.040, 0.044, paper, 0.062, 20)
    k:post(0, 0.010, 0, 0.0475, 0.014, 0xb4532f, 0.0545, 20)
    k:post(0, 0.0435, 0, 0.056, 0.001, 0xa8602c, 0.056, 20)
    for i = 0, 6 do
        local angle = i * 2.4
        k:box(math.cos(angle) * 0.006 * i, 0.045, math.sin(angle) * 0.006 * i, 0.011, 0.005, 0.009,
              i % 3 == 0 and 0xe08a33 or i % 3 == 1 and 0xe6c36a or 0x6f8f3f, i * 50)
    end
end

-- A wooden spoon whose hollow side looks along the knuckles.
function Forms.spoon(k)
    k:box(0, 0.020, 0, 0.008, 0.140, 0.0025, wood)
    for i, wide in ipairs({0.016, 0.025, 0.029, 0.027, 0.018}) do
        k:box(0, 0.088 + i * 0.008, -0.002, wide, 0.008, 0.0025, wood)
        for side = -1, 1, 2 do k:box(side * wide / 2, 0.088 + i * 0.008, 0, 0.002, 0.008, 0.005, wood) end
    end
end

function Forms.pill(k)
    k:ball(0, 0, 0, 0.0055, 0xf7f4ec, 0.0035)
end

-- A plaster with the blue mark of its maker, as the fingertips hold it.
function Forms.patch(k)
    k:bevel(0, 0.030, 0, 0.0016, 0.060, 0.042, 0xe9c9a4, 0.008, 0.0004)
    k:box(-0.0010, 0.030, 0, 0.0008, 0.030, 0.022, 0x1f4a9a)
end

-- A small medicine bottle without its cap. A drop hangs from the spout.
function Forms.dropper(k, color)
    k:post(0, 0, 0, 0.024, 0.054, color, 0.024, 16)
    k:post(0, 0.054, 0, 0.024, 0.008, color, 0.012, 16)
    k:post(0, 0.012, 0, 0.0245, 0.034, 0xfffaf0, 0.0245, 16)
    k:post(0, 0.062, 0, 0.011, 0.008, 0xd3dfe2, 0.008, 14)
    k:post(0, 0.070, 0, 0.005, 0.012, 0xd3dfe2, 0.003, 10)
    k:ball(0, 0.087, 0, 0.0032, color, 0.0048)
end

-- Between two fingers, with the filter at the palm. The burning end moves towards the hand.
local function smoke(k, left, radius, filter, color)
    local long = 0.016 + 0.036 * left
    k:rod(0, 0, -0.030, 0, 0, -0.004, radius, filter, 10)
    k:rod(0, 0, -0.004, 0, 0, long, radius, color, 10)
    k:rod(0, 0, long, 0, 0, long + 0.004, radius * 0.96, ash, 10)
    k:rod(0, 0, long + 0.0005, 0, 0, long + 0.0018, radius * 1.03, 0xff6a1e, 10)
end

function Forms.cigarette(k, _, left) smoke(k, left, 0.0040, 0xd09a55, 0xfbf9f2) end
function Forms.joint(k, _, left) smoke(k, left, 0.0050, 0xe8dcc0, 0xe9e2cc) end

return Forms
