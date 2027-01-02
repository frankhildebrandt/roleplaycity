local Look = require("games.linden.character.look")
local Outfits = require("tests.clipping.outfits")

-- check3d clipping [seconds] [seed]    draws new outfits and saves a picture of the worst spots.
-- check3d clipping show <seed> ...     repeats single outfits of the same wardrobe.
-- check3d clipping known <seed> ...    repeats single outfits of the recorded wardrobe.
-- check3d clipping check | record      compares fixed outfits with the known spots, or stores them anew.
window.open(1500, 1200, "Clipping", true)
assert(not window.visible())
window.limit(0)
assert(os.ensureDirectory("build"))
local renderer = Renderer.new(1024, require("engine.client.shader"))
local Scan = require("tests.clipping.scan")
local Studio = require("tests.studio")

local function describe(spot)
    return ("%s %s body %d: %s through %s, %.1f cm2, %.1f mm deep, %.2f m high"):format(spot.outfit.seed,
        spot.outfit.stance, spot.outfit.look.body, spot.inner, spot.outer, spot.area, spot.gap, spot.height)
end

-- Turn the figure to the side of the spot and place the spot in the ring.
local function picture(name, spots)
    local columns, rows, distance, view = 5, 4, 1.9, 2 * math.tan(math.rad(13))
    Studio.sheet(renderer, name, columns, rows, function(p, i)
        local spot = spots[i]
        if not spot then
            -- Keep the figure of an unused tile out of sight.
            p.state.look = Look.encode(Look.neutral())
            return distance, 60, Scan.time
        end
        Scan.pose(p, spot.outfit).yaw = -spot.yaw
        p.center = -spot.aside / (view * distance)
        return distance, spot.height, Scan.time
    end, function(i, x, y)
        if not spots[i] then return end
        local last = 24
        for step = 1, last do
            local a, b = 2 * math.pi * (step - 1) / last, 2 * math.pi * step / last
            overlay.line(x + 46 * math.cos(a), y + 46 * math.sin(a), x + 46 * math.cos(b), y + 46 * math.sin(b), 2, 0xffffff)
        end
    end)
    print(("Picture: build/%s.png, row by row in the order below"):format(name))
    for i = 1, math.min(#spots, columns * rows) do print(("%2d  %s"):format(i, describe(spots[i]))) end
end

local function report(name, spots)
    table.sort(spots, function(a, b) return a.area > b.area end)
    if spots[1] then picture(name, spots) end
end

local function search(seconds, first)
    local stop, spots, outfits, faulty = clock.now() + seconds, {}, 0, 0
    Scan.search(first, Outfits.catalogue(), function(_, found)
        outfits, faulty = outfits + 1, faulty + (found[1] and 1 or 0)
        for _, spot in ipairs(found) do spots[#spots + 1] = spot end
        return clock.now() < stop
    end)
    report("clipping-" .. first, spots)
    print(("Clipping | %d of %d outfits from seed %d, %d spots"):format(faulty, outfits, first, #spots))
end

local function show(name, catalogue, seeds)
    local spots = {}
    for _, seed in ipairs(seeds) do
        for _, spot in ipairs(Scan.outfit(Outfits.draw(tonumber(seed), catalogue))) do spots[#spots + 1] = spot end
    end
    report(name, spots)
end

local mode = arg[3]
if mode == "show" then show("clipping-show", Outfits.catalogue(), {select(4, unpack(arg))})
elseif mode == "known" then
    show("clipping-known", require("tests.clipping.known").catalogue, {select(4, unpack(arg))})
elseif mode == "check" or mode == "record" then require("tests.clipping.baseline")[mode](report)
else search(tonumber(mode or 20), tonumber(arg[4] or os.time() % 1000000)) end
