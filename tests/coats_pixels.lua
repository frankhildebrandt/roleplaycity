local Look = require("games.linden.character.look")

-- Dye just the inner layer. Its colour must reach the camera through the opening, never through the back.
return function(sheet, pages)
    local name = "coats-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local w, h = window.renderSize()
    local tops = {front = 20, corset = 2, crop = 7, bikini = 1}
    local function capture(body, page, pose, color)
        sheet(body, name, function(p, look)
            look.outfit, look.top, look.topColor = 8, tops[pose] or 20, color
            if pose == "crop" or pose == "bikini" then
                look.swimTop, look.swimTopColor = 2, pose == "bikini" and color or 8
            end
            p.yaw = tops[pose] and 0 or math.pi
            if pose == "walk" then p.lead, p.speed = 33, 2.75 end
            if pose == "seat" then p.state.sitting = true end
            if pose == "broad" or pose == "slim" then
                for _, key in ipairs({"build", "fitness", "fullness", "belly", "hipWidth", "glutes",
                                      "thighSize", "armSize", "chest", "bust", "neckline"}) do
                    look[key] = pose == "broad" and Look.limits[key] or 1
                end
            end
        end, page)
        local path = "build/" .. name
        local file = assert(io.open(path, "rb"))
        local pixels = file:read("*a")
        file:close()
        assert(os.remove(path) and #pixels == w * h * 4)
        return pixels
    end

    local function difference(a, b, page, cut)
        local width, height = w / page.columns, h / page.rows
        local tile = cut - page.first
        local cx = (tile % page.columns + 0.5) * width
        local top = math.floor(tile / page.columns) * height
        -- The figure scales with tile height. Wider tiles still show exactly the same armholes.
        local count, half = 0, 0.086 * height
        for y = math.floor(top + height * 0.32), math.floor(top + height * 0.48) do
            for x = math.floor(cx - half), math.floor(cx + half) do
                local offset = (w * y + x) * 4 + 1
                local r, g, blue = a:byte(offset, offset + 2)
                local rr, _, bb = b:byte(offset, offset + 2)
                assert(r < 249 or g > 7 or blue < 249, "Background through the torso")
                if math.abs((r - rr) - (blue - bb)) > 21 then count = count + 1 end
            end
        end
        return count
    end

    local visible, opaque = 0, 0
    for body = 1, 2 do
        for _, page in ipairs({pages[2], pages[3]}) do
            for _, pose in ipairs({"front", "corset", "crop", "bikini", "back", "walk", "seat", "broad", "slim"}) do
                local red, blue = capture(body, page, pose, 8), capture(body, page, pose, 12)
                for cut = math.max(23, page.first), page.last do
                    local count = difference(red, blue, page, cut)
                    local valid
                    if tops[pose] then
                        valid, visible = count > 500, visible + 1
                    else
                        valid, opaque = count == 0, opaque + 1
                    end
                    assert(valid, ("Rig %d coat %d %s, %d changed pixels"):format(body, cut, pose, count))
                end
            end
        end
    end
    assert(not window.visible())
    print(("PASS coats | %d visible inner garments and %d opaque backs"):format(visible, opaque))
end
