local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")

-- Reproduce the patterned tulip, chain belt and hosiery in the normal shop preview.
local function outfit(body, build)
    local look = Look.neutral()
    look.body, look.build, look.skin = body, build, 3
    look.hair, look.color = body == 2 and 6 or 3, 9
    look.outfit, look.trousers, look.top, look.topColor, look.topPrint = 8, 8, 30, 17, 20
    look.skirt, look.skirtColor, look.skirtPrint = 12, 118, 71
    look.belt, look.beltColor, look.buckleColor = 11, 19, 115
    look.stockings, look.stockingsColor, look.stockingsPrint = 20, 17, 52
    look.socks, look.shoeCut, look.shoeColor, look.briefs = 2, 15, 17, 10
    look.neck, look.wristL, look.eyewear = 2, 2, 21
    return look
end

return function(renderer, fonts)
    local editor = Editor.new({name = "Mika", hidden = true}, fonts)
    window.resize(1600, 960)
    for body = 1, 2 do
        for _, build in ipairs({1, 5, 9}) do
            local look = outfit(body, build)
            if build == 9 then
                look.fullness, look.hipWidth, look.thighSize, look.glutes = 9, 9, 9, 9
            end
            local code = Look.encode(look)
            editor:prepare(code)
            editor.mode, editor.site = "shop", {name = "Saum & Seide"}
            editor:select(5)
            editor.preview.zoom, editor.preview.player.yaw = 0, 0.53
            editor:render(renderer, 3)
            assert(editor.preview.player.state.look == code)
            assert(window.screenshot(("build/skirts-fitting-%d-%d.png"):format(body, build)))
            window.finish()
        end
        Studio.sheet(renderer, "skirts-tulip-" .. body, 3, 2, function(p, i)
            local look = outfit(body, 1)
            if i > 3 then look.skirtPrint, look.skirtColor = 1, 10 end
            p.id, p.yaw, p.state.look = 1, ({0.53, 1.48, 3.47})[(i - 1) % 3 + 1], Look.encode(look)
            local scale = body == 1 and 1.075 or 1
            return 3.5 * scale, 0.743 * scale, 3
        end)
    end
    print("PASS skirts | shop, tulip, belt and hosiery on both rigs")
    require("tests.skirt_actions")(renderer, fonts.bold, outfit)
end
