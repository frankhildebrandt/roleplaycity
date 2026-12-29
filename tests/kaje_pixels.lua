-- Change only the underlying skin. Exposed knees and open shoes must change, opaque panels must not.
local function capture(sheet, body, skin)
    sheet("coverage.raw", body, function(p, look, i, height, centre)
        if i <= 9 then p.yaw = 0 end
        look.skin = skin
        look.hipWidth, look.glutes, look.thighSize, look.calfSize = 9, 9, 9, 9
        return height, centre
    end)
    local path = "build/kaje-coverage.raw"
    local file = assert(io.open(path, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(path))
    return pixels
end

local function changed(a, b, tile, top, bottom, margin)
    local w, h = window.renderSize()
    local size = w / 4
    assert(w == h and #a == w * h * 4 and #a == #b)
    local x = (tile - 1) % 4 * size
    local y = math.floor((tile - 1) / 4) * size
    local count = 0
    for row = math.ceil(size * top), math.floor(size * bottom) do
        for column = math.ceil(size * margin), math.floor(size * (1 - margin)) do
            local at = ((y + row) * w + x + column) * 4 + 1
            if math.abs(a:byte(at) - b:byte(at)) > 16 then count = count + 1 end
        end
    end
    return count
end

return function(sheet, body)
    local a, b = capture(sheet, body, 1), capture(sheet, body, 6)
    for i = 1, 16 do
        local label = ("Rig %d tile %d"):format(body, i)
        if i <= 6 then
            assert(changed(a, b, i, 0.34, 0.85, 0.20) == 0, label .. " exposed leg")
        elseif i <= 9 then
            assert(changed(a, b, i, 0.25, 0.49, 0.42) == 0, label .. " exposed waist")
            assert(changed(a, b, i, 0.72, 0.84, 0.15) > 100, label .. " covered knee")
        elseif i == 14 or i == 16 then
            assert(changed(a, b, i, 0.38, 0.59, 0.10) > 100, label .. " missing instep")
        else
            assert(changed(a, b, i, 0.41, 0.81, 0.04) == 0, label .. " exposed foot")
        end
    end
end
