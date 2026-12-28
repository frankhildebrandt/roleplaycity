local Fabrics = require("games.linden.character.fabrics")
local Look = require("games.linden.character.look")
local Nightlife = require("games.linden.character.nightlife")
local Panel = require("games.linden.ui.panel")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Wardrobe = require("games.linden.character.wardrobe")

local groups = {{25, 38, 39, 40}, {41, 42, 43, 44}, {45, 46, 47}}
local dyes = {[25] = 3, [38] = 3, [39] = 14, [40] = 8, [41] = 9, [42] = 11,
              [43] = 3, [44] = 3, [45] = 7, [46] = 9, [47] = 1}
local shoes = {[25] = 6, [38] = 19, [39] = 28, [40] = 27, [41] = 29, [42] = 28,
               [43] = 10, [44] = 18, [45] = 27, [46] = 29, [47] = 31}

-- A saved outfit must load its own upper skin and leave the shared opaque shorts unprinted.
local function fitted(look)
    local code = Look.encode(look)
    local restored = Look.decode(code)
    assert(restored.dress == look.dress and restored.dressPrint == look.dressPrint)
    local _, parts = Wardrobe.fit(restored)
    local dress, trim, shorts, legs
    for i, part in ipairs(parts) do
        if part.kind == 15 then
            assert(part.mesh and not part.transparent and not shorts)
            if dress then shorts = part else dress = part end
        elseif i > 1 and (part.kind == 1 or part.kind == 16) and not legs then
            if trim then legs = part else trim = part end
        end
    end
    assert(dress.variant == look.dressPrint and dress.color == Fabrics.palette[look.dressColor])
    assert(shorts.color == dress.color and shorts.variant == 1 and shorts.mesh ~= dress.mesh)
    if trim.kind == 16 then trim, legs = legs, trim end
    assert(trim.kind == 1 and legs.kind == (look.stockings > 1 and 16 or 1))
    assert(trim.texture == legs.texture and trim.mesh ~= legs.mesh)
    return code
end

local function sheet(renderer, cuts, name, poses, font)
    local function caption(i, x, y, w, h)
        local cut = cuts[(i - 1) % #cuts + 1]
        Panel.label(font, cut .. " · " .. Nightlife.names[cut], x, y + h / 2 - 20, 18, 0xfff9ee, w - 24, "center")
    end
    Studio.sheet(renderer, "nightlife-" .. name .. "-" .. cuts[1], #cuts, #poses, function(p, i)
        local pose = poses[math.ceil(i / #cuts)]
        local look = Look.neutral()
        local cut, body = cuts[(i - 1) % #cuts + 1], pose.body
        assert(Nightlife.names[cut])
        look.body, look.skin, look.hair = body, 3, body == 1 and 19 or 32
        look.dress, look.dressColor, look.dressPrint = cut, dyes[cut], pose.print or 1
        look.shoes, look.socks, look.shoeCut, look.shoeColor = 4, 4, shoes[cut], 3
        look.shoeAccent = cut == 25 and 2 or dyes[cut]
        look.height, look.build, look.fitness = pose.height or 5, pose.build or 5, pose.fitness or 4
        if pose.torso then
            look.chest, look.bust, look.neckline = 7, 7, 5
            look.bustL, look.bustR, look.liftL, look.liftR, look.cleavage = 1, 5, 5, 1, 5
        end
        if pose.full then look.fullness, look.thighSize, look.hipWidth, look.glutes = 9, 9, 9, 9 end
        if pose.stockings then look.stockings, look.stockingsColor, look.stockingsPrint = 11, 3, 13 end
        p.state.look, p.state.sitting, p.state.walk = fitted(look), pose.seat, 1
        p.yaw, p.tilt, p.id = pose.yaw, math.rad(pose.tilt or 0), 1
        p.speed, p.lead = pose.speed or 0, pose.lead
        local scale = Stature.scale(body, look.height)
        local target = pose.target or (pose.seat and 0.68 or (body == 1 and 0.91 or 0.86))
        return (pose.distance or (body == 1 and 4.62 or 4.36)) * #poses * scale, target * scale, 3
    end, font and caption)
end

return function(renderer)
    window.resize(1600, 1300)
    assert(not window.visible())
    local font = require("engine.client.fonts").new().bold
    for _, cuts in ipairs(groups) do
        sheet(renderer, cuts, "front", {{body = 1, yaw = -0.13}, {body = 2, yaw = -0.13}}, font)
        sheet(renderer, cuts, "back", {{body = 1, yaw = 3.03}, {body = 2, yaw = 3.03}}, font)
    end
    for body = 1, 2 do
        sheet(renderer, {25, 38, 44, 46}, "hem-" .. body, {
            {body = body, yaw = 2.67, speed = 1.55, lead = 86, tilt = 22, height = 3, target = 0.71, distance = 2.8},
            {body = body, yaw = -0.51, seat = true, tilt = 8, height = 6, target = 0.64, distance = 2.9},
        })
        sheet(renderer, {39, 40, 41, 43}, "seams-" .. body, {
            {body = body, yaw = 3.36, height = 4, target = 1.25, distance = 2.12},
            {body = body, yaw = 0.38, height = 7, target = 1.25, distance = 2.12, torso = true},
        })
        for _, cuts in ipairs(groups) do
            sheet(renderer, cuts, "motion-" .. body, {
                {body = body, yaw = 0.43, speed = 1.55, lead = 76, build = 1, height = 1, stockings = true},
                {body = body, yaw = 1.27, speed = 7.6, lead = 90, build = 9, fitness = 7, height = 9},
                {body = body, yaw = 0.77, seat = true, full = true, height = 9, print = 61, distance = 3.58},
            })
            sheet(renderer, cuts, "fit-" .. body, {
                {body = body, yaw = -0.75, height = 8, build = 9, fitness = 7, target = 0.95, distance = 3.5},
                {body = body, yaw = 1.81, height = 2, build = 1, seat = true, target = 0.63, distance = 3.5},
            })
        end
    end
    print("PASS nightlife | 11 cuts, both rigs, movement, height, seated, stockings and shared shorts")
end
