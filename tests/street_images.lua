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

-- The overhead view looks through the open centre, with six stripes west and three east.
local function crossing(pixels, width, height)
    crossingShadow(pixels, width, height)
    local row = math.floor(height / 2) * width
    local function stripes(a, b)
        local span, count = 0, 0
        for x = math.floor(width*a), math.floor(width*b) do
            local i = (row + x) * 4 + 1
            local r, g, blue = pixels:byte(i, i + 2)
            if math.min(r, g, blue) > 168 and r - blue < 46 then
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
    local previous, counts, repeated, road = nil, {}, 0, 0
    local start = name == "querung" and 0 or 4 * width * math.floor(height * 0.60)
    for frame = 0, 7 do
        render(path)
        local pixels = read(path)
        assert(#pixels == 4 * width * height)
        if frame == 0 and name == "querung" then crossing(pixels, width, height) end
        if previous then
            for i = 1, #pixels, 4 do
                local r, g, b = pixels:byte(i, i + 2)
                local x, y, z = previous:byte(i, i + 2)
                if math.max(math.abs(r-x), math.abs(g-y), math.abs(b-z)) > 40 then
                    counts[i] = (counts[i] or 0) + 1
                    if counts[i] == 3 then
                        repeated = repeated + 1
                        if i > start then road = road + 1 end
                    end
                end
            end
        end
        previous = pixels
        for _, p in ipairs({camera.eye, camera.target}) do p.x, p.z = p.x + 0.00005, p.z + 0.00004 end
    end
    print(("Flicker %s: %d unstable pixels, %d in road view"):format(name, repeated, road))
    assert(road < width * height / 100000, "Unstable pavement: " .. name)
    assert(next(counts) and repeated < width * height / 10000, "Unstable or empty image: " .. name)
end
