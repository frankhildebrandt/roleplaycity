if arg[3] == "stadt" then return require("tests.mask_streets") end

local Accessories = require("games.linden.character.accessories")
local Clothing = require("games.linden.character.clothing")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")
local faces = require("tests.mask_faces")
local label = require("games.linden.ui.panel").label
local brands = require("games.linden.brands.headwear")
local hair = {51, 22, 14, 57, 30, 13, 35, 44, 24, 21, 65, 50}
local hats = {26, 18, 28, 25, 27, 21, 26, 27, 28, 29, 20, 29}
local dyes = {28, 3, 73, 48, 36, 54, 27, 22, 49, 23, 30, 6}

assert(os.ensureDirectory("build"))
window.open(1640, 1380, "Masken", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local fonts = require("engine.client.fonts").new()

-- Count each accessory on its own, with every part it hangs on the figure. Hair and glasses are separate skinned parts.
local function measure(key, id)
    local probe, look = {}, Look.neutral()
    look[key] = id
    function probe:attach(model, _, bone)
        assert(bone == "head" or key == "headwear" and bone == "spine_03")
        self.models[#self.models+1] = model
    end
    local function draw(distance)
        probe.models = {}
        Accessories.draw(probe, nil, look, distance)
        return assert(probe.models[1] and probe.models)
    end
    local function bytes(models)
        local sum = 0
        for _, model in ipairs(models) do sum = sum + model:bytes() end
        return sum
    end
    local near, far, edge, distant = draw(1), draw(12), draw(11.9), draw(30)
    assert(#near == #far)
    for i, model in ipairs(near) do assert(model ~= far[i] and edge[i] == model and distant[i] == far[i]) end
    local detail, simple = bytes(near), bytes(far)
    assert(detail > simple and simple > 0)
    assert(detail < 1024^2 and simple < 256*1024, Clothing.labels[key][id])
    print(("%02d %-18s %7d / %7d bytes"):format(id, Clothing.labels[key][id], detail, simple))
end
for id = 5, Look.limits.mask do measure("mask", id) end
for id = 26, Look.limits.headwear do measure("headwear", id) end

-- Verify both attachment submission and the skinned lens layer, including the hood-off case.
local function layers(body)
    local probe, look = {}, Look.neutral()
    look.body, look.mask, look.headwear, look.eyewear = body, 10, 27, 32
    function probe:attach(_, _, joint)
        assert(joint == "head")
        self.count = self.count+1
    end
    local function expect(costume, hood, count, glasses)
        look.costume, look.mascotHead = costume, hood
        probe.count = 0
        Accessories.draw(probe, nil, look, 1)
        assert(probe.count == count)
        local _, parts = Wardrobe.fit(look)
        local frames = 0
        for _, part in ipairs(parts) do
            if part.kind == 9 then frames = frames+1 end
        end
        assert(frames == glasses and look.mask == 10 and look.headwear == 27 and look.eyewear == 32)
    end
    expect(1, 1, 2, 2)
    expect(12, 1, 1, 0)
    expect(17, 1, 0, 0)
    expect(1, 4, 0, 0)
    expect(17, 2, 2, 2)
end

local function face(body, i, view)
    local look = Look.neutral()
    look.body, look.mask, look.hair = body, i+4, hair[i]
    look.skin, look.color, look.eyes = (i+body)%6+1, (i+view)%7+1, i%8+1
    look.profile, look.age, look.height = (view+i+body)%3+1, (i+body)%3+1, (i*5)%9+1
    look.beard, look.shape = body == 1 and 5 or 1, (i+body)%7+2
    look.outfit, look.shirtColor = 4, dyes[i]
    if view == 1 and body == 2 and look.mask == 5 then
        look.profile = 1
        for key, value in pairs(faces.raisedTip) do look[key] = value end
    elseif view == 2 then
        local low = body == 2 and look.mask == 13
        if low then look.profile = 3 end
        for key, value in pairs(low and faces.lowBridge or faces.broad) do look[key] = value end
        look.hair, look.eyewear, look.frameColor = 9, 32, 3
    elseif view == 3 then
        look.headwear, look.hatColor = hats[i], dyes[i]
        look.shape, look.chin, look.depth, look.ears = 9, 1, 1, 1
        if i%2 == 0 then look.glasses = i%3+2 else look.eyewear, look.frameColor = i*2+2, 3 end
    elseif view == 4 then
        look.hair, look.ears, look.shape = 9, 7, 5
    end
    return look
end

local function caption(i, cx, cy, w, h)
    local brand = brands.masks[math.ceil(i/4)]
    local x, y = cx-w/2, cy+h/2-39
    overlay.rect(x, y, w, 39, 0, brand.colors[1])
    overlay.rect(x, y, w, 2, 0, brand.colors[2])
    label(fonts.bold, ("%02d   %s"):format(i+4, Clothing.labels.mask[i+4]), x+15, y+21, 19, 0xfff9ee, w-150)
    label(fonts.body, brand.name, x+w-15, y+21, 17, brand.colors[3], 130, "right")
end

for body = 1, 2 do
    layers(body)
    for view, angle in ipairs({0.18, 1.45, -0.63, -2.35}) do
        Studio.sheet(renderer, ("masken-%d-%d"):format(body, view), 4, 3, function(player, i)
            local look = face(body, i, view)
            player.id, player.yaw, player.state.look = 1, angle, Look.encode(look)
            local distance, target = Studio.portrait(player, look, 3)
            if view == 3 then return distance, target + 0.040*Stature.scale(body, look.height), 0 end
            player.center = player.center*(view == 4 and 0.7 or 1.60)
            return distance*0.81, target - 0.023*Stature.scale(body, look.height), 0
        end, caption)
    end
end
require("tests.mask_fitting_graphics")(renderer, fonts)
assert(not window.visible())
print("PASS masks | both rigs, head profiles, hair, hats, classic and tall frames, near and far")
