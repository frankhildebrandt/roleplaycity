-- Change one material at a time and inspect the actual GPU output, including the back of the jacket.
return function(examples)
    local name = "probe-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
    local w, h = window.renderSize()
    local width, height = w / 4, h / 2
    local function capture(turn, change, pose, shape, step)
        examples(name, function(p, look, index)
            p.yaw = turn
            if pose == "walk" then p.lead, p.speed = step or 33, 2.75 end
            if pose == "seat" then p.state.sitting = true end
            if change then change(look, index) end
        end, shape)
        local path = "build/kombis-" .. name
        local file = assert(io.open(path, "rb"))
        local result = file:read("*a")
        file:close()
        assert(os.remove(path) and #result == w * h * 4)
        return result
    end
    local function red(look)
        look.topColor, look.dye = 8, 3
    end
    local function blue(look)
        look.topColor, look.dye = 12, 5
    end
    local function kaftan(color)
        return function(look, index)
            if index == 1 then look.top, look.dress, look.dressColor = 1, 14, color end
        end
    end
    local function diff(a, b, i, start, stop, half, shift)
        local x0, y0 = ((i - 1) % 4 + 0.5) * width, math.floor((i - 1) / 4) * height
        x0 = x0 + (shift or 0) * width
        local changed, holes, nearest = 0, 0, width
        for y = math.floor(y0 + start * height), math.floor(y0 + stop * height) do
            for x = math.floor(x0 - half * width), math.floor(x0 + half * width) do
                local at = (w*y+x)*4 + 1
                local r, g, blue = a:byte(at, at+2)
                local rr, gg, bb = b:byte(at, at+2)
                if r > 248 and g < 8 and blue > 248 then
                    holes, nearest = holes + 1, math.min(nearest, math.abs(x - x0))
                end
                if math.abs((r - rr) - (blue - bb)) > 21 then changed = changed + 1 end
            end
        end
        assert(shift or nearest > 0.155 * width, ("Background in tile %d at %g .. %g (%d pixels, %d from centre)"):format(
            i, start, stop, holes, nearest))
        return changed
    end
    for _, side in ipairs({-1, 1}) do
        local a, b = capture(side * 0.61, red, "walk"), capture(side * 0.61, blue, "walk")
        for i = 1, 8 do
            local through = diff(a, b, i, 0.28, 0.52, 0.092, -side * 0.132)
            assert(through == 0, ("Shirt through moving armhole in tile %d on side %d (%d pixels)"):format(i, side, through))
        end
        -- The loose bodice must also fit at the waist when the jacket twists in a stride.
        local dress, other = capture(side * 0.61, kaftan(8), "walk"), capture(side * 0.61, kaftan(12), "walk")
        for _, i in ipairs({1, 5}) do
            assert(diff(dress, other, i, 0.25, 0.69, 0.095, side * 0.14) > 500, "Kaftan missing in the opening")
            local through = diff(dress, other, i, 0.46, 0.69, 0.095, -side * 0.175)
            assert(through == 0, ("Kaftan through side panel in tile %d on side %d (%d pixels)"):format(i, side, through))
        end
    end
    local front, alternate = capture(0, red), capture(0, blue)
    local bikini = capture(0, function(look, index)
        red(look)
        if index == 4 then look.swimTopColor, look.swimBottomColor = 12, 12 end
    end)
    for i = 1, 8 do
        local chest = diff(front, alternate, i, 0.23, 0.75, 0.14)
        assert(chest > 500, ("Covered inner shirt in tile %d"):format(i))
        if i % 4 == 0 then
            -- The strap can show only on the open side of the one-shoulder crop.
            local strap = diff(front, bikini, i, 0.23, 0.45, 0.075, 0.08)
            local covered = diff(front, bikini, i, 0.23, 0.45, 0.075, -0.08)
            assert(covered == 0, ("Bikini through crop in tile %d (%d pixels)"):format(i, covered))
            -- Keep the probe above the gap between the legs, which starts at 0.855 on the broad rig.
            local briefs = diff(front, bikini, i, 0.77, 0.85, 0.08)
            local hardware = diff(front, bikini, i, 0.41, 0.56, 0.045)
            assert(strap > 10 and briefs > 350 and hardware == 0, ("Bikini in tile %d, %d/%d/%d"):format(
                i, strap, briefs, hardware))
        end
    end
    for _, pose in ipairs({"stand", "walk", "seat", "broad", "slim"}) do
        local shape = pose == "broad" and 3 or pose == "slim" and 4 or nil
        local back = capture(math.pi, red, pose, shape)
        local other = capture(math.pi, blue, pose, shape)
        for i = 1, 8 do
            local through = diff(back, other, i, 0.28, 0.74, 0.35)
            assert(through == 0, ("Shirt through jacket in %s tile %d (%d pixels)"):format(pose, i, through))
        end
    end
    -- Look straight through the raised collar at the nape while each shoulder rolls forwards.
    for _, pose in ipairs({{19, 0.268}, {28, 0.310}, {37, 0.262}, {46, 0.300}}) do
        local step, collar = unpack(pose)
        local a, b = capture(math.pi, red, "walk", nil, step), capture(math.pi, blue, "walk", nil, step)
        for _, i in ipairs({2, 6}) do
            local through = diff(a, b, i, collar, 0.38, 0.075)
            assert(through == 0, ("Shirt through collar in tile %d at step %d (%d pixels)"):format(i, step, through))
        end
    end
    print("PASS combinations | chest, strap and briefs pixels, 16 moving armholes, 4 kaftans, 40 closed backs, 8 collars")
end
