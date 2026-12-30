-- Reads the finished picture back and measures colours in it.
local Picture = {}
local name = "/picture-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"

local function path(directory) return (directory or arg[3] or "build") .. name end

local function read(file)
    local width, height = window.renderSize()
    local stream = assert(io.open(file, "rb"))
    local pixels = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file))
    return {pixels = pixels, width = width, height = height}
end

-- Finish the current frame and return its pixels.
function Picture.take(directory)
    local file = path(directory)
    assert(window.screenshot(file))
    window.finish()
    return read(file)
end

-- The pixels of a whole frame of the game.
function Picture.frame(client, time)
    local file = path()
    client:render(time, file)
    return read(file)
end

-- Mean red, green and blue of a small square around a point, given as shares of the picture.
function Picture.tone(picture, u, v)
    local sum, count = {0, 0, 0}, 0
    for y = math.floor((v - 0.012) * picture.height), math.floor((v + 0.012) * picture.height) do
        for x = math.floor((u - 0.012) * picture.width), math.floor((u + 0.012) * picture.width) do
            local r, g, b = picture.pixels:byte(4 * (y * picture.width + x) + 1, 4 * (y * picture.width + x) + 3)
            sum[1], sum[2], sum[3], count = sum[1] + r, sum[2] + g, sum[3] + b, count + 1
        end
    end
    return {sum[1] / count, sum[2] / count, sum[3] / count}
end

-- Red against blue.
function Picture.warmth(picture, u, v)
    local seen = Picture.tone(picture, u, v)
    return seen[1] / seen[3]
end

return Picture
