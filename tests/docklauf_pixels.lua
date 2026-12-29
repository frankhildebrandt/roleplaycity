-- Only exposed insteps or toes should change when switching the skin below the quarter.
local function capture(sheet, body, skin)
    sheet(body, "coverage", skin)
    local path = "build/docklauf-coverage.raw"
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(path))
    return pixels
end

local function changed(a, b, cut)
    local width, height = window.renderSize()
    local size = width / 4
    assert(size == height / 7 and #a == width * height * 4 and #a == #b)
    local x = (cut - 165) % 4 * size
    local y = math.floor((cut - 165) / 4) * size
    local count = 0
    for row = math.ceil(size * 0.62), math.floor(size * 0.82) do
        for column = 2, size - 3 do
            local at = ((y + row) * width + x + column) * 4 + 1
            if math.abs(a:byte(at) - b:byte(at)) > 16 then count = count + 1 end
        end
    end
    return count
end

return function(sheet, body)
    local a, b = capture(sheet, body, 1), capture(sheet, body, 6)
    for cut = 165, 192 do
        local count = changed(a, b, cut)
        local open = cut == 168 or cut == 185 or cut == 187 or cut == 188 or cut == 191
        assert(open and count > 20 or not open and count == 0,
            ("Rig %d, shoe %d, %d changed pixels"):format(body, cut, count))
    end
    print(("PASS Docklauf | rig %d, five exposed feet and 23 opaque uppers"):format(body))
end
