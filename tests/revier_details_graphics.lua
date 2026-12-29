local Accessories = require("games.linden.character.accessories")
local Hands = require("tests.armwear_studio")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")

assert(os.ensureDirectory("build"))
window.open(1680, 900, "Revierwechsel", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local hats = {53, 87, 60, 30, 79}

local function hairAndFrames(look)
    local _, parts = Wardrobe.fit(look)
    local hair, frames = nil, 0
    for _, part in ipairs(parts) do
        if part.kind == 2 then hair = part.mesh end
        if part.kind == 9 then frames = frames+1 end
    end
    return hair, frames
end

-- Check the actual rig meshes as well as the separate accessories submitted to the renderer.
local function layers(body)
    local look, probe = Look.neutral(), {}
    look.body, look.hair, look.eyewear = body, 8, 32
    local loose = assert(hairAndFrames(look))
    look.headwear = 36
    local tucked = assert(hairAndFrames(look))
    assert(loose ~= tucked)
    function probe:attach(model, _, joint)
        assert(joint == "head")
        self[#self+1] = model
    end
    for _, cut in ipairs({19, 20, 21}) do
        look.mask = cut
        local hair, frames = hairAndFrames(look)
        assert(hair == (cut == 20 and loose or tucked) and frames == (cut == 20 and 0 or 2))
        local count = #probe
        Accessories.draw(probe, nil, look, 1)
        assert(#probe == count + (cut == 21 and 2 or 1))
        if cut ~= 21 then
            local model = probe[#probe]
            look.eyewear = 1
            Accessories.draw(probe, nil, look, 1)
            assert(probe[#probe] == model)
            look.eyewear = 32
        end
    end
    look.mask = 19
    for _, distance in ipairs({1, 120}) do
        Accessories.draw(probe, nil, look, distance)
        local looseVeil = probe[#probe]
        look.costume = 25
        Accessories.draw(probe, nil, look, distance)
        assert(probe[#probe] ~= looseVeil)
        look.costume = 1
        Accessories.draw(probe, nil, look, distance)
        assert(probe[#probe] == looseVeil)
    end
    look.hair = 9
    assert(not hairAndFrames(look))
end

local function head(player, look, angle, scale)
    player.id, player.yaw, player.state.look = 1, angle, Look.encode(look)
    local distance, target = Studio.portrait(player, look, 2)
    return distance*scale, target + 0.065*Stature.scale(look.body, look.height), 0
end

for body = 1, 2 do
    layers(body)
    Studio.sheet(renderer, "revier-gurt-"..body, 3, 2, function(player, i)
        local look, view = Look.neutral(), (i-1)%3+1
        look.body, look.top, look.outfit, look.topColor = body, 5, 8, 2
        look.belt, look.beltColor, look.buckleColor = i <= 3 and 29 or 30, i <= 3 and 30 or 45, 19
        look.trousers, look.bottom, look.bottomColor = 8, 14, 1
        local height = body == 1 and 1 or 0.909
        player.id, player.yaw = 1, 0.01
        if view == 2 then
            look.bottom, look.trousers, look.build, look.fitness = 1, 2, 8, 7
            player.yaw, player.speed, player.distance = i < 4 and 0.74 or -0.74, 1.55, 0.35
        elseif view == 3 then
            player.state.sitting, player.tilt = true, math.rad(-34)
            height = height - Stature.seatDrop(body, 1) - 0.04
        end
        player.state.look = Look.encode(look)
        return 1.44, height, 0
    end)
end

Hands.renderer = renderer
for body = 1, 2 do
    Hands.sheet("revier-"..body, 4, 2, function(look, view, i)
        local column = (i-1)%4+1
        look.body, look.armwear, look.armEnd, look.armColor = body, i <= 4 and 33 or 34, 3, i <= 4 and 53 or 46
        view.hand, view.angle = true, ({1.46, 0.06, -0.75, 2.74})[column]
        view.left = column == 2 or column == 4
        view.distance = i < 5 and 1.86 or 1.63
        if column == 2 then
            look.armSize, look.fitness, look.build = 9, 7, 9
            view.emote, view.frames = 1, 42
        elseif column == 3 then
            look.armSize, look.fitness, look.build = 1, 1, 1
            view.frames = 24
        elseif column == 4 then
            look.top, look.vest = i < 5 and 58 or 36, 1
        end
    end)
end

window.resize(1900, 900)
for view, angle in ipairs({-0.46, 1.49, -2.52, 0}) do
    Studio.sheet(renderer, "revier-kopf-"..view, 5, 2, function(player, i)
        local look, cut = Look.neutral(), (i-1)%5+1
        look.body, look.profile = i <= 5 and 1 or 2, (view+i)%3+1
        look.headwear, look.hatColor = cut+32, hats[cut]
        look.shape, look.hair, look.color = ({5, 1, 9, 5})[view], view == 3 and 9 or 8, 3
        look.skin = (i+2)%6+1
        if view == 2 or view == 4 then look.eyewear, look.frameColor = 32, 3 end
        return head(player, look, angle, 0.89)
    end)
end

window.resize(1494, 1010)
for view, angle in ipairs({0.36, -1.32, 2.67, 0}) do
    Studio.sheet(renderer, "revier-masken-"..view, 3, 2, function(player, i)
        local look, cut = Look.neutral(), (i-1)%3+1
        look.body, look.profile = i <= 3 and 1 or 2, (view+i)%3+1
        look.mask, look.hair, look.color = cut+18, view == 3 and 9 or 8, 3
        look.skin = (i+2)%6+1
        if view == 2 or view == 4 then
            local faces = require("tests.mask_faces")
            for key, v in pairs(view == 2 and faces.narrow or faces.broad) do look[key] = v end
            look.headwear, look.eyewear, look.frameColor = 37, 32, 3
        end
        return head(player, look, angle, cut == 1 and 1.05 or 0.81)
    end)
end
require("tests.revier_details_gallery")(renderer)
assert(not window.visible())
print("PASS Revierwechsel | 12 models on both rigs, tucked hair, masks, frames, walk, wave and seat")
