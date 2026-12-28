-- Exercise the hidden game canvas without creating a swapchain or a client session.
window.open(640, 480, "GPU display", true)
window.limit(0)
local driver = arg[4] or (jit.os == "OSX" and "metal" or "vulkan")
assert(window.backend() == driver)
assert(not window.visible() and not window.focused() and not window.closing())
assert(not input.capture(true) and not input.captured())
assert(input.capture(false) and input.codepoint() == 0)
local _, _, mw, mh = window.monitor()
assert(mw > 0 and mh > 0)

local prefix = (arg[3] or "build") .. "/gpu-display-" .. tostring(clock.now()):gsub("%.", "")
local function capture(extension)
    local path = prefix .. extension
    assert(window.screenshot(path))
    local file = assert(io.open(path, "rb"))
    local data = assert(file:read("*a"))
    file:close()
    assert(os.remove(path))
    return data
end

local function number(bytes, start)
    local a, b, c, d = bytes:byte(start, start + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
end

-- A failed tile load must reach the client even when it runs after submission.
window.begin()
local ok, message = pcall(window.finish, function() error("tile error") end)
assert(not ok and tostring(message):find("tile error", 1, true))
window.begin()
window.finish()

window.limit(60)
window.minimum(320, 200)
for _, size in ipairs({{640, 480}, {575, 421}, {320, 200}}) do
    window.resize(unpack(size))
    local w, h = window.size()
    assert(math.abs(w - size[1]) <= 1 and math.abs(h - size[2]) <= 1)
    window.begin()
    local pw, ph = window.renderSize()
    assert(pw >= w and ph >= h)
    local function pixel(bytes, x, y)
        assert(#bytes == 4 * pw * ph)
        local offset = 4 * (math.floor(y * ph / h) * pw + math.floor(x * pw / w))
        return bytes:sub(offset + 1, offset + 4)
    end
    overlay.clear(0x194f73)
    overlay.rect(8, 8, 24, 24, 0, 0xd12882)
    local first = capture(".raw")
    assert(pixel(first, 16, 16) == string.char(209, 40, 130, 255))
    assert(pixel(first, 16, h - 16) == string.char(25, 79, 115, 255))
    overlay.rect(8, h - 32, 24, 24, 0, 0x2266ee)
    local second = capture(".raw")
    assert(pixel(second, 16, 16) == pixel(first, 16, 16))
    assert(pixel(second, 16, h - 16) == string.char(34, 102, 238, 255))
    local png = capture(".png")
    assert(png:sub(1, 8) == "\137PNG\r\n\26\n")
    assert(number(png, 17) == pw and number(png, 21) == ph)
    local calls = 0
    window.finish(function() calls = calls + 1 end)
    assert(calls == 1 and window.syncGPU() and not window.visible())
    print(("PASS %s | %d x %d (%d x %d px)"):format(driver, w, h, pw, ph))
end
