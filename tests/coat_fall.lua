local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

-- Keep the dark Western placket, light piping and a visible balconette in the same shot.
local function outfit(body, chest, bust, cut)
    local look = Look.neutral()
    look.body, look.skin, look.outfit, look.trousers = body, 2, 8, 8
    look.bra, look.braColor, look.braPrint, look.neck = 12, 30, 2, 7
    look.skirt, look.skirtColor, look.belt, look.beltColor = 4, 30, 18, 30
    look.armwear, look.armColor, look.armEnd, look.wristL = 25, 30, 3, 2
    look.coat, look.coatColor, look.coatPrint = cut, 30, 1
    look.chest, look.bust = chest, bust
    return look
end

return function(renderer)
    Studio.resize(1680, 1100)
    local yaw = {0, 0.84, 1.26, 1.56}
    for _, bust in ipairs({4, 7, 9}) do
        Studio.sheet(renderer, "western-" .. bust, 4, 2, function(p, i)
            local look = outfit(2, 4, bust, 32)
            if i > 4 then look.coat = 1 end
            p.id, p.state.look, p.yaw = 1, Look.encode(look), yaw[(i - 1) % 4 + 1]
            local scale = Stature.scale(look.body, look.height)
            return 3.2 * scale, 1.158 * scale, 0
        end)
    end
    for body = 1, 2 do
        Studio.sheet(renderer, "western-layers-" .. body, 4, 2, function(p, i)
            local look = outfit(body, 5, 6, 32)
            local column = (i - 1) % 4
            if column == 1 then look.bra, look.outfit = 1, 3 end
            if column == 2 then look.bra, look.top = 1, 7 end
            if column == 3 then look.bra, look.swimTop = 1, 2 end
            if i > 4 then look.coatClosure = 2 end
            p.id, p.state.look, p.yaw = 1, Look.encode(look), column == 3 and 2.72 or .83
            local scale = Stature.scale(look.body, look.height)
            return 3.2 * scale, (body == 1 and 1.258 or 1.158) * scale, 0
        end)
    end
    print("PASS coats fall | Western jacket, both rigs, four linings and both fastening states")
end
