local Look = require("games.linden.character.look")
local Coats = require("games.linden.character.coats")

-- Dye just the inner layer. Its colour must reach the camera through the opening, never through the back.
return function(sheet, pages)
    local name = "coats-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local w, h = window.renderSize()
    local tops = {front = 20, corset = 2, crop = 7, bikini = 1}
    local function capture(body, page, pose, color)
        sheet(body, name, function(p, look)
            local top = type(pose) == "number" and pose or tops[pose]
            look.outfit, look.top, look.topColor = 8, top or 20, color
            if pose == "uncovered" or pose == "bolero" then
                look.top = 2
                if pose == "uncovered" then look.coat = 1 end
            end
            if pose == "crop" or pose == "bikini" then
                look.swimTop, look.swimTopColor = 2, pose == "bikini" and color or 8
            end
            p.yaw = top and 0 or math.pi
            if pose == "bib" or pose == "bibWide" then
                p.yaw, look.outfit, look.top, look.shirtColor = 0, 1, 1, color + 1
            end
            if pose == "trousers" then
                p.yaw, look.trousers, look.trousersColor = 0, 3, color + 1
            end
            if pose == "walk" then p.lead, p.speed = 33, 2.75 end
            if pose == "seat" then p.state.sitting = true end
            if pose == "broad" or pose == "slim" or pose == "bibWide" then
                for _, key in ipairs({"build", "fitness", "fullness", "belly", "hipWidth", "glutes",
                                      "thighSize", "armSize", "chest", "bust", "neckline"}) do
                    look[key] = pose == "slim" and 1 or Look.limits[key]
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
    local upper = {0.148, 0.228, 0.31, 0.385}
    local cropped = {0.080, 0.098, 0.47, 0.52}
    -- On the shorter rig the blouse is already visible at y = 0.539 under the rolled blazer.
    local rolled = {0.148, 0.228, 0.305, 0.535}
    local cuffs = {0.150, 0.202, 0.605, 0.655}
    local function frame(page, cut)
        local width, height = w / page.columns, h / page.rows
        local tile = cut - page.first
        return (tile % page.columns + 0.5) * width, math.floor(tile / page.columns) * height, height
    end
    local function difference(a, b, page, cut, region)
        local cx, top, height = frame(page, cut)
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

    -- Check the body of the bib separately from the visible shirt between the straps.
    local function bib(body, page, cut)
        for _, pose in ipairs({"bib", "bibWide"}) do
            local red, blue = capture(body, page, pose, 8), capture(body, page, pose, 12)
            local label = ("Rig %d bib %d %s"):format(body, cut, pose)
            assert(difference(red, blue, page, cut, {0, 0.045, 0.32, 0.39}) > 50, label .. " hidden shirt")
            local through = difference(red, blue, page, cut, {0, 0.085, 0.50, 0.625})
            assert(through == 0, label .. " shirt through bib " .. through)
        end
    end

    -- Check both edges of the corset where it is visible under the wing bolero.
    local function waist(body, page)
        local bare = capture(body, page, "uncovered", 8)
        local covered = capture(body, page, "bolero", 8)
        local cx, top, height = frame(page, 37)
        local function edge(image, y, side)
            for dx = 0, math.floor(0.17 * height) do
                local offset = (w * y + math.floor(cx) + side * dx) * 4 + 1
                local r, g, b = image:byte(offset, offset + 2)
                if r > 248 and g < 8 and b > 248 then return dx end
            end
            error("Missing gap between the corset and arm")
        end
        for y = math.ceil(top + 0.535 * height), math.floor(top + 0.565 * height) do
            for _, side in ipairs({-1, 1}) do
                local change = edge(covered, y, side) - edge(bare, y, side)
                assert(math.abs(change) < 0.01 * height, "Exposed corset pulled in under the bolero")
            end
        end
    end

    -- Check four released blazers and both Nordsteg pages. Sleeves may show below a short cuff.
    local blazers = {24, 25, 30, 36}
    local function fitted(body, page, top)
        local red, blue = capture(body, page, top, 8), capture(body, page, top, 12)
        local count = page == pages[2] and #blazers or page.last - page.first + 1
        for i = 1, count do
            local cut = page == pages[2] and blazers[i] or page.first + i - 1
            local label = ("Rig %d coat %d over top %d"):format(body, cut, top)
            assert(difference(red, blue, page, cut, chest) > 500, label .. " closed front")
            local side = (cut == 128 or cut == 133) and cropped or panels
            assert(difference(red, blue, page, cut, side) == 0, label .. " waist")
            local length = Coats.sleeve({coat = cut})
            local sleeve = length < 1 and upper or body == 2 and length == 1.32 and rolled or sleeves
            assert(difference(red, blue, page, cut, sleeve) == 0, label .. " sleeves")
            if length < 1.86 and (top == 23 or top == 31 or top == 61) then
                assert(difference(red, blue, page, cut, cuffs) > 500, label .. " missing cuffs")
            end
        end
        return count
    end

    local visible, opaque, fittedCount = 0, 0, 0
    for body = 1, 2 do
        -- The suit trousers must start below the laundry tunic on both thighs.
        local page = pages[9]
        local red, blue = capture(body, page, "trousers", 8), capture(body, page, "trousers", 12)
        local through = difference(red, blue, page, 111, {0.063, 0.13, 0.68, 0.756})
        assert(through == 0, ("Rig %d trousers through tunic, %d pixels"):format(body, through))
        assert(difference(red, blue, page, 111, {0.063, 0.13, 0.86, 0.92}) > 500)
        bib(body, pages[1], 14)
        bib(body, pages[2], 22)
        waist(body, pages[2])
        for _, top in ipairs({23, 31, 36, 41, 44, 61}) do
            if top <= Look.limits.top then
                for _, group in ipairs({pages[2], pages[11], pages[12]}) do
                    fittedCount = fittedCount + fitted(body, group, top)
                end
            end
        end
        for _, page in ipairs({pages[2], pages[3], pages[8], pages[9], pages[10], pages[11], pages[12]}) do
            for _, pose in ipairs({"front", "corset", "crop", "bikini", "back", "walk", "seat", "broad", "slim"}) do
                local red, blue = capture(body, page, pose, 8), capture(body, page, pose, 12)
                for cut = math.max(23, page.first), page.last do
                    local count = difference(red, blue, page, cut, chest)
                    local valid
                    if tops[pose] and not Coats.closed[cut] then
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
