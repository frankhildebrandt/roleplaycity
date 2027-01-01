-- Usage: check3d ankunftsbilder
-- Draws the same people dressed at once and dressed over several frames. Both have to look the same, skin to hair.
local Avatar = require("games.linden.avatar")
local Cast = require("tests.arrival_cast")
local Studio = require("tests.studio")
local columns, rows = 6, 4
-- Two drawings of the same figure differ in up to this many pixels of its tile.
local noise = 250
window.open(1200, 1100, "Ankunft", true)
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

local function person(p, i)
    p.state.look, p.state.walk, p.yaw = Cast.look(i + 1), 1, i % 2 == 0 and 0.4 or 3.5
    p.state.gear = i % 3 == 0 and {back = "pack", hip = "holster"} or nil
    return 9, 1.1, 11
end

-- The clock only creeps, so that the later pose stays the same.
local function dress(avatar, player, time)
    for step = 5000, 1, -1 do
        local moment = time - step * 1e-6
        avatar:animate(player, moment, nil, nil, false, 5)
        Avatar.trim(moment)
        if not avatar.hidden and not avatar.fitting and not avatar.provisional then return end
        clock.sleep(1)
    end
    error("Somebody never arrives")
end

local function patiently(draw)
    local new = Avatar.new
    function Avatar.new(...)
        local avatar = new(...)
        function avatar:studioShadow(target, player, time, ...)
            dress(self, player, time)
            Avatar.studioShadow(self, target, player, time, ...)
        end
        return avatar
    end
    local picture = draw()
    Avatar.new = new
    return picture
end

local function sheet() return Studio.sheet(renderer, nil, columns, rows, person) end

-- Count the clearly different pixels of every tile.
local function compare(a, b)
    local counts, width, height = {}, a.width, a.height
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local at = 4 * (y * width + x)
            local r, g, b1 = a.pixels:byte(at + 1, at + 3)
            local u, v, w = b.pixels:byte(at + 1, at + 3)
            if math.max(math.abs(r - u), math.abs(g - v), math.abs(b1 - w)) > 8 then
                local tile = math.floor(y * rows / height) * columns + math.floor(x * columns / width) + 1
                counts[tile] = (counts[tile] or 0) + 1
            end
        end
    end
    return counts
end

local patient = patiently(sheet)
collectgarbage()
local counts, most = compare(patient, sheet()), 0
for tile, count in pairs(counts) do
    most = math.max(most, count)
    assert(count <= noise, ("Figure %d differs in %d pixels"):format(tile, count))
end
print(("PASS %d figures, at most %d pixels differ"):format(columns * rows, most))
