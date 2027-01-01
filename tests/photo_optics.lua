-- The arithmetic of the camera: lens, exposure, the frames of one photograph and the packets it holds back.
local Optics = require("games.linden.photos.optics")
local Program = require("games.linden.photos.program")
local Series = require("games.linden.photos.series")
local Settings = require("games.linden.photos.settings")
local Tape = require("engine.client.tape")

local function near(a, b, tolerance)
    assert(math.abs(a - b) <= (tolerance or 1e-6) * math.max(1, math.abs(b)), ("%s instead of %s"):format(a, b))
end

local function wanted(values)
    local all = Settings.new()
    for key, value in pairs(values or {}) do all[key] = value end
    return all
end

-- A 24 mm lens covers 53 degrees of a 24 mm high picture, also below the bars of a tall window.
near(Optics.fov(24), 53.130102, 1e-6)
near(Optics.focal(Optics.fov(85)), 85)
local high, wide = Optics.crop(1280, 800)
near(high, 0.9)
near(wide, 1)
near(Optics.focal(Optics.fov(50, high), high), 50)
assert(Optics.fov(50, high) > Optics.fov(50))

-- 85 mm at f/1.4 and two metres: the background becomes a disc of 2.7 mm on the film.
near(2 * 24 * Optics.disc(85, 1.4, 2), 2.695, 1e-3)
near(Optics.disc(85, 11, 2) / Optics.disc(85, 1.4, 2), 1.4 / 11)
near(Optics.opening(50, 2), 0.0125)
local close, far = Optics.zone(50, 8, 3)
assert(close > 2.3 and close < 2.4 and far > 4.1 and far < 4.3, "The sharp zone of 50 mm at f/8")
assert(select(2, Optics.zone(20, 11, 3)) == math.huge)

near(Optics.value(16, 1 / 125, 100), 15, 0.01)
near(Optics.value(4, 1, 1600), 0)
local r, g, b = Optics.balance(6500)
assert(r == 1 and g == 1 and b == 1)
r, _, b = Optics.balance(3200)
assert(r < 0.8 and b > 1.5, "A low setting has to take the yellow out of lamp light")
near(0.2126 * r + 0.7152 * select(2, Optics.balance(3200)) + 0.0722 * b, 1)

-- Whatever is fixed, the open values make up for it until they reach their end.
for _, light in ipairs({15, 9, 3}) do
    for _, fixed in ipairs({{stop = 1.4}, {stop = 11}, {iso = 800}, {seconds = 1 / 250}, {stop = 4, seconds = 1 / 60},
                            {seconds = 1 / 30, iso = 400}, {stop = 5.6, iso = 200}}) do
        local stop, seconds, iso = Program.expose(wanted(fixed), light)
        for key, value in pairs({stop = stop, seconds = seconds, iso = iso}) do
            local scale = Settings.fields[key].values
            assert(value >= scale[1] - 1e-9 and value <= scale[#scale] + 1e-9, key)
            if fixed[key] then assert(value == fixed[key]) end
        end
    end
end
near(Optics.value(Program.expose(wanted({stop = 1.4}), 3)), 3)
near(Optics.value(Program.expose(wanted({seconds = 1 / 500}), 12)), 12)

local plain = Program.resolve(wanted(), 15)
assert(not plain.developed and not plain.real and not plain.moving and plain.over == 0 and plain.grain == 0)
local lifted = Program.resolve(wanted({bias = 1}), 15)
assert(lifted.over == 1 and not lifted.real)
local own = Program.resolve(wanted({stop = 16, seconds = 1 / 125, iso = 100, bias = 2}), 15)
assert(own.manual and math.abs(own.over) < 0.05, "Nothing corrects a picture that is set by hand")
near(Program.resolve(wanted({stop = 16, seconds = 1 / 125, iso = 200}), 15).over - own.over, 1)
assert(Program.resolve(wanted({iso = 12800}), 3).grain > 5 * Program.resolve(wanted({iso = 100}), 3).grain)
assert(Program.resolve(wanted({iso = 12800, grain = 0}), 3).grain == 0)
assert(Program.resolve(wanted({grain = 0.5}), 3).developed and not Program.resolve(wanted({grain = 0}), 3).developed)
assert(not Program.resolve(wanted({seconds = 1 / 250}), 9).moving and Program.resolve(wanted({seconds = 1 / 30}), 9).moving)

-- All frames of a raster weigh the same, cover the lens evenly and run through the whole exposure.
local function inspect(series)
    local shares, right, up, farthest, before = {}, 0, 0, 0, -1
    for number = 0, series.count - 1 do
        local pass = Series.pass(series, number)
        shares[pass.raster] = (shares[pass.raster] or 0) * (1 - pass.share) + pass.share
        right, up = right + pass.right, up + pass.up
        farthest = math.max(farthest, math.sqrt(pass.right^2 + pass.up^2))
        assert(pass.time >= before and pass.time <= series.seconds)
        assert(pass.last == (number >= series.count - series.rasters))
        before = pass.time
    end
    for raster = 0, series.rasters - 1 do near(shares[raster], 1) end
    assert(math.abs(right / series.count) < 0.1 * series.opening + 1e-9)
    assert(math.abs(up / series.count) < 0.1 * series.opening + 1e-9)
    near(farthest, series.opening)
end
local open = Program.resolve(wanted({stop = 1.4}), 15)
local portrait = Series.new(3840, 4, open, 85, 2)
assert(portrait.rasters == 1 and portrait.count > 64 and portrait.count % 16 == 0 and portrait.seconds == 0)
assert(portrait.opening < Optics.opening(85, 1.4) and portrait.disc < Optics.disc(85, 1.4, 2) / 4)
inspect(portrait)
assert(Series.new(1920, 2, Program.resolve(wanted({stop = 16, seconds = 1 / 500}), 15), 20, 5).count == 4)
local large = Series.new(7680, 2, open, 85, 2)
assert(large.rasters == 4 and large.width == 3840 and large.count == 4 * large.rounds)
inspect(large)
local night = Program.resolve(wanted({seconds = 2, stop = 8}), 3)
local trails, sheet = Series.new(3840, 4, night, 28, 10), Series.new(7680, 4, night, 28, 10)
assert(trails.count == 480 and trails.seconds == 2 and sheet.count < 1.1 * trails.count, "The time decides, not the size")
inspect(trails)
inspect(sheet)

-- The points that a resting scene shows at the sharp distance stay where they are through every part of the lens.
local pass = Series.pass(portrait, 5)
local factor = 2 * 85 / 24 / 2
near(pass.x + pass.right * factor * 9 / 16, 2 * ((0.5 + 5 * 0.7548776662) % 1 - 0.5) / 3840, 1e-9)

-- A held packet arrives later, in the same order and at its own time.
local clockNow, now, log = clock.now, 10, {}
clock.now = function() return now end
local session = {players = {"first"}, open = {}, tick = 1, replication = {receive = function(_, data) log[#log + 1] = data end}}
local tape = Tape.new(session)
now = 10.2
tape:object("a")
now = 10.3
tape:snapshot({players = {"second"}, open = {}, tick = 2})
now = 10.6
tape:object("b")
tape:play(0.1)
assert(#log == 0 and tape.players[1] == "first")
tape:play(0.35)
assert(table.concat(log) == "a" and tape.players[1] == "second" and tape.tick == 2)
tape:close()
assert(table.concat(log) == "ab" and not session.tape)
clock.now = clockNow
