-- Exercise the complete player draw path in the hidden jacket studio.
local Coats = require("games.linden.character.coats")
local Look = require("games.linden.character.look")
local Pieces = require("games.linden.character.separates")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")
local Tops = require("games.linden.character.tops")
local label = require("games.linden.ui.panel").label

local shirts = {55, 56, 57, 58, 59, 60, 61, 62}
local jacketTops = {55, 57, 58, 59, 60, 61, 62, 56}
local dyes = {30, 27, 47, 35, 83, 1, 2, 7}
local coats = {61, 3, 26, 92, 48, 9, 23}

local function make(body, top, coat)
    local look = Look.neutral()
    look.body, look.outfit, look.hair, look.skin = body, 8, 1, (top + body) % 6 + 1
    look.top, look.topColor = top, dyes[top - 54]
    look.trousers, look.lower, look.shoes = 3, 3, 3
    if top == 58 then look.topPrint = 81 end
    if coat then
        look.coat, look.coatColor = coat, coats[coat - 103]
        if coat == 106 then look.coatPrint = 74 end
    end
    return look
end

-- Keep the worn item and the caption on the same saved appearance.
local function sheet(renderer, fonts, name, columns, rows, choose)
    local title, number
    Studio.sheet(renderer, "tidenbruch-" .. name, columns, rows, function(p, i)
        local look, slot, distance, lift = choose(p, i)
        local cut = look[slot]
        title = (slot == "coat" and Coats.names or slot == "top" and Tops.names or Pieces.vests)[cut]
        number = ("%02d"):format(cut)
        p.id, p.state.look = 1, Look.encode(look)
        assert(Look.decode(p.state.look)[slot] == cut)
        local target = look.body == 1 and 1.248 or 1.147
        if p.state.sitting then target = target - Stature.seatDrop(look.body, 1) end
        return distance * rows, target + (lift or 0), 0
    end, function(_, x, y, w, h)
        local left, base = x - w / 2, y + h / 2 - 42
        overlay.rect(left, base, w, 42, 0, 0x11223a)
        overlay.rect(left, base, 5, 42, 0, 0xf6b335)
        label(fonts.bold, title, left + 18, base + 21, 21, 0xe9e5d7, w - 85)
        label(fonts.body, number, left + w - 15, base + 22, 18, 0xf6b335, 45, "right")
    end)
end

-- Show each role as a wearable outfit and leave the right sleeve clear of the crew embroidery.
local function character(p, i)
    local body = ({1, 2, 2, 1, 1, 2, 1, 2})[i]
    local look = make(body, shirts[i], ({104, nil, 105, 106, 107, 108, 109, 110})[i])
    look.hair = ({12, 6, 24, 4, 18, 66, 21, 11})[i]
    look.profile, look.age, look.shape, look.color = i % 3 + 1, i % 3 + 1, 3 + i % 5, i % 7 + 1
    look.trousers, look.pants = i % 5 + 1, i % 6 + 1
    if i == 1 then look.beard, look.build = 4, 7 end
    if i == 3 then look.armwear, look.armSide, look.eyeliner = 8, 2, 4 end
    if i == 4 then look.beard, look.build, look.topColor = 3, 3, 71 end
    if i == 5 then look.glasses, look.eyewear = 2, 23 end
    if i == 6 then p.yaw = math.pi + 0.41 end
    if i == 7 then look.beard, look.coatClosure, look.age = 2, 2, 3 end
    if i == 8 then look.lipstick, look.eyeliner = 4, 4 end
    if i ~= 6 then p.yaw = i % 2 == 0 and -0.29 or 0.24 end
    return look, look.coat == 1 and "top" or "coat", 2.67, 0.067
end

return function(renderer)
    local fonts = require("engine.client.fonts").new()
    sheet(renderer, fonts, "rollen", 4, 2, character)
    for body = 1, 2 do
        sheet(renderer, fonts, "tops-" .. body, 4, 2, function(p, i)
            p.yaw = 0.06
            return make(body, shirts[i]), "top", 1.79
        end)
        for _, view in ipairs({"jacken", "ruecken", "bewegung", "sitzen"}) do
            sheet(renderer, fonts, view .. "-" .. body, 4, 2, function(p, i)
                local look = make(body, jacketTops[i], i == 8 and 104 or 103 + i)
                p.yaw = view == "ruecken" and math.pi - 0.08 or 0.08
                if i == 8 or view == "bewegung" and i ~= 2 then look.coatClosure = 2 end
                if view == "bewegung" then
                    p.speed, p.lead, p.yaw = 4.9, 30 + 3 * i, i % 2 == 0 and 0.42 or -0.46
                    look.build, look.fitness = i % 2 == 0 and 1 or 9, 7
                elseif view == "sitzen" then
                    p.state.sitting, p.yaw, look.build = true, 0.69, 8
                    look.vest = 8 + i % 3
                end
                return look, "coat", 2.09
            end)
        end
    end
    sheet(renderer, fonts, "unterhemden", 3, 2, function(p, i)
        local look = make(i <= 3 and 1 or 2, 56)
        look.top, look.vest = 1, 8 + (i - 1) % 3
        look.vestColor = ({32, 16, 48})[look.vest - 7]
        p.yaw = 0.13
        return look, "vest", 1.61
    end)
    sheet(renderer, fonts, "details", 3, 2, function(p, i)
        local top = ({60, 58, 62})[(i - 1) % 3 + 1]
        local look = make(i <= 3 and 1 or 2, top)
        p.yaw = top == 60 and math.pi or top == 62 and -0.49 or -0.09
        return look, "top", 1.37
    end)
    assert(not window.visible())
    print("PASS Tidenbruch | 18 cuts, two rigs, fastened jackets and motion")
end
