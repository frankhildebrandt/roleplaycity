local min = math.min

-- Garage IDs, running mass in kg (including the driver), litres or usable kWh.
-- Combustion curves alternate crankshaft rpm and Nm. Idle consumption is in l/h.
local profiles = {
    [1] = {
        kind = "petrol", mass = 1190, capacity = 43, idleFuel = 0.66,
        ratios = {3.54, 2.05, 1.37, 1.03, 0.82}, reverse = 3.33, final = 4.11,
        down = 1390, up = 4600, shiftTime = 0.19,
        curve = {850, 129, 1650, 149, 3100, 157, 4500, 147, 5900, 114, 6500, 0},
    },
    [2] = {
        kind = "petrol", mass = 1120, capacity = 40, idleFuel = 0.62,
        ratios = {3.62, 2.18, 1.52, 1.16, 0.92, 0.76}, reverse = 3.48, final = 4.23,
        down = 1650, up = 4950, shiftTime = 0.15,
        curve = {900, 122, 2000, 166, 3700, 179, 5300, 165, 6400, 135, 6950, 0},
    },
    [3] = {
        kind = "electric", mass = 1860, capacity = 71, final = 9.16,
        peak = 365, watts = 139000, regen = 62000, redline = 15000,
    },
    [4] = {
        kind = "diesel", mass = 1710, capacity = 58, idleFuel = 0.64,
        ratios = {3.77, 2.09, 1.32, 0.97, 0.76, 0.61}, reverse = 3.52, final = 3.63,
        down = 1120, up = 3400, shiftTime = 0.22,
        curve = {780, 205, 1450, 315, 2100, 350, 3000, 316, 4050, 249, 4700, 0},
    },
    [5] = {
        kind = "electric", mass = 2290, capacity = 87, final = 9.73,
        peak = 392, watts = 151000, regen = 76000, redline = 14500,
    },
    [6] = {
        kind = "diesel", mass = 2240, capacity = 78, idleFuel = 0.84,
        ratios = {4.17, 2.34, 1.52, 1.14, 0.87, 0.69}, reverse = 3.40, final = 3.91,
        down = 1050, up = 3150, shiftTime = 0.25,
        curve = {750, 250, 1300, 345, 1900, 401, 2900, 348, 3800, 269, 4450, 0},
    },
    [7] = {
        kind = "petrol", mass = 1850, capacity = 62, idleFuel = 0.83,
        ratios = {3.94, 2.31, 1.49, 1.07, 0.83, 0.68}, reverse = 3.59, final = 4.06,
        down = 1370, up = 4050, shiftTime = 0.23,
        curve = {820, 174, 1600, 225, 2700, 252, 4000, 238, 5500, 185, 6150, 0},
    },
    [8] = {
        kind = "diesel", mass = 6480, capacity = 135, idleFuel = 1.55,
        ratios = {6.72, 3.80, 2.29, 1.48, 1.00, 0.79}, reverse = 6.03, final = 4.30,
        down = 900, up = 2450, shiftTime = 0.29,
        curve = {680, 350, 1100, 560, 1550, 650, 2000, 607, 2550, 488, 2900, 0},
    },
    [9] = {
        kind = "diesel", mass = 8920, capacity = 180, idleFuel = 1.93,
        ratios = {4.70, 2.63, 1.72, 1.25, 1.00, 0.79}, reverse = 4.09, final = 5.29,
        down = 860, up = 2270, shiftTime = 0.24,
        curve = {650, 458, 1050, 708, 1450, 817, 1850, 772, 2350, 610, 2650, 0},
    },
    [10] = {
        kind = "petrol", mass = 1260, capacity = 48, idleFuel = 0.88,
        ratios = {3.64, 2.29, 1.62, 1.28, 1.06, 0.86}, reverse = 3.44, final = 4.30,
        down = 1970, up = 5610, shiftTime = 0.12,
        curve = {950, 192, 2300, 241, 4000, 275, 5400, 266, 6800, 219, 7400, 0},
    },
    [11] = {
        kind = "petrol", mass = 1480, capacity = 52, idleFuel = 0.80,
        ratios = {3.80, 2.27, 1.52, 1.13, 0.89, 0.72}, reverse = 3.46, final = 4.08,
        down = 1560, up = 4800, shiftTime = 0.17,
        curve = {850, 181, 1850, 231, 3400, 248, 4700, 227, 6050, 194, 6750, 0},
    },
    [12] = {
        kind = "pedal", mass = 90, capacity = 0, final = 1 / 2.5,
        peak = 168, watts = 620, redline = 125,
    },
    [13] = {
        kind = "electric", mass = 97, capacity = 0.48, final = 1,
        peak = 38, watts = 750, regen = 280, redline = 540,
    },
    [14] = {
        kind = "petrol", mass = 178, capacity = 5.5, idleFuel = 0.13,
        ratios = {3.32, 2.02, 1.38}, reverse = 3.32, final = 8.92,
        down = 2490, up = 6200, shiftTime = 0.16,
        curve = {1550, 3.8, 3200, 4.6, 5200, 5.4, 6700, 4.9, 7900, 3.6, 8500, 0},
    },
    [15] = {
        kind = "petrol", mass = 272, capacity = 16, idleFuel = 0.37,
        ratios = {2.85, 2.00, 1.55, 1.29, 1.13, 1.00}, reverse = 2.85, final = 5.32,
        down = 2410, up = 6420, shiftTime = 0.10,
        curve = {1200, 39, 3000, 52, 5200, 66, 7400, 71, 9100, 59, 9900, 0},
    },
    [16] = {
        kind = "petrol", mass = 1420, capacity = 72, idleFuel = 1.35,
        ratios = {3.36, 2.27, 1.69, 1.32, 1.06, 0.86}, reverse = 3.10, final = 3.44,
        down = 2600, up = 7300, shiftTime = 0.07,
        curve = {950, 330, 2500, 470, 5000, 560, 7000, 540, 8200, 500, 8900, 0},
    },
    [17] = {
        kind = "diesel", mass = 5150, capacity = 120, idleFuel = 1.35,
        ratios = {5.14, 2.94, 1.86, 1.28, 1.00, 0.78}, reverse = 4.71, final = 3.91,
        down = 1000, up = 2650, shiftTime = 0.24,
        curve = {700, 480, 1150, 790, 1600, 900, 2100, 850, 2650, 690, 3050, 0},
    },
    [18] = {
        kind = "petrol", mass = 1610, capacity = 70, idleFuel = 1.28,
        ratios = {3.42, 2.27, 1.66, 1.28, 1.01, 0.80}, reverse = 3.20, final = 3.31,
        down = 1750, up = 5900, shiftTime = 0.11,
        curve = {700, 420, 1800, 560, 3600, 640, 4900, 625, 6100, 540, 6800, 0},
    },
    [19] = {
        kind = "petrol", mass = 1365, capacity = 62, idleFuel = 1.02,
        ratios = {3.50, 2.34, 1.73, 1.36, 1.11, 0.91}, reverse = 3.30, final = 3.72,
        down = 2450, up = 7050, shiftTime = 0.08,
        curve = {900, 250, 2500, 360, 4800, 430, 6600, 425, 7700, 380, 8400, 0},
    },
    [20] = {
        kind = "petrol", mass = 1290, capacity = 74, idleFuel = 1.60,
        ratios = {3.10, 2.14, 1.62, 1.29, 1.06, 0.88}, reverse = 2.95, final = 3.38,
        down = 2700, up = 7500, shiftTime = 0.05,
        curve = {1000, 420, 2500, 650, 4600, 800, 6800, 780, 8200, 690, 9000, 0},
    },
}

