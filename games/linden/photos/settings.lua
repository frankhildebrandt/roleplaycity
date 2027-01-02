-- What the photographer can choose. Without a value a field is on automatic.
local Settings = {}
local floor, max, min = math.floor, math.max, math.min

local stops = {1.4, 1.6, 1.8, 2, 2.2, 2.5, 2.8, 3.2, 3.5, 4, 4.5, 5, 5.6, 6.3, 7.1, 8, 9, 10, 11, 13, 14, 16}
local speeds = {4000, 3200, 2500, 2000, 1600, 1250, 1000, 800, 640, 500, 400, 320, 250, 200, 160, 125, 100, 80, 60, 50,
                40, 30, 25, 20, 15, 13, 10, 8, 6, 5, 4}
local times = {}
for i, speed in ipairs(speeds) do times[i] = 1 / speed end
for _, seconds in ipairs({0.3, 0.4, 0.5, 0.6, 0.8, 1, 1.3, 1.6, 2, 2.5, 3.2, 4, 5, 6, 8}) do times[#times + 1] = seconds end
local isos = {50, 64, 80, 100, 125, 160, 200, 250, 320, 400, 500, 640, 800, 1000, 1250, 1600, 2000, 2500, 3200, 4000, 5000,
              6400, 8000, 10000, 12800, 16000, 20000, 25600}

local function range(low, high, step)
    local values = {}
    for i = 0, floor((high - low) / step + 0.5) do values[i + 1] = low + i * step end
    return values
end

local function comma(format, value) return (format:format(value):gsub("%.", ",")) end

local function exposure(seconds)
    if seconds >= 0.29 then return comma(seconds % 1 == 0 and "%.0f s" or "%.1f s", seconds) end
    return ("1/%.0f"):format(1 / seconds)
end

local function percent(value) return value == 0 and "Aus" or ("%d %%"):format(value * 100 + 0.5) end

local function metres(value) return comma(value < 10 and "%.2f m" or "%.0f m", value) end

-- "auto" fields return to automatic, the others to "usual".
Settings.fields = {
    {key = "focal", name = "Brennweite", values = {10, 14, 17, 20, 24, 28, 35, 50, 70, 85, 105, 135, 200},
     text = function(value) return ("%.0f mm"):format(value) end},
    {key = "stop", name = "Blende", values = stops, auto = true,
     text = function(value) return comma(value % 1 == 0 and "f/%.0f" or "f/%.1f", value) end},
    {key = "seconds", name = "Zeit", values = times, auto = true, text = exposure},
    {key = "iso", name = "ISO", values = isos, auto = true, text = function(value) return ("%.0f"):format(value) end},
    {key = "bias", name = "Korrektur", values = range(-3, 3, 1 / 3), usual = 0,
     text = function(value) return comma(math.abs(value) < 0.01 and "±0" or "%+.1f", value) end},
    {key = "focus", name = "Fokus", values = {0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1, 1.2, 1.4, 1.6, 1.8, 2, 2.2, 2.5, 2.8, 3.2,
     3.6, 4, 4.5, 5, 6, 7, 8, 10, 12, 15, 20, 30, 50, 100, 300}, auto = true, text = metres},
    {key = "kelvin", name = "Weiß", values = range(2500, 10000, 250), usual = 6500,
     text = function(value) return ("%.0f K"):format(value) end},
    {key = "grain", name = "Körnung", values = range(0, 1, 0.1), auto = true, text = percent},
    {key = "vignette", name = "Vignette", values = range(0, 1, 0.1), usual = 0, text = percent},
    {key = "grid", name = "Raster", values = {false, true}, usual = false,
     text = function(value) return value and "Drittel" or "Aus" end},
    {key = "peaking", name = "Schärfehilfe", values = {false, true}, usual = true,
     text = function(value) return value and "An" or "Aus" end},
}
for index, field in ipairs(Settings.fields) do Settings.fields[field.key], field.index = field, index end

function Settings.new()
    local values = {}
    for _, field in ipairs(Settings.fields) do values[field.key] = field.usual end
    return values
end

-- The next value of a scale in this direction, seen from any value between its marks.
function Settings.step(field, from, steps)
    local values = field.values
    if type(values[1]) == "boolean" then return not from end
    local value = from
    for _ = 1, math.abs(steps) do
        local found
        for i = steps > 0 and 1 or #values, steps > 0 and #values or 1, steps > 0 and 1 or -1 do
            if (values[i] - value) * steps > 1e-4 * math.abs(value) + 1e-6 then found = values[i] break end
        end
        value = found or max(values[1], min(values[#values], value))
    end
    return value
end

-- The mark of the scale next to this value.
function Settings.nearest(field, from)
    local best = field.values[1]
    for _, value in ipairs(field.values) do
        if math.abs(math.log(value + 0.01) - math.log(from + 0.01)) < math.abs(math.log(best + 0.01) - math.log(from + 0.01)) then
            best = value
        end
    end
    return best
end

return Settings
