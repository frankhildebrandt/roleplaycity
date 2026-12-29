local Changes = require("tests.surface_changes")
local views = {kapitaenshof = true, nordwall = true, pass = true, tannengrund = true, korn = true}

-- In the reference courtyard, look for the warm brick course and the lawn on either side.
local function courtyard(pixels, width, height)
    local function difference(from, to)
        local sum, n = 0, 0
        for y = math.floor(height*0.83), math.floor(height*0.92) do
            for x = math.floor(width*from), math.floor(width*to) do
                local i = 4*(y*width+x)+1
                local r, g = pixels:byte(i, i+1)
                sum, n = sum + r-g, n+1
            end
        end
        return sum/n
    end
    assert(difference(0.38,0.49) > 10, "Missing brick walk in the courtyard")
    assert(difference(0.10,0.24) < 0 and difference(0.66,0.92) < 0, "Lawn lost in the courtyard")
end

-- Sweep the same view by fractions of a pixel to expose overlapping courses and depth fighting.
return function(name, output, camera, render)
    if not views[name] then return end
    local width, height = window.renderSize()
    local path = output .. "/alleys-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local changes = Changes.new(width, height)
    for frame = 0, 7 do
        render(path)
        local file = assert(io.open(path, "rb"))
        local pixels = file:read("*a")
        file:close()
        assert(os.remove(path))
        changes:sample(pixels)
        if frame == 0 and name == "kapitaenshof" then courtyard(pixels, width, height) end
        for _, p in ipairs({camera.eye, camera.target}) do p.x, p.z = p.x + 0.00005, p.z + 0.00004 end
    end
    local row = math.floor(height*0.60)
    local ground = changes:count(row)
    -- In the captain's court the lane and its edging run between two foreground hedges.
    local walk = name == "kapitaenshof" and changes:count(row, width*0.28, width*0.61) or ground
    print(("Flicker %s: %d foreground pixels, %d in walk view"):format(name, ground, walk))
    assert(walk < width*height/100000, "Unstable paving: " .. name)
    assert(changes.peak > 0 and ground < width*height/20000, "Unstable or empty image: " .. name)
end
