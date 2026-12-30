-- Recolour one layer at a time and inspect the same central panel on all sixteen cuts.
return function(renderer, body, sheet)
    local w, h = window.renderSize()
    local width, height = w / 4, h / 4
    local name = "probe-" .. tostring(clock.now()):gsub("%.", "")
    local function capture(slot, shade, turn)
        local path = sheet(renderer, body, name, function(p, look)
            -- Light blouses let the dye below shine through. Opaque ones only show where it pokes out.
            p.yaw, look.topColor, look.topSheer = turn, 7, 2
            if slot == "top" then
                look.jacket, look.jacketColor = 3, 1
            else
                look[slot] = slot == "bra" and 4 or 2
            end
            look[slot .. "Color"] = shade
        end, true)
        local file = assert(io.open(path, "rb"))
        local pixels = file:read("*a")
        file:close()
        assert(os.remove(path) and #pixels == 4 * w * h)
        return pixels
    end

    local function check(slot, turn, visible)
        local red, blue = capture(slot, 8, turn), capture(slot, 12, turn)
        for i = 0, 15 do
            local x0, y0 = (i % 4) * width, math.floor(i / 4) * height
            local changed = 0
            for y = math.floor(y0 + 0.45 * height), math.floor(y0 + 0.54 * height) do
                for x = math.floor(x0 + 0.435 * width), math.floor(x0 + 0.565 * width) do
                    local off = (y * w + x) * 4 + 1
                    local r, _, b = red:byte(off, off + 2)
                    local rr, _, bb = blue:byte(off, off + 2)
                    if math.abs((r - b) - (rr - bb)) > 21 then changed = changed + 1 end
                end
            end
            assert(visible and changed > 100 or not visible and changed == 0,
                   ("body %d, top %d, %s at %.2f: %d pixels"):format(body, i + 27, slot, turn, changed))
        end
    end
    check("bra", 0, false)
    check("swimTop", 0, false)
    check("top", 0, true)
    check("top", math.pi, false)
end
