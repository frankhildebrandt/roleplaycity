-- Clouds with height stand where the flat map has them, are round instead of frayed, drift with the map, follow the
-- weather without a jump and are complete at once after a leap.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(420, 320, "Billows test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP billows | the reference renderer keeps its flat clouds")
    return
end
local sky = Geometry.new()
sky:triangle(-90, 40, -90, 90, 40, -90, -90, 40, 90, 0x08ffffff)
sky:triangle(90, 40, -90, 90, 40, 90, -90, 40, 90, 0x08ffffff)
sky:upload()
local now, place = 0, 0

-- Look up into the sky for a number of frames and return the last picture. The clock runs meanwhile.
local function look(view)
    now, place = view.time or now, view.place or place
    for i = 1, view.frames or 1 do
        now = now + 1 / 60
        window.begin()
        local cover = view.from and view.from + (view.cover - view.from) * i / view.frames or view.cover or 0.1
        renderer:atmosphere(0.3, view.sun or 0.7, 0.6, 0, cover, 0, 0, 0)
        renderer:beginLayer(0, place, 0, 0, 0.3, 0.7, 0.6, 40)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(place, 0, 0, place, 9, -10, 60, 0x101828, 0x101828, now, 200)
        renderer:draw(sky, place, 0, 0, 0, 0, 0)
        renderer:finish()
        renderer:endEffects()
        if i < (view.frames or 1) then window.finish() end
    end
    return Picture.take()
end

local function switch(on) renderer:film({hdr = true, billows = on}) end
local function restart()
    switch(false)
    switch(true)
end

-- Red tells cloud from blue sky. Read it on a grid over the picture.
local function grid(picture)
    local values = {}
    for y = 1, 12 do
        for x = 1, 16 do values[#values + 1] = Picture.tone(picture, x / 17, y / 13)[1] end
    end
    return values
end
local function mean(values)
    local sum = 0
    for _, value in ipairs(values) do sum = sum + value end
    return sum / #values
end
local function likeness(a, b)
    local ma, mb, ab, aa, bb = mean(a), mean(b), 0, 0, 0
    for i = 1, #a do
        local x, y = a[i] - ma, b[i] - mb
        ab, aa, bb = ab + x * y, aa + x * x, bb + y * y
    end
    return ab / math.sqrt(aa * bb)
end
-- The largest and the mean change between two grids.
local function change(a, b)
    local most, sum = 0, 0
    for i = 1, #a do
        local step = math.abs(a[i] - b[i])
        most, sum = math.max(most, step), sum + step
    end
    return most, sum / #a
end

-- How much the picture bends across and along the towers of the clouds, above the edge of the sky. Fringes hang upright, so they
-- bend it more across. Round heads and level bases do the opposite.
local function bends(picture)
    local step, across, along = math.floor(picture.height / 100), 0, 0
    local function red(x, y) return (picture.pixels:byte(4 * (y * picture.width + x) + 1)) end
    for y = math.floor(0.25 * picture.height), math.floor(0.72 * picture.height), 2 do
        for x = step, picture.width - step - 1, 2 do
            local here = 2 * red(x, y)
            across = across + math.abs(here - red(x - step, y) - red(x + step, y))
            along = along + math.abs(here - red(x, y - step) - red(x, y + step))
        end
    end
    return across, along
end

switch(false)
local flat = grid(look({time = 40}))
switch(true)
local tall = grid(look({time = 40}))
local alike, _, differs = likeness(flat, tall), change(flat, tall)
print(("billows beside the flat map %.2f alike, %.1f apart"):format(alike, differs))
assert(alike > 0.55, "The clouds stand somewhere else")
assert(differs > 3, "The clouds stay flat")

local across, along = 0, 0
for i = 1, 6 do
    local x, y = bends(look({time = 700 * i}))
    across, along = across + x, along + y
end
print(("billows bend the picture %.2f times as much across as along"):format(across / along))
assert(across < 0.84 * along, "The clouds fray into upright fringes")

-- A leap in time shows the same sky as a picture that has just been started.
look({time = 900, frames = 3})
local leapt = grid(look({time = 40}))
local most = change(leapt, tall)
print(("billows after a leap %.1f"):format(most))
assert(most < 1.5, "A leap leaves the clouds of another time behind")

-- Two pictures blend while the next one grows. None of their borders shows.
local before, worst = grid(look({time = 40})), 0
for _ = 1, 100 do
    local after = grid(look({}))
    worst, before = math.max(worst, (change(before, after))), after
end
print(("billows from frame to frame %.1f"):format(worst))
assert(worst < 3, "The clouds jump")
restart()
local fresh = grid(look({time = now}))
local _, late = change(before, fresh)
switch(false)
local drifted = likeness(grid(look({time = now})), fresh)
print(("billows after 100 frames %.1f behind, %.2f like the flat map"):format(late, drifted))
assert(late < 1.5 and drifted > 0.55, "The clouds do not drift along")

-- The sky closes within four seconds, as it does in the shortest change of weather.
local function closing()
    local before, worst = grid(look({time = 40, cover = 0.1})), 0
    for i = 1, 240 do
        local after = grid(look({cover = 0.1 + 0.85 * i / 240}))
        worst, before = math.max(worst, (change(before, after))), after
    end
    return worst
end
local plain = closing()
restart()
worst = closing()
print(("billows while the sky closes %.1f, flat %.1f"):format(worst, plain))
assert(worst < 8, "The weather jumps")
local settled = grid(look({cover = 0.95, frames = 80}))
restart()
local _, rest = change(settled, grid(look({time = now, cover = 0.95})))
assert(rest < 1.5, "The closed sky does not arrive")

-- The flat sky comes back as it was.
switch(false)
assert(change(flat, grid(look({time = 40}))) == 0, "The switch leaves traces")
print("PASS billows")
