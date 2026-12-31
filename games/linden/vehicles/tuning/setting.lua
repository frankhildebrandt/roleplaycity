-- The fine tuning of a car on top of its parts, in whole steps away from the factory. Zero is always the factory. The
-- ranges are wide on purpose and only end where the simulation or the wire would fail, so the log is what keeps order.
-- Keep the order and never narrow a range, since stored cars and the log use both. Append new fields.
local symbols = require("games.linden.symbols")
local Setting = {}
local governor = 280      -- km/h, the limiter that "pace" moves
local floor = math.floor

local function share(value) return ("%+d %%"):format(value) end

Setting.fields = {
    {key = "power", name = "Leistung", low = -90, high = 400, show = share},
    {key = "pace", name = "Abregelung", low = -240, high = 90, show = function(v) return governor + v .. " km/h" end},
    {key = "ratio", name = "Achsübersetzung", low = -50, high = 100, show = share},
    {key = "delay", name = "Schaltzeit", low = -90, high = 200, show = share},
    {key = "stop", name = "Bremskraft", low = -80, high = 300, show = share},
    {key = "hold", name = "Haftung", low = -70, high = 200, show = share},
    {key = "balance", name = "Haftung hinten", low = -50, high = 50, show = share},
    {key = "press", name = "Abtrieb", low = 0, high = 300, show = function(v) return ("%+d kg"):format(floor(1.93 * v + 0.5)) end},
    {key = "wind", name = "Luftwiderstand", low = -70, high = 200, show = share},
    {key = "heft", name = "Gewicht", low = -60, high = 150, show = share},
    {key = "centre", name = "Schwerpunkthöhe", low = -60, high = 80, show = share},
    {key = "spring", name = "Federhärte", low = -60, high = 300, show = share},
    {key = "height", name = "Bodenfreiheit", low = -60, high = 120, show = function(v) return ("%+d mm"):format(v) end},
}
Setting.width = 2 * #Setting.fields
Setting.none = ("0"):rep(Setting.width)

local byKey = {}
for _, field in ipairs(Setting.fields) do byKey[field.key] = field end

function Setting.field(key)
    return byKey[key]
end

function Setting.valid(key, value)
    local field = byKey[key]
    return value % 1 == 0 and value >= field.low and value <= field.high
end

-- Two symbols for each field. Steps up are even and steps down odd, so every value has exactly one spelling.
function Setting.write(fit)
    local digits = {}
    for i, field in ipairs(Setting.fields) do
        local value = fit[field.key] or 0
        local n = value >= 0 and 2 * value or -2 * value - 1
        digits[2*i - 1], digits[2*i] = symbols[n % 64], symbols[floor(n / 64)]
    end
    return table.concat(digits)
end

function Setting.read(code, start, fit)
    for i, field in ipairs(Setting.fields) do
        local low, high = symbols.index[code:byte(start + 2*i - 2)], symbols.index[code:byte(start + 2*i - 1)]
        if not low or not high then return false end
        local n = low + 64 * high
        fit[field.key] = n % 2 == 0 and n / 2 or -(n + 1) / 2
    end
    return true
end

function Setting.reset(fit)
    for _, field in ipairs(Setting.fields) do fit[field.key] = 0 end
end

-- Lay the fine tuning over the effects of the parts. Shares multiply, so a tuned engine profits as a whole. What only
-- exists here keeps its own name: pace in m/s, balance, wind and heft as shares.
function Setting.mix(total, fit)
    local function by(key) return (fit[key] or 0) / 100 end
    local function scale(effect, key) total[effect] = (1 + total[effect]) * (1 + by(key)) - 1 end
    scale("torque", "power")
    total.top, total.boost = total.top * (1 + by("power")), total.boost * (1 + by("power"))
    scale("final", "ratio")
    scale("shift", "delay")
    scale("brake", "stop")
    scale("grip", "hold")
    scale("lever", "centre")
    scale("stiff", "spring")
    total.front, total.rear = total.front + by("press") / 2, total.rear + by("press") / 2
    total.drop = total.drop - (fit.height or 0) / 1000
    total.balance, total.wind, total.heft = by("balance"), by("wind"), by("heft")
    total.pace = (fit.pace or 0) ~= 0 and (governor + fit.pace) / 3.6 or 0
end

return Setting
