local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

-- A swimsuit stays in the base layer with or without a cropped shirt, trousers or coat.
local function suits(renderer, fitting, frame)
    for _, view in ipairs({"vorn", "hinten", "sitzen", "gehen"}) do
        Studio.sheet(renderer, "kombis-badeanzug-" .. view, 6, 2, function(p, i)
            local body, index = math.ceil(i / 6), 1 + (i - 1) % 6
            local look = fitting(body, 4, body)
            Dressing.set(look, "suit", 2 + (index - 1) % 3)
            Dressing.set(look, "top", ({1, 7, 2, 1, 7, 20})[index])
            if index < 5 then Dressing.set(look, "jacket", 1) end
            if index == 2 then Dressing.set(look, "vest", 3) end
            if index > 3 then Dressing.set(look, "trousers", index == 4 and 1 or 2) end
            assert(look.swim == 21 + (index - 1) % 3)
            look.swimColor, look.vestColor = 8, 6
            p.yaw, p.state.sitting = view == "hinten" and math.pi or 0.1, view == "sitzen"
            if view == "gehen" then p.lead, p.speed, p.yaw = 33, 2.75, -0.65 end
            return frame(p, look)
        end)
    end
end

-- Compare the two rib pitches with the plain, racer, V-neck and short-sleeve cuts.
return function(renderer, fitting, frame)
    if arg[3] == "suits" then return suits(renderer, fitting, frame) end
    for _, view in ipairs({"vorn", "hinten", "sitzen"}) do
        Studio.sheet(renderer, "kombis-hemd-" .. view, 6, 2, function(p, i)
            local body, cut = math.ceil(i / 6), 2 + (i - 1) % 6
            local look = fitting(body, 4, view ~= "vorn" and body)
            Dressing.set(look, "jacket", 1)
            Dressing.set(look, "top", 1)
            Dressing.set(look, "vest", cut)
            look.vestColor, look.vestPrint = 13, cut == 6 and 28 or 1
            p.yaw, p.state.sitting = view == "hinten" and math.pi or 0, view == "sitzen"
            return frame(p, look)
        end)
        Studio.sheet(renderer, "kombis-strumpfhose-" .. view, 6, 2, function(p, i)
            local body, index = math.ceil(i / 6), 1 + (i - 1) % 6
            local look = fitting(body, 4, view ~= "vorn" and body)
            Dressing.set(look, "jacket", 1)
            Dressing.set(look, "shoePair", 1)
            Dressing.set(look, "stockingLength", index <= 3 and 22 or 23)
            look.stockingsColor, look.stockingsPrint, look.stockingsWeave = 3, ({1, 21, 64, 51, 2, 36})[index], index
            look.socks, look.socksPrint = index % 3 == 0 and 2 or 4, 36
            p.yaw, p.state.sitting = view == "hinten" and math.pi or 0.12, view == "sitzen"
            p.id, p.state.look = 1, Look.encode(look)
            local scale = Stature.scale(body, look.height)
            return 5.38 * scale, (p.state.sitting and 0.37 or 0.54) * scale, 0
        end)
    end
    print("PASS undergarments | both bodies, six vests, tights, layered socks, standing and seated")
end
