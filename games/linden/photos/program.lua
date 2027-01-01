local Optics = require("games.linden.photos.optics")
local Settings = require("games.linden.photos.settings")
-- Finds the values that the photographer left to the camera.
local Program = {stop = 2.8, steady = 1 / 60, iso = 100, freeze = 1 / 250}
local log, max, min, sqrt = math.log, math.max, math.min, math.sqrt

local function limits(key)
    local values = Settings.fields[key].values
    return values[1], values[#values]
end

local function within(key, value)
    local low, high = limits(key)
    return max(low, min(high, value))
end

local function smooth(low, high, value)
    local t = max(0, min(1, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)
end

-- The exposure value that shows the island as the game does. Full sun has 15, a street under its lamps 3. The game
-- keeps its rooms as bright as the street outside, so they have no value of their own.
function Program.light(climate)
    if not climate then return 15 end
    local day = smooth(-0.14, 0.35, climate.sun[2])
    return 3 + day * (12 - 2.5 * climate.weather[1] - climate.weather[3])
end

local function seconds(stop, iso, light) return stop * stop * 100 / (iso * 2^light) end
local function iso(stop, time, light) return stop * stop * 100 / (time * 2^light) end

-- Fill in the open values for this light. A short exposure comes first, then clean film.
function Program.expose(wanted, light)
    local stop, time, film = wanted.stop, wanted.seconds, wanted.iso
    if not stop then
        stop = time and film and within("stop", sqrt(time * film / 100 * 2^light)) or Program.stop
    end
    if not time then
        time = within("seconds", seconds(stop, film or Program.iso, light))
        if not film then time = min(time, Program.steady) end
    end
    return stop, time, film or within("iso", iso(stop, time, light))
end

local function grain(film) return min(1, 0.0625 * sqrt(film / 100)) end

-- Everything the picture needs to know. "real" tells that the lens, the shutter and the film show their traits. With
-- all of them on automatic the photograph looks like the game. "over" counts the doublings of light above a correct
-- exposure. They belong to the photographer alone once nothing is automatic.
function Program.resolve(wanted, light)
    local manual = wanted.stop and wanted.seconds and wanted.iso and true or false
    local stop, time, film = Program.expose(wanted, light - (manual and 0 or wanted.bias))
    local real = (wanted.stop or wanted.seconds or wanted.iso or wanted.focus) and true or false
    return {
        stop = stop, seconds = time, iso = film, real = real, manual = manual,
        over = manual and light - Optics.value(stop, time, film) or wanted.bias,
        grain = wanted.grain or real and grain(film) or 0,
        moving = real and time > Program.freeze + 1e-9,
        developed = real or wanted.kelvin ~= 6500 or wanted.vignette > 0 or (wanted.grain or 0) > 0,
    }
end

return Program
