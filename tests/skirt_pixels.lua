local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")
local tucked = {tucked = true, tuckedHeels = true}

-- The shorts normally share the outer dye. Give only the lining a contrasting test color.
local function lining(fit, color)
    return function(...)
        local pose, parts = fit(...)
        parts[parts.skirt + 1].color = Fabrics.palette[color]
        return pose, parts
    end
end

-- Change one dye at a time to isolate the visible cloth, lining or stockings in the framebuffer.
local function capture(renderer, body, pose, color)
    local name = "skirts-layers.raw"
    local original = Wardrobe.fit
    if tucked[pose] then Wardrobe.fit = lining(original, color) end
    Studio.sheet(renderer, name, 5, 4, function(p, i)
        local look = Look.neutral()
        look.body, look.top, look.outfit, look.trousers = body, 30, 8, 8
        look.build, look.skirt, look.stockings = pose == "slim" and 1 or 9, i + 1, 22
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
        p.state.look = Look.encode(look)
        local scale = body == 1 and 1.11 or 1
        if pose == "knees" then return 6.6 * scale, 0.45 * scale, 3 end
        return 7.6 * scale, (p.state.sitting and 0.36 or 0.72) * scale, 3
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
local function scan(a, b, w, h, cut)
    local width, height = w / 5, h / 4
    local left, top = (cut - 2) % 5 * width, math.floor((cut - 2) / 5) * height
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
    local limit = cut == 21 and 1.40 or 1.65
    assert(widest < limit * hip * height, label .. " flares too far at rest")
    if cut == 12 then
        local thigh, edge = width(0.55), width(0.70)
        assert(hip > 0.30 and thigh - hip < 0.085 and edge >= thigh - 0.012, "Balloon below the hip")
    end
end

return function(renderer)
    local w, h = window.renderSize()
    local poses = {"slim", "broad", "mixed", "walk", "sprint", "seat", "knees", "tucked", "tuckedHeels"}
    for body = 1, 2 do
        for _, pose in ipairs(poses) do
            local a, b = capture(renderer, body, pose, 8), capture(renderer, body, pose, 12)
            assert(#a == w * h * 4 and #a == #b)
            for cut = 2, 21 do
                local first, count, widths = scan(a, b, w, h, cut)
                local label = ("Rig %d skirt %d %s"):format(body, cut, pose)
                if pose == "slim" then
                    assert(first < 0.28 and count > 0.08 * w * h / 20, label .. " missing cloth")
                    standing(widths, h / 4, cut, label)
                elseif tucked[pose] then
                    assert(count == 0, label .. " lining visible below shirt")
                else
                    assert(first > (pose == "seat" and 0.32 or 0.50), label .. " exposed thigh")
                    if cut <= (pose == "knees" and 4 or 12) then
                        assert(count > 100, label .. " missing stockings")
                    end
                    if cut == 17 or cut == 19 or cut == 20 then assert(count == 0, label .. " open panel") end
                end
            end
        end
    end
    print(("PASS skirts | %d rendered silhouettes, linings and hosiery layers"):format(40 * #poses))
end
