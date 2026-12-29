local Look = require("games.linden.character.look")
local Panel = require("games.linden.ui.panel")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

local styles = {
    {"skirt", 22, 47, 7, 157, 9, 31},
    {"skirt", 23, 85, 82, 156, 17, 14},
    {"shorts", 7, 30, 81, 155, 3, 47},
    {"shorts", 8, 1, 82, 157, 39, 54},
    {"briefs", 33, 14, 1, 156, 17, 14},
}

-- Keep the same outfit in each column and show both adult rigs at the same scale.
local function outfit(body, style)
    local slot, cut, dye, print, pair, leather, accent = unpack(style)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers = body, body + 1, 8, 8
    look.socks, look.shoes, look.shoeCut, look.shoeColor, look.shoeAccent = 4, 4, pair, leather, accent
    look.stockings, look.stockingsColor = 27, pair == 156 and 17 or 3
    look.bra, look.braColor, look.briefs, look.briefsColor = 27, 14, 33, 14
    if slot ~= "briefs" then look.top, look.topColor = 11, 2 end
    look[slot], look[slot .. "Color"], look[slot .. "Print"] = cut, dye, print
    return look
end

local function sheet(renderer, name, pose, caption)
    Studio.sheet(renderer, "service-" .. name, #styles, 2, function(p, i)
        local body, column = math.ceil(i / #styles), (i - 1) % #styles + 1
        local look = outfit(body, styles[column])
        local distance, focus = pose(p, look, column)
        p.state.look = Look.encode(look)
        local scale = body == 1 and 1 or 0.925
        return distance * scale, focus * scale, 0
    end, caption)
end

-- Keep the cover on both skin segments when the same feet switch shoes or stocking cuffs.
local function hosiery(look)
    for cuff = 1, 16 do
        look.stockingsCuff = cuff
        local _, parts = Wardrobe.fit(look)
        local count = 0
        for _, piece in ipairs(parts) do
            if piece.kind == 16 then
                local bits = -piece.variant / 64
                assert(bits % 32 == 26 and math.floor(bits / 8192) % 16 == cuff - 1)
                count = count + 1
            end
        end
        assert(count == 2, count)
    end
end

-- Change only the underlying skin and the remembered sheer weave between captures.
local function coverage(renderer, dark)
    local function compare(name, pose)
        sheet(renderer, name .. (dark and "-contrast" or ""), function(p, look, i)
            if dark then look.skin, look.stockingsWeave = 6, 3 end
            return pose(p, look, i)
        end)
    end
    compare("front", function(_, _, i)
        if i == 5 then return 5.0, 1.132 end
        return i == 1 and 5.5 or 4.5, 0.76
    end)
    compare("legs", function(p, look, i)
        p.yaw = (i - 2) * 0.59
        if i == 5 then look.shoeCut, p.yaw = 1, 0.8 end
        return 4.1, 0.266
    end)
    compare("waist", function(p, look)
        p.yaw, p.speed, p.lead = -0.56, 5.8, 19
        look.build, look.fitness, look.thighSize = 1, 7, 1
        return 2.8, 0.99
    end)
end

local function catalogue(renderer, font)
    local labels = {"Drehtakt · Tanzring", "Sortierfach · Waschgang", "Teigbank · Ofentritt",
                    "Doppeldeck · Tanzring", "Fadengang · Wäsche"}
    local angles = {{0.26, -0.13, 0.26, -0.27, 0.15}, {-0.68, 3.48, 0.99, 0.42, -0.34}}
    local function caption(i, x, y, w, h)
        local label = labels[(i - 1) % #styles + 1]
        overlay.rect(x - w/2, y + h * 0.42, w, h * 0.08, 0, 0xe2233c43)
        Panel.label(font, label, x, y + h * 0.46, h * 0.032, 0xfff9ee, w - 14, "center")
    end
    if window.renderSize() > 1800 then window.resize(750, 600) else window.resize(1500, 1200) end
    sheet(renderer, "catalogue", function(p, look, i)
        p.yaw = angles[look.body][i]
        look.hair = look.body == 1 and 3 or 5
        return 9.9, 0.835
    end, caption)
end

return function(renderer, check, preview, font)
    for body = 1, 2 do
        for _, style in ipairs(styles) do
            local look = outfit(body, style)
            hosiery(look)
            check(look, style[1])
        end
    end
    coverage(renderer, false)
    coverage(renderer, true)
    sheet(renderer, "back", function(p, look, i)
        p.yaw, look.build, look.fitness = 3.40, 9, 1
        look.hipWidth, look.glutes = 9, 9
        if i == 5 then return 5.0, 1.132 end
        return i == 1 and 5.5 or 4.5, 0.76
    end)
    sheet(renderer, "run", function(p, look, i)
        p.yaw, p.speed, p.lead = -0.56, 5.8, 13 + 3 * i
        look.build, look.fitness, look.thighSize = 1, 7, 1
        if i == 3 or i == 4 then look.bottom, look.bottomColor = i + 2, 47 end
        return 8.3, 0.73
    end)
    sheet(renderer, "seat", function(p, look, i)
        p.state.sitting, p.yaw, p.center = true, 0.70, -0.05
        look.build, look.fitness, look.thighSize, look.hipWidth = 9, 7, 9, 9
        if i == 3 or i == 4 then look.bottom, look.bottomColor = 7, 47 end
        return 6.4, 0.59
    end)
    for _, item in ipairs({
        {"skirt", 22, 2, "Saumsprung", 23}, {"shorts", 20, 1, "Saumsprung", 7},
        {"bra", 12, 1, "Fadengang", 27}, {"briefs", 13, 1, "Fadengang", 33},
        {"stockings", 14, 1, "Fadengang", 27}, {"shoeCut", 4, 3, "Rinnensteg", 157},
    }) do
        local look = outfit(2, styles[5])
        look[item[1]] = 1
        preview(look, unpack(item))
    end
    catalogue(renderer, font)
    assert(not window.visible())
    print("PASS service | ten cuts, both rigs, cuff changes, run, seat and six shop previews")
end
