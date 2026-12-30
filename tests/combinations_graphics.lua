local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Studio = require("tests.studio")

assert(os.ensureDirectory("build"))
window.open(1640, 1050, "Einzelteile", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Build each combination through the same selectors used by the shop and inventory.
local function fitting(body, index, extreme)
    local look = Look.neutral()
    look.body, look.hair, look.skin, look.color = body, 1, 2, 1
    look.trousers, look.pants = 2, 3
    if extreme then
        local broad = extreme == 1 or extreme == 3
        look.height, look.build, look.fitness = broad and 1 or 9, broad and 9 or 1, broad and 1 or 7
        look.chest, look.bust, look.neckline, look.cleavage = broad and 7 or 1, 7, 5, 5
        look.bustL, look.liftL, look.bustR, look.liftR = 5, 1, 1, 5
        if extreme >= 3 then
            for _, key in ipairs({"height", "build", "fitness", "chest", "bust", "neckline",
                                 "cleavage", "bustL", "bustR", "liftL", "liftR"}) do
                look[key] = broad and Look.limits[key] or 1
            end
        end
    end
    look.topColor, look.jacketColor = 8, 1
    if index == 1 then
        Dressing.set(look, "top", 2)
        Dressing.set(look, "jacket", 3)
    elseif index == 2 then
        Dressing.set(look, "shirt", 3)
        Dressing.set(look, "jacket", 3)
        look.dye, look.jacketColor, look.shirtMotif = 2, 9, 16
    elseif index == 3 then
        Dressing.set(look, "top", 20)
        Dressing.set(look, "jacket", 2)
        look.topColor, look.jacketColor = 2, 14
    else
        Dressing.set(look, "trousers", 8)
        Dressing.set(look, "swimTop", 2)
        Dressing.set(look, "swimBottom", 2)
        Dressing.set(look, "top", 7)
        Dressing.set(look, "jacket", 3)
        look.swimTopColor, look.swimBottomColor, look.topColor, look.jacketColor = 8, 8, 13, 3
    end
    return look
end

local function frame(p, look)
    local scale = Stature.scale(look.body, look.height)
    p.id, p.state.look = 1, Look.encode(look)
    local target = look.body == 1 and 1.235 or 1.149
    if p.state.sitting then target = target - Stature.seatDrop(look.body, scale) end
    return (arg[3] == "cuts" and 7.6 or 3.98) * scale, target * scale, 0
end

local function examples(file, adjust, extreme)
    Studio.sheet(renderer, "kombis-" .. file, 4, 2, function(p, i)
        local body, index = math.ceil(i / 4), (i - 1) % 4 + 1
        local look = fitting(body, index, extreme or adjust and body)
        p.yaw = 0.06
        if adjust then adjust(p, look, index) end
        return frame(p, look)
    end)
end

if arg[3] == "pixels" then return require("tests.layer_pixels")(examples) end
if arg[3] == "backs" then
    examples("gehen-hinten", function(p) p.yaw, p.lead, p.speed = math.pi, 33, 2.75 end)
    examples("sitzen-hinten", function(p) p.yaw, p.state.sitting = math.pi, true end)
    return
end
if arg[3] == "screens" then return require("tests.wardrobe_screens_graphics")(renderer) end
if arg[3] == "gallery" then
    return require("tests.wardrobe_gallery_graphics")(renderer, fitting)
end
if arg[3] == "prints" then
    for _, motif in ipairs({2, 16}) do
        Studio.sheet(renderer, "kombis-crop-" .. motif, 5, 2, function(p, i)
            local body = math.ceil(i / 5)
            local look = fitting(body, 4)
            Dressing.set(look, "jacket", 1)
            Dressing.set(look, "top", 5 + (i - 1) % 5)
            look.topMotif, look.topColor = motif, motif == 16 and 2 or 1
            p.yaw = 0
            return frame(p, look)
        end)
    end
    for _, view in ipairs({"stehen", "sitzen", "offen"}) do
        Studio.sheet(renderer, "kombis-druck-" .. view, 4, 2, function(p, i)
            local body, index = math.ceil(i / 4), (i - 1) % 4 + 1
            local look = fitting(body, index <= 2 and 2 or 3)
            if view ~= "offen" then Dressing.set(look, "jacket", 1) end
            look.shirtMotif, look.topMotif = index == 1 and 16 or 2, index == 3 and 16 or 2
            look.dye, look.topColor = index % 2 == 1 and 1 or 6, index % 2 == 1 and 2 or 1
            p.yaw, p.state.sitting = 0, view == "sitzen"
            return frame(p, look)
        end)
    end
    return
end
if arg[3] == "foundation" or arg[3] == "suits" then
    return require("tests.foundation_graphics")(renderer, fitting, frame)
end
if arg[3] == "armpit" then
    for body = 1, 2 do
        Studio.sheet(renderer, "kombis-aermel-" .. body, 4, 2, function(p, i)
            local look = fitting(body, 3, body)
            Dressing.set(look, "jacket", 3)
            if i % 4 == 2 then Dressing.set(look, "top", 14)
            elseif i % 4 == 3 then Dressing.set(look, "dress", 14)
            elseif i % 4 == 0 then Dressing.set(look, "top", 1) end
            look.topColor, look.dressColor, look.jacketColor = 7, 7, 3
            p.yaw, p.lead, p.speed = i <= 4 and -0.61 or -1.32, 33, 2.75
            p.id, p.state.look, p.center = 1, Look.encode(look), -0.125
            local scale = Stature.scale(body, look.height)
            return 1.94 * scale, (body == 1 and 1.34 or 1.24) * scale, 0
        end)
    end
    return
end
if arg[3] == "outerwear" then
    for body = 1, 2 do
        for _, name in ipairs({"kleider", "jacken"}) do
            Studio.sheet(renderer, "kombis-" .. name .. "-" .. body, 6, 4, function(p, i)
                local look = fitting(body, 3, body)
                if name == "kleider" then
                    Dressing.set(look, "jacket", 3)
                    Dressing.set(look, "dress", i)
                else
                    if i < 22 then Dressing.set(look, "coat", i + 1)
                    else Dressing.set(look, "jacket", i - 20) end
                    Dressing.set(look, "top", 14)
                end
                look.topColor, look.dressColor, look.jacketColor, look.coatColor = 7, 7, 3, 3
                p.yaw, p.lead, p.speed = -0.61, 33, 2.75
                p.id, p.state.look = 1, Look.encode(look)
                local scale = Stature.scale(body, look.height)
                return 6.72 * scale, (body == 1 and 1.15 or 1.05) * scale, 0
            end)
        end
    end
    return
end
if arg[3] == "shorts" then
    for _, view in ipairs({"vorn", "hinten", "sitzen"}) do
        Studio.sheet(renderer, "kombis-shorts-" .. view, 8, 2, function(p, i)
            local body = math.ceil(i / 8)
            local look = fitting(body, 4, body)
            Dressing.set(look, "jacket", 1)
            Dressing.set(look, "bottom", ({1, 5, 6, 7})[(i - 1) % 4 + 1])
            Dressing.set(look, "shorts", 2 + math.floor((i - 1) / 4) % 2)
            look.bottomColor, look.shortsColor = 7, 9
            p.yaw, p.id, p.state.look = view == "hinten" and 3.14 or 0.1, 1, Look.encode(look)
            local scale = Stature.scale(body, look.height)
            local target = body == 1 and 0.69 or 0.64
            if view == "sitzen" then
                p.yaw, p.state.sitting = -0.75, true
                target = target - Stature.seatDrop(body, scale) * 0.72
            end
            return 5.2 * scale, target * scale, 0
        end)
    end
    return
end
if arg[3] == "cuts" then
    for body = 1, 2 do
        Studio.sheet(renderer, "kombis-tops-" .. body, 7, 4, function(p, i)
            local look = fitting(body, 4, body)
            p.yaw = i % 2 == 1 and 0.39 or -0.46
            if i <= 25 then Dressing.set(look, "top", i + 1)
            else Dressing.set(look, "shirt", i - 23) end
            look.topColor, look.dye = 7, 4
            return frame(p, look)
        end)
        Studio.sheet(renderer, "kombis-baden-" .. body, 7, 4, function(p, i)
            local look = fitting(body, 4, body)
            p.yaw = i > 14 and 3.14 or 0
            Dressing.set(look, "jacket", 1)
            Dressing.set(look, "top", 1)
            Dressing.set(look, "swimTop", (i - 1) % 14 + 1)
            Dressing.set(look, "swimBottom", (i - 1) % 14 + 1)
            return frame(p, look)
        end)
    end
    return
end

examples("vorne")
examples("weit", nil, 3)
examples("schmal", nil, 4)
examples("gehen", function(p) p.yaw, p.lead, p.speed = -0.62, 33, 2.75 end)
examples("sitzen", function(p) p.yaw, p.state.sitting = 0.65, true end)
examples("hinten", function(p) p.yaw = 3.05 end)
examples("darunter", function(_, look) Dressing.set(look, "jacket", 1) end)
require("tests.layer_pixels")(examples)
assert(not window.visible())