-- A proxy also rejects writes to keys that already exist in the source table.
local function readonly(values)
    return setmetatable({}, {
        __index = values, __metatable = false,
        __newindex = function() error("Read-only powertrain profile", 2) end,
    })
end

local function interpolate(points, rpm)
    if rpm <= points[1] then return points[2] end
    for i = 3, #points, 2 do
        if rpm <= points[i] then
            local fraction = (rpm - points[i-2]) / (points[i] - points[i-2])
            return points[i-1] + fraction * (points[i+1] - points[i-1])
        end
    end
    return 0
end

for id, p in ipairs(profiles) do
    local curve = p.curve
    if curve then
        p.idle, p.redline, p.curve = curve[1], curve[#curve-1], nil
        function p.torque(rpm) return interpolate(curve, rpm) end
    else
        p.idle, p.ratios, p.reverse = 0, {1}, 1
        function p.torque(rpm)
            if rpm <= 0 then return p.peak end
            if rpm >= p.redline then return 0 end
            return min(p.peak, p.watts * 30 / (math.pi * rpm))
        end
    end
    p.gears = #p.ratios
    p.ratios[-1], p.ratios[0] = p.reverse, 0
    p.ratios = readonly(p.ratios)
    profiles[id] = readonly(p)
end

return profiles
