local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

-- Use the shop's real layering order and keep the pose, camera and colours fixed across rebuilds.
local function outfit(body, column, broad)
    local look = Look.neutral()
    look.body, look.hair, look.skin, look.pants = body, 1, 2, 2
    look.trousers, look.topColor, look.swimTopColor = 2, 2, 8
    if column == 1 then
        Dressing.set(look, "swimTop", 2)
        Dressing.set(look, "top", 7)
        Dressing.set(look, "jacket", 3)
        look.jacketColor, look.topColor = 3, 13
    elseif column == 2 then
        Dressing.set(look, "top", 23)
        Dressing.set(look, "coat", 25)
        look.coatColor = 9
    elseif column == 3 then
        Dressing.set(look, "top", 20)
        Dressing.set(look, "coat", 5)
        look.coatColor = 14
    else
        Dressing.set(look, "shirt", 3)
        Dressing.set(look, "shirtColor", 3)
        Dressing.set(look, "coat", 53)
        look.coatColor = 12
    end
    if broad then
        look.build, look.fitness, look.chest, look.bust = 9, 6, 6, 6
        look.fullness, look.belly, look.hipWidth, look.armSize, look.glutes = 8, 8, 8, 8, 7
    end
    return look
end

return function(renderer)
    window.resize(1600, 960)
    for _ = 1, 3 do
        window.begin()
        overlay.clear(0x243b42)
        window.finish()
    end
    for _, view in ipairs({"front", "broad", "side", "stride", "seat"}) do
        Studio.sheet(renderer, "coats-fit-" .. view, 4, 2, function(p, i)
            local body = i <= 4 and 1 or 2
            local look = outfit(body, (i - 1) % 4 + 1, view == "broad" or view == "seat")
            p.id, p.state.look, p.yaw = 1, Look.encode(look), 0.1
            if view == "side" then p.yaw = 1.12 end
            if view == "stride" then p.yaw, p.lead, p.speed = -0.62, 33, 2.75 end
            if view == "seat" then p.yaw, p.state.sitting = 0.62, true end
            local scale = Stature.scale(body, look.height)
            local target = body == 1 and 1.30 or 1.20
            if p.state.sitting then target = target - Stature.seatDrop(body, scale) end
            return 5.3 * scale, target * scale, 0
        end)
    end
    assert(not window.visible())
    print("PASS coats fit | two rigs, shirt, blouse, bikini and crop, standing, walking and sitting")
end
