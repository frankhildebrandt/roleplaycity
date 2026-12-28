local Look = require("games.linden.character.look")

-- Dye just the inner layer. Its colour must reach the camera through the opening, never through the back.
return function(sheet, pages)
    local name = "coats-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local w, h = window.renderSize()
    local tops = {front = 20, corset = 2, crop = 7, bikini = 1}
    local function capture(body, page, pose, color)
        sheet(body, name, function(p, look)
            local top = type(pose) == "number" and pose or tops[pose]
            look.outfit, look.top, look.topColor = 8, top or 20, color
            if pose == "crop" or pose == "bikini" then
                look.swimTop, look.swimTopColor = 2, pose == "bikini" and color or 8
            end
            p.yaw = top and 0 or math.pi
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

    -- Sample both sides at the same distances from the centre, in units of tile height.
    local chest = {0, 0.086, 0.32, 0.48}
    local panels = {0.065, 0.098, 0.492, 0.588}
    local sleeves = {0.148, 0.228, 0.31, 0.54}
    local cuffs = {0.150, 0.202, 0.625, 0.675}
    local function difference(a, b, page, cut, region)
        local width, height = w / page.columns, h / page.rows
        local tile = cut - page.first
        local cx = (tile % page.columns + 0.5) * width
        local top = math.floor(tile / page.columns) * height
        local inner, outer, first, last = unpack(region)
        local count, half = 0, outer * height
        for y = math.floor(top + height * first), math.floor(top + height * last) do
            for x = math.ceil(cx - half), math.floor(cx + half) do
                if math.abs(x - cx) >= inner * height then
                    local offset = (w * y + x) * 4 + 1
                    local r, g, blue = a:byte(offset, offset + 2)
                    local rr, _, bb = b:byte(offset, offset + 2)
                    assert(region ~= chest or r < 249 or g > 7 or blue < 249, "Background through the torso")
                    if math.abs((r - rr) - (blue - bb)) > 21 then count = count + 1 end
                end
            end
        end
        return count
    end

    -- The blouse shows below the short blazer cuffs, never across its sleeves or pocket welts.
    local tailored = {24, 25, 30, 36}
    local function fitted(body, page, top)
        local red, blue = capture(body, page, top, 8), capture(body, page, top, 12)
        for _, cut in ipairs(tailored) do
            local label = ("Rig %d coat %d over top %d"):format(body, cut, top)
            assert(difference(red, blue, page, cut, chest) > 500, label .. " closed front")
            assert(difference(red, blue, page, cut, panels) == 0, label .. " waist")
            assert(difference(red, blue, page, cut, sleeves) == 0, label .. " sleeves")
            if cut == 25 and (top == 23 or top == 31) then
                assert(difference(red, blue, page, cut, cuffs) > 500, label .. " missing cuffs")
            end
        end
    end

    local visible, opaque, fittedCount = 0, 0, 0
    for body = 1, 2 do
        for _, top in ipairs({23, 31, 36, 41, 44}) do
            if top <= Look.limits.top then
                fitted(body, pages[2], top)
                fittedCount = fittedCount + #tailored
            end
        end
        for _, page in ipairs({pages[2], pages[3]}) do
            for _, pose in ipairs({"front", "corset", "crop", "bikini", "back", "walk", "seat", "broad", "slim"}) do
                local red, blue = capture(body, page, pose, 8), capture(body, page, pose, 12)
                for cut = math.max(23, page.first), page.last do
                    local count = difference(red, blue, page, cut, chest)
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
    print(("PASS coats | %d visible inner garments, %d opaque backs, %d fitted pairs"):format(visible, opaque, fittedCount))
end
