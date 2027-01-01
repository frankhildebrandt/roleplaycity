local Optics = require("games.linden.photos.optics")
-- Spreads one photograph over many frames: over the area of its pixels, the opening of the lens and the exposure.
local Series = {blur = 0.0045, most = 256, longest = 1920, rate = 240}
local ceil, cos, floor, max, min, sin, sqrt = math.ceil, math.cos, math.floor, math.max, math.min, math.sin, math.sqrt
local golden, overlap = math.pi * (3 - sqrt(5)), 1.5

local function divisor(a, b)
    while b > 0 do a, b = b, a % b end
    return a
end

-- Visit all points of the lens in an order that has nothing to do with the time.
local function scatter(rounds)
    local step = max(1, floor(rounds * 0.618))
    while divisor(step, rounds) ~= 1 do step = step + 1 end
    return step
end

-- Each frame already blurs a little, see bokeh.fs. So few points of the lens are enough to close the gaps. The small
-- discs overlap by this much, or the rim of a lamp would show their number.
local function rounds(values, factor, disc, rasters)
    local lens = min(Series.most, (disc / Series.blur)^2)
    local time = values.moving and max(32, min(Series.longest, values.seconds * Series.rate) / rasters) or 1
    local least = factor * factor
    return ceil(max(least, lens, time) / least) * least
end

-- "focal" and "focus" describe the lens, "values" come from Program.resolve().
function Series.new(width, factor, values, focal, focus)
    local stride = width == 7680 and 2 or 1
    local self = {stride = stride, rasters = stride * stride, width = width / stride, height = width / stride * 9 / 16,
                  seconds = values.moving and values.seconds or 0, focus = focus, focal = focal}
    local disc = values.real and Optics.disc(focal, values.stop, focus) or 0
    self.rounds = rounds(values, factor, disc, self.rasters)
    self.order, self.count = scatter(self.rounds), self.rounds * self.rasters
    local small = overlap / sqrt(self.rounds)
    self.opening = values.real and Optics.opening(focal, values.stop) * max(0, 1 - small / 2) or 0
    self.disc = disc * small
    return self
end

-- How far out a point of the spiral lies. The last ones share the rim, which keeps the disc of a lamp round.
local function reach(k, rounds)
    local rim = floor(2 * sqrt(rounds))
    return k >= rounds - rim and 1 or sqrt((k + 0.5) / (rounds - (rim + 1) / 2))
end

-- Where a raster lies, as a share of the picture to the right and up.
local function raster(series, index)
    return ((2 * (index % series.stride) + 1) / series.stride - 1) / (2 * series.width),
        (1 - (2 * floor(index / series.stride) + 1) / series.stride) / (2 * series.height)
end

-- The pass with this number, starting at zero. All rasters take turns, so each of them sees the whole exposure.
-- They look through the same points of the lens, or edges would show the lines of the rasters.
-- "x" and "y" move the picture in clip space, "right" and "up" the eye in metres.
function Series.pass(series, number)
    local index, round = number % series.rasters, floor(number / series.rasters)
    local x, y = raster(series, index)
    local side = series.stride
    local u, v = (0.5 + round * 0.7548776662) % 1 - 0.5, (0.5 + round * 0.5698402910) % 1 - 0.5
    local k = round * series.order % series.rounds
    local radius = series.opening * reach(k, series.rounds)
    local angle = golden * k
    local right, up = radius * cos(angle), radius * sin(angle)
    local high = 2 * series.focal / Optics.height / series.focus
    return {
        raster = index, share = 1 / (round + 1), last = round == series.rounds - 1,
        shiftX = x, shiftY = y, right = right, up = up,
        x = 2 * (x + u / (series.width * side)) - right * high * 9 / 16,
        y = 2 * (y + v / (series.height * side)) - up * high,
        time = series.seconds * number / series.count,
    }
end

return Series
