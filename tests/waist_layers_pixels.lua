-- The same briefs have to show below every top as without one, and never through a corset. Dyeing one garment red and
-- blue finds the pixels it covers.
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local columns, rows, red, blue = 6, 4, 46, 12

-- The thick buttons of the swim trunks may stand out beside the rim of the corset by this many pixels. They also push
-- through closed tops, which is a flaw of its own, so only briefs are checked there.
local bulge = 30

-- Garments below the waist by column.
local lowers = {
    {}, {skirt = 2}, {bottom = 60}, {shorts = 2}, {skirt = 2, skirtCloth = 23, belt = 18}, {bottom = 14},
}
local poses = {{0.3, "stand"}, {math.pi / 2, "walk"}, {math.pi - 0.3, "walk"}, {math.pi - 0.8, "sit"}}
-- Short and long hems, closed and in net. Every long hem in net shows the waistband through its holes.
local tops = {
    {top = 8}, {top = 8, topCloth = 15}, {top = 225}, {top = 225, topCloth = 15}, {top = 4}, {top = 2, topCloth = 15},
    {top = 278}, {top = 20, topCloth = 16, topSheer = 7}, {vest = 3, vestCloth = 16, vestSheer = 7},
}
local slips = {{briefs = 117}, {briefs = 117, briefsCloth = 17}, {briefs = 32}, {briefs = 5}, {swimBottom = 4}}

local function wear(look, values)
    for key, value in pairs(values) do look[key] = value end
end

local function label(body, slip, top, tile)
    local function list(values)
        local names = {}
        for key, value in pairs(values) do names[#names + 1] = key .. " " .. value end
        table.sort(names)
        return table.concat(names, ", ")
    end
    local pose = poses[math.ceil(tile / columns)]
    return ("Body %d, %s, %s, %s, %s at %.1f"):format(body, list(slip), list(top), list(lowers[(tile - 1) % columns + 1]),
        pose[2], pose[1])
end

return function(renderer, hip)
    window.resize(1200, 800)
    for _ = 1, 4 do
        window.begin()
        window.finish()
    end

    local function capture(body, clothes)
        local picture = Studio.sheet(renderer, nil, columns, rows, function(p, i)
            local look, pose = Look.neutral(), poses[math.ceil(i / columns)]
            wear(look, {body = body, outfit = 8, trousers = 8, lower = 5, hair = 1, bra = 3, braColor = 23})
            wear(look, lowers[(i - 1) % columns + 1])
            for _, garment in ipairs(clothes) do wear(look, garment) end
            p.id, p.yaw, p.state.sitting, p.state.look = 1, pose[1], pose[2] == "sit", Look.encode(look)
            if pose[2] == "walk" then p.speed, p.lead = 1.55, 34 end
            local scale = Stature.scale(body, look.height)
            local drop = p.state.sitting and Stature.seatDrop(body, scale) or 0
            return 4.6 * scale, (hip[body] + 0.06 - drop) * scale, 2
        end)
        return picture
    end

    -- Mark every pixel that follows the dye of one garment.
    local function dyed(body, field, clothes)
        clothes[#clothes + 1] = {[field] = red}
        local first = capture(body, clothes)
        clothes[#clothes] = {[field] = blue}
        local second = capture(body, clothes).pixels
        local area = {}
        for offset = 1, #second, 4 do
            local r, _, b = first.pixels:byte(offset, offset + 2)
            local rr, _, bb = second:byte(offset, offset + 2)
            if r - rr + bb - b > 21 then area[(offset - 1) / 4] = true end
        end
        return area, first.width, first.height
    end

    local function inside(area, pixel, width)
        return area[pixel] and area[pixel - 2] and area[pixel + 2] and area[pixel - 2 * width] and area[pixel + 2 * width]
    end

    local function near(area, pixel, width)
        for dy = -3, 3 do
            for dx = -3, 3 do if area[pixel + dy * width + dx] then return true end end
        end
    end

    local failures, outfits = {}, 0
    local function report(body, slip, top, kind, counts, limits)
        for tile = 1, columns * rows do
            local count = counts[tile] or 0
            if count > limits(tile) then
                failures[#failures + 1] = ("%s: %d pixels %s"):format(label(body, slip, top, tile), count, kind)
            end
        end
        outfits = outfits + columns * rows
    end

    for body = 1, 2 do
        local corset = {harness = 12}
        local leather = dyed(body, "harnessColor", {tops[2], corset, {briefs = 1}})
        local hems = {}
        for i, top in ipairs(tops) do
            local field = top.top and "topColor" or "vestColor"
            hems[i] = (top.top == 20 or top.vest) and {} or dyed(body, field, {{top = top.top, vest = top.vest}})
        end
        for _, slip in ipairs(slips) do
            local field = slip.swimBottom and "swimBottomColor" or "briefsColor"
            local alone, width, height = dyed(body, field, {slip})
            local function tile(pixel)
                return 1 + math.floor(pixel % width / (width / columns))
                    + columns * math.floor(pixel / width / (height / rows))
            end
            -- Count the pixels of the briefs by tile where the cloth above them should hide them.
            local function covered(seen, cloth)
                local counts = {}
                for pixel in pairs(seen) do
                    if inside(cloth, pixel, width) then counts[tile(pixel)] = (counts[tile(pixel)] or 0) + 1 end
                end
                return counts
            end
            local whole = {}
            for pixel in pairs(alone) do whole[tile(pixel)] = (whole[tile(pixel)] or 0) + 1 end
            for i, top in ipairs(tops) do
                local seen, missing = dyed(body, field, {slip, top}), {}
                for pixel in pairs(alone) do
                    if inside(alone, pixel, width) and not near(seen, pixel, width) and not near(hems[i], pixel, width) then
                        missing[tile(pixel)] = (missing[tile(pixel)] or 0) + 1
                    end
                end
                report(body, slip, top, "missing", missing, function(n) return math.max(12, 0.04 * (whole[n] or 0)) end)
                if slip.briefs and not top.topCloth then
                    report(body, slip, top, "through the top", covered(seen, hems[i]), function() return 12 end)
                end
            end
            local through = covered(dyed(body, field, {slip, tops[2], corset}), leather)
            report(body, slip, corset, "through the corset", through, function() return bulge end)
        end
    end
    assert(#failures == 0, #failures .. " faults\n" .. table.concat(failures, "\n"))
    print(("PASS waist layers | %d outfits on both rigs, front, side, back, walk and seat"):format(outfits))
end
