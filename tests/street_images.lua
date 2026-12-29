local Changes = require("tests.surface_changes")

local function read(path)
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(path))
    return pixels
end

-- At 14:00 a linden shades the near west lane. Use the brightest of three other
-- asphalt patches so a new building may shade part of the road as well.
local function crossingShadow(pixels, width, height)
    local function asphalt(u, v)
        local total, count = 0, 0
        for y = math.floor(height * (v - 0.03)), math.floor(height * (v + 0.03)) do
            for x = math.floor(width * (u - 0.03)), math.floor(width * (u + 0.03)) do
                local i = (y * width + x) * 4 + 1
                local r, g, b = pixels:byte(i, i + 2)
                total, count = total + r + g + b, count + 3
            end
        end
        return total / count
    end
    local shade = asphalt(0.29, 0.90)
    local sun = math.max(asphalt(0.29, 0.15), asphalt(0.72, 0.15), asphalt(0.72, 0.90))
    print(("Crossing asphalt: %.1f in shade, %.1f in sun"):format(shade, sun))
    assert(sun - shade > 40, "Missing or misplaced tree shadow at the crossing")
end

-- Weathered paint has gaps. Require a majority of 21 samples down each stripe.
local function painted(pixels, width, height, x)
    local white = 0
    for row = 40, 60 do
        local i = (math.floor(height*row/100)*width + x)*4 + 1
        local r, g, blue = pixels:byte(i, i + 2)
        if math.min(r, g, blue) > 168 and r - blue < 46 then white = white + 1 end
    end
    return white >= 11
end

-- The overhead view looks through the open centre, with six stripes west and three east.
local function crossing(pixels, width, height)
    crossingShadow(pixels, width, height)
    local function stripes(a, b)
        local span, count = 0, 0
        for x = math.floor(width*a), math.floor(width*b) do
            if painted(pixels, width, height, x) then
                span = span + 1
                if span == math.floor(width * 0.013) then count = count + 1 end
            else
                span = 0
            end
        end
        return count
    end
    local west, east = stripes(0.185, 0.51), stripes(0.63, 0.816)
    assert(west == 6 and east == 3, ("Crosswalk incomplete: %d / %d"):format(west, east))
end

-- Sub-millimetre translations separate a moving edge from two surfaces fighting for depth.
return function(name, output, camera, render)
    if name ~= "querung" and name ~= "markt" and name ~= "oststrand" and name ~= "stadtring" then return end
    local width, height = window.renderSize()
    local path = output .. "/probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local changes = Changes.new(width, height)
    for frame = 0, 7 do
        render(path)
        local pixels = read(path)
        changes:sample(pixels)
        if frame == 0 and name == "querung" then crossing(pixels, width, height) end
        for _, p in ipairs({camera.eye, camera.target}) do p.x, p.z = p.x + 0.00005, p.z + 0.00004 end
    end
    local repeated = changes:count()
    local road = changes:count(name == "querung" and 0 or math.floor(height * 0.60))
    print(("Flicker %s: %d unstable pixels, %d in road view"):format(name, repeated, road))
    assert(road < width * height / 100000, "Unstable pavement: " .. name)
    assert(changes.peak > 0 and repeated < width * height / 10000, "Unstable or empty image: " .. name)
end
