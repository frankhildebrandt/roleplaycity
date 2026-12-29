local Look = require("games.linden.character.look")
local Layer = require("games.linden.tattoos.layer")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

-- Keep the same back tattoo on the two skin atlases so UV seams can be distinguished from cloth.
local function tattoo(body)
    local canvas = InkCanvas.new()
    local code = Layer.encode({body = body, motif = 165, dye = 9, size = 530, angle = 0,
        face = body == 1 and 41306 or 42638, u = 1365, v = 1365})
    assert(canvas:append(code))
    return {base = "", canvas = canvas, count = 1}
end

local function shape(look, i)
    if i == 2 then
        look.height, look.build, look.fitness, look.armSize = 1, 1, 7, 9
        look.chest, look.bust, look.neckline, look.cleavage = 6, 7, 5, 5
        look.bustL, look.liftL, look.bustR, look.liftR = 5, 1, 1, 5
    elseif i == 3 then
        look.height, look.build, look.fitness, look.armSize = 9, 9, 1, 9
        look.fullness, look.hipWidth, look.belly, look.chest = 9, 9, 9, 7
    end
end

return function(renderer)
    local label = arg[4] or "profile"
    assert(label:match("^[%w_%-]+$"))
    local directory = "fit/" .. label .. "/"
    assert(os.ensureDirectory("build/fit") and os.ensureDirectory("build/" .. directory))
    for body = 2, 1, -1 do
        local y = body == 1 and 1.454 or 1.354
        local ink = tattoo(body)
        local function sheet(name, cols, rows, setup)
            if arg[5] and name ~= arg[5] then return end
            local file = directory .. name .. "-" .. body
            Studio.sheet(renderer, file, cols, rows, function(p, i)
                local look = Look.neutral()
                look.body, look.skin, look.hair, look.color = body, 3, 6, 9
                look.top, look.topColor, look.topPrint = 52, 23, 21
                look.skirt, look.skirtColor, look.skirtPrint = 8, 9, 51
                p.id, p.yaw, p.center = 1, math.pi / 2, 0
                local distance, offset = setup(p, look, i)
                p.state.look = Look.encode(look)
                local scale = Stature.scale(body, look.height)
                return distance * scale, (y + offset) * scale, 0
            end)
        end
        sheet("fransen", 3, 1, function(p, look, i)
            look.top, look.topColor, look.topPrint = 37, 7, 1
            look.hair, look.bra, look.braColor = 1, i == 1 and 1 or 4, 8
            p.yaw = i == 3 and 0.79 or 0
            return 0.99, -0.170
        end)
        sheet("lagen", 4, 3, function(p, look, i)
            local row, column = math.ceil(i / 4), (i - 1) % 4 + 1
            shape(look, row)
            look.top, p.yaw = ({52, 52, 28, 50})[column], ({0.44, 1.65, 2.92, 0.62})[column]
            look.topPrint, look.topColor = 1, 23
            if row == 1 then look.bra, look.braColor = 4, 46
            elseif row == 2 then look.swimTop, look.swimTopColor, p.state.wave = 2, 46, 1.1
            else look.vest, look.vestColor = 3, 46 end
            return 3.64, -0.128
        end)
        sheet("besatz", 4, 2, function(p, look, i)
            shape(look, math.ceil(i / 4))
            look.top, p.yaw = ({2, 48, 49, 51})[(i - 1) % 4 + 1], i <= 4 and 0.42 or 1.23
            look.topPrint, look.topColor = 1, 23
            return 2.36, -0.154
        end)
        sheet("hosen", 4, 2, function(p, look, i)
            look.top, look.skirt, look.bottom, look.bottomColor = 8, 1, ({49, 51, 52, 53, 54, 44, 47, 45})[i], 4
            p.yaw = ({1.62, 0.69, 1.17, 1.7, 1.15, 1.12, 1.62, 1.65})[i]
            local h = body == 1 and 0.47 or 0.462
            return 2.0, -h - ({0.59, 0.09, 0.04, 0.14, 0.08, 0.04, 0.41, 0.63})[i]
        end)
        sheet("bluse", 3, 1, function(p, look, i)
            look.top, p.yaw = 50, ({1.43, 0.0, 0.76})[i]
            if i == 1 then look.neck = 2 end
            return 1.80, -0.229
        end)
        sheet("bund", 3, 1, function(p, look, i)
            shape(look, i)
            look.top, p.yaw = 50, 1.28
            return 1.45, -0.318
        end)
        sheet("editor", 2, 1, function(p, look, i)
            p.ink = ink
            look.neck = 2
            if i == 2 then p.yaw, look.top = math.pi, 28 end
            return 2.19, -0.164
        end)
        sheet("profil", 3, 1, function(p, look, i)
            shape(look, i)
            p.center = -0.052
            return 1.61, -0.173
        end)
        sheet("schulter", 2, 1, function(p, look, i)
            p.yaw = i == 1 and 1.565 or 2.16
            return 0.81, -0.024
        end)
        sheet("risse", 2, 1, function(p, look, i)
            p.yaw = i == 1 and 0.18 or 1.12
            return 0.97, -0.185
        end)
        sheet("nacken", 2, 2, function(p, look, i)
            p.yaw, look.top = math.pi, 28
            look.hair, p.ink = i % 2 == 0 and 6 or 9, i > 2 and ink or nil
            return 1.28, 0.003
        end)
        sheet("bindung", 3, 1, function(p, look, i)
            look.hair, look.top = 9, i == 3 and 50 or 28
            p.yaw = ({math.pi, 2.45, 0.2})[i]
            p.center = ({0, 0.13, -0.025})[i]
            if i == 3 then return 0.73, -0.247 end
            return 0.48, 0.033
        end)
        sheet("knoten", 5, 3, function(p, look, i)
            local row = math.ceil(i / 5)
            shape(look, row)
            look.top, look.hair = ({27, 28, 29, 30, 46})[(i - 1) % 5 + 1], row == 2 and 6 or 9
            p.yaw, look.topColor = row == 3 and 2.67 or math.pi, row == 3 and 14 or 23
            return 1.91, -0.013
        end)
    end
    assert(not window.visible())
    print("PASS hidden close-ups, both rigs")
end
