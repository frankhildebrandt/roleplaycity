local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")
local tucked = {tucked = true, tuckedHeels = true}
-- The Klint and street minis end above the knee. The rockabilly circle stands out over its petticoat.
local minis = {[32] = true, [33] = true, [34] = true, [35] = true, [36] = true, [39] = true, [40] = true,
               [45] = true, [49] = true, [50] = true}
local flares = {[21] = 1.40, [43] = 1.80}

-- The shorts normally share the outer dye. Give only the lining a contrasting test color.
local function lining(fit, color)
    return function(...)
        local pose, parts = fit(...)
        parts[parts.skirt + 1].color = Fabrics.palette[color]
        return pose, parts
    end
end

-- Change one dye at a time to isolate the visible cloth, lining or stockings in the framebuffer.
-- The lens covers the whole sheet, so the camera backs away with every row to keep the figures in their tiles.
local function capture(renderer, cuts, body, pose, color)
    local name = "skirts-layers.raw"
    local original = Wardrobe.fit
    if tucked[pose] then Wardrobe.fit = lining(original, color) end
    Studio.sheet(renderer, name, cuts.columns, cuts.rows, function(p, i)
        local look = Look.neutral()
        look.body, look.top, look.outfit, look.trousers = body, 30, 8, 8
        look.build, look.skirt, look.stockings = pose == "slim" and 1 or 9, cuts[i], 22
        look.skirtColor, look.stockingsColor = 3, 3
        if pose == "slim" then
            look.skirtColor = color
        else
            look.stockingsColor = color
            look.glutes, look.thighSize, look.calfSize = 9, 9, 9
            look.hipWidth, look.fullness = 9, 9
        end
        p.id, p.yaw, p.state.walk = 1, 0, 1
        if pose == "mixed" then
            look.build, look.fullness, look.hipWidth, look.glutes = 1, 1, 1, 1
            look.thighGap = 9
            p.lead, p.speed, p.yaw = 78, 1.55, math.pi
        end
        if pose == "walk" then p.lead, p.speed, p.yaw = 76, 1.55, 2.95 end
        if pose == "sprint" then p.lead, p.speed, p.yaw = 90, 7.6, 0.65 end
        if pose == "seat" then p.state.sitting, p.tilt = true, math.rad(-24) end
        if pose == "knees" or pose == "tuckedHeels" then look.height, look.shoeCut = 9, 46 end
        if pose == "knees" then
            look.fitness, look.belly, look.armSize, look.thighGap = 1, 9, 9, 9
            p.state.sitting, p.yaw, p.tilt = true, 0.12, math.rad(-46)
        end
        if tucked[pose] then
            look.top, look.outfit, look.trousers, look.stockingsColor = 1, 4, 4, 3
            p.state.sitting, p.yaw = true, math.pi
        end
        if i > cuts.originals then
            look.fitness, look.shoeCut = 7, look.skirt == 22 and 157 or 156
            if pose == "seat" then
                look.top, look.fullness, look.glutes, look.calfSize = 11, 5, 5, 5
                p.yaw, p.tilt = 0.70, nil
            end
        end
        p.state.look = Look.encode(look)
        local scale = body == 1 and 1.11 or 1
        local near, far = 1.65 * cuts.rows * scale, 1.9 * cuts.rows * scale
        if pose == "seat" and i > cuts.originals then return far, 0.560 * scale, 0 end
        if pose == "knees" then return near, 0.45 * scale, 3 end
        return far, (p.state.sitting and 0.36 or 0.72) * scale, 3
    end)
    Wardrobe.fit = original
    local path = "build/" .. name
    local file = assert(io.open(path, "rb"))
    local data = file:read("*a")
    file:close()
    assert(os.remove(path))
    return data
end

-- Scan the continuous upper panel before measuring where the first stocking actually appears.
local function scan(a, b, w, h, tile, cuts)
    local columns, rows = cuts.columns, cuts.rows
    local width, height = w / columns, h / rows
    local left, top = (tile - 1) % columns * width, math.floor((tile - 1) / columns) * height
    local widths, count, first = {}, 0, height
    for y = 0, height - 1 do
        local lo, hi = width, 0
        for x = 0, width - 1 do
            local offset = ((top + y) * w + left + x) * 4 + 1
            local r, g, blue = a:byte(offset, offset + 2)
            local rr, _, bb = b:byte(offset, offset + 2)
            if y > height * 0.28 and y < height * 0.32 and math.abs(x - width / 2) < height * 0.08 then
                assert(r < 249 or g > 7 or blue < 249, "Background through the skirt")
            end
            if math.abs((r - rr) - (blue - bb)) > 21 then
                first, count = math.min(first, y), count + 1
                lo, hi = math.min(lo, x), x
            end
        end
        widths[y] = math.max(0, hi - lo)
    end
    return first / height, count, widths
end

-- Compare the visible silhouette to the hip after fitting, skinning and hem motion.
local function standing(widths, height, cut, label)
    local function width(y) return widths[math.floor(y * height)] / height end
    local hip, widest = width(0.39), 0
    for y = math.floor(0.39 * height), height - 1 do
        widest = math.max(widest, widths[y])
    end
    local limit = flares[cut] or 1.65
    assert(widest < limit * hip * height, label .. " flares too far at rest")
    if cut == 12 then
        local thigh, edge = width(0.55), width(0.70)
        assert(hip > 0.30 and thigh - hip < 0.085 and edge >= thigh - 0.012, "Balloon below the hip")
    end
end

-- The second seated camera looks along the thigh. The three minis end before the knee.
-- Upright, the laced mini ends three percent of the hip height above the club skirt.
local function coverage(cut, pose, second)
    if pose == "seat" then
        if not second then return 0.32 end
        if cut >= 24 then return 0.38 end
    elseif cut == 49 and pose ~= "knees" then
        return 0.47
    end
    return 0.50
end

return function(renderer, cuts)
    local columns, rows = cuts.columns, cuts.rows
    local w, h = window.renderSize()
    local poses = {"slim", "broad", "mixed", "walk", "sprint", "seat", "knees", "tucked", "tuckedHeels"}
    for body = 1, 2 do
        for _, pose in ipairs(poses) do
            local a, b = capture(renderer, cuts, body, pose, 8), capture(renderer, cuts, body, pose, 12)
            assert(#a == w * h * 4 and #a == #b)
            for i, cut in ipairs(cuts) do
                local first, count, widths = scan(a, b, w, h, i, cuts)
                local label = ("Rig %d skirt %d %s"):format(body, cut, pose)
                if pose == "slim" then
                    assert(first < 0.28 and count > 0.08 * w * h / (columns * rows), label .. " missing cloth")
                    standing(widths, h / rows, cut, label)
                elseif tucked[pose] then
                    assert(count == 0, label .. " lining visible below shirt")
                else
                    assert(first > coverage(cut, pose, i > cuts.originals), label .. " exposed thigh")
                    if cut <= (pose == "knees" and 4 or 12) or minis[cut] then
                        assert(count > 100, label .. " missing stockings")
                    end
                    if cut == 17 or cut == 19 or cut == 20 then assert(count == 0, label .. " open panel") end
                end
            end
        end
    end
    print(("PASS skirts | %d rendered silhouettes, linings and hosiery layers"):format(2 * columns * rows * #poses))
end
