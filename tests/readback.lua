-- Render a different frame marker on every pass and check every scanline of the download.
assert(os.ensureDirectory("build"))
window.open(1560, 900, "Bildübertragung", true)
assert(not window.visible())
window.limit(0)
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local renderer = Renderer.new(1024, require("engine.client.shader"))
local player = {id = 1, speed = 0, yaw = 0.1, x = 0, z = 0, state = {wave = 0, look = Look.encode(Look.neutral())}}
local path = "build/readback-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local failures, count = 0, tonumber(arg[3]) or 48
for i = 1, count do
    local r, g, b = i * 31 % 256, i * 79 % 256, i * 67 % 256
    window.begin()
    overlay.clear(r * 65536 + g * 256 + b)
    local width, height = window.size()
    for cell = 1, 8 do
        local actor, look = Avatar.new(), Look.neutral()
        look.body, look.trousers, look.lower = cell > 4 and 2 or 1, 8, 4
        look.stockings, look.stockingsColor = 2 + i % (Look.limits.stockings - 1), cell
        player.state.look = Look.encode(look)
        local x = ((cell - 1) % 4 + 0.5) * width / 4
        local y = (cell > 4 and 0.75 or 0.25) * height
        actor:studioShadow(renderer, player, 0, 0.4, 2.6)
        overlay.clip(math.floor(x - width/9), math.floor(y - height/4), math.floor(width * 2/9), math.floor(height/2))
        renderer:studio(4.12, 0.4, 26, x, y, true)
        actor:draw(renderer, player, 0)
        renderer:finish()
        overlay.unclip()
    end
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    local w, h = window.renderSize()
    assert(#data == w * h * 4)
    local pixel = string.char(r, g, b)
    local wrong = 0
    for y = 0, h - 1 do
        local start = (w * y + math.floor(w * (y % 4) / 4)) * 4 + 1
        if data:sub(start, start + 2) ~= pixel then wrong = wrong + 1 end
    end
    if wrong > 0 then
        print(("Expected %d %d %d, received %d %d %d"):format(r, g, b, data:byte(1, 3)))
        print(("Frame %d: %d of %d scanlines stale"):format(i, wrong, h))
        failures = failures + 1
    end
end
assert(os.remove(path))
assert(failures == 0, failures .. " corrupted frames")
print("PASS readback | " .. count .. " consecutive frames")
