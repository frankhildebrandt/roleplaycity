local Accessories = require("games.linden.character.accessories")
local Clothing = require("games.linden.character.clothing")
local Look = require("games.linden.character.look")
local Preview = require("games.linden.editor.preview")
local choose = require("tests.jewellery_trial")
local label = require("games.linden.ui.panel").label

assert(os.ensureDirectory("build"))
window.open(1680, 856, "Schmuck", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))
local font = require("engine.client.fonts").new().bold

-- Pose a real shop selection without opening a game session.
local function trial(look, key, cut)
    local picker = assert(choose(look, key, cut))
    local preview = Preview.new()
    preview:frame(picker.catalogue.view, picker.draft)
    preview.player.state.look = preview:selection(picker.draft)
    preview.avatar:animate(preview.player, 0)
    assert(preview.avatar.look[key] == cut and look[key] == 1)
    if (look.gloves > 1 or look.armwear > 1) and key:match("^ring") then
        assert(preview.avatar.look.gloves == 1 and preview.avatar.look.armwear == 1)
        preview.player.state.look = Look.encode(picker.draft)
        preview.avatar:animate(preview.player, 0)
        assert(preview.avatar.look.gloves == look.gloves and preview.avatar.look.armwear == look.armwear)
    end
    return preview
end

-- Inspect the uploaded buffer on the same fit that the studio is about to draw.
local costs = {}
local function measure(avatar, name)
    local probe = {}
    function probe:attach(model)
        local bytes = model:bytes()
        assert(not self.bytes and bytes > 0 and bytes < 1024 * 1024, name)
        self.bytes = bytes
    end
    Accessories.draw(probe, avatar.pose, avatar.look, 0)
    local near = assert(probe.bytes)
    costs[name] = math.max(costs[name] or 0, near)
    if avatar.look.neck > 1 then
        probe.bytes = nil
        Accessories.draw(probe, avatar.pose, avatar.look, 4)
        assert(probe.bytes < near)
        costs[name .. " (4 m)"] = probe.bytes
    end
end

-- Centre the camera on a point of the posed rig for a repeatable close-up.
local function draw(preview, x, y, yaw, span, joint, down, front, distance)
    local avatar, player = preview.avatar, preview.player
    local pose, motion = avatar.pose, avatar.motion
    local px, py, pz
    if joint then
        px, py, pz = pose:point(joint, pose:pivot(joint))
        py = py - down
    else
        local eye = avatar.look.body == 1 and 1.700 or 1.602
        px, py, pz = pose:point(down == 0 and "head" or "spine_03", 0, eye-down, -front)
    end
    local c, s = math.cos(yaw), math.sin(yaw)
    motion.x, motion.z, motion.yaw = -px*c - pz*s, px*s - pz*c, yaw
    motion.ground, motion.offset, motion.scale = 0, 0, 1
    renderer:beginShadow(0, 0, 0.65, 0.78, -0.75, 0.8, py, 2)
    avatar:draw(renderer, player, 0, distance)
    renderer:endShadow()
    local _, height = window.size()
    renderer:studio(span * height / 420 / (2 * math.tan(math.rad(13))), py, 26, x, y, true)
    avatar:draw(renderer, player, 0, distance)
    renderer:finish()
end

local function sheet(name, setup, distance, animate)
    if arg[3] and arg[3] ~= name then return end
    window.begin()
    overlay.clear(0x243b42)
    overlay.glow(840, 428, 1440, 880, 0x7d9d97)
    for body = 1, 2 do
        for i = 1, 4 do
            local x, y = (i-1)*420, (body-1)*428
            local look = Look.neutral()
            look.body, look.outfit, look.shirtColor = body, 4, 31
            look.hair, look.skin = body == 1 and 3 or 6, ({2, 4, 5, 3})[i]
            local key, cut, yaw, span, joint, down, front = setup(look, i, body)
            local preview = trial(look, key, cut)
            if animate then animate(preview, i, body) end
            if key ~= "eyewear" and key ~= "armwear" and key ~= "belt" then
                measure(preview.avatar, Clothing.labels[key][cut])
            end
            overlay.clip(x, y, 420, 428)
            draw(preview, x+210, y+195, yaw, span, joint, down, front, distance)
            overlay.rect(x, y+390, 420, 38, 0, 0x10232b)
            label(font, ("%02d   %s"):format(cut, Clothing.labels[key][cut]), x+210, y+409,
                  18, 0xfff9ee, 404, "center")
            overlay.unclip()
        end
    end
    assert(window.screenshot("build/schmuck-" .. name .. ".png"))
    window.finish()
    assert(not window.visible())
end

sheet("brillen", function(look, i, body)
    look.frameColor = ({43, 53, 38, 23})[i]
    if body == 2 then
        look.shape, look.profile, look.ears = 1, 2, 7
        look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
    end
    return "eyewear", i+33, body == 1 and .08 or -.74, .216, nil, 0, .127
end)

sheet("brillensitz", function(look, i, body)
    look.frameColor = ({43, 53, 38, 23})[i]
    look.hat, look.mask, look.ears = 2, 2 + i%3, body == 1 and 1 or 7
    look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
    return "eyewear", i+33, body == 1 and 1.18 or -.33, .28, nil, 0, .11
end)

sheet("betriebe", function(look, i, body)
    look.frameColor = ({62, 14, 6, 9})[i]
    look.headwear, look.hatColor = ({32, 31, 30, 32})[i], ({43, 14, 2, 42})[i]
    look.mask = ({18, 17, 1, 18})[i]
    look.profile, look.shape, look.ears = (i+body)%3+1, body == 1 and 1 or 9, 7
    look.nose, look.depth, look.bridge, look.noseLength = 9, 7, 7, 1
    return "eyewear", i+37, body == 1 and .18 or -.76, .39, nil, 0, .085
end)

sheet("ladenbrillen", function(look, i, body)
    look.frameColor = ({19, 82, 39, 3})[i]
    return "eyewear", i+37, body == 1 and -.14 or 1.16, .225, nil, 0, .124
end)

-- Reproduce the catalogue using actual fittings, with a matching detail below each portrait.
sheet("betriebsmode", function(look, i, row)
    look.body = i%2+1
    look.hair, look.color = ({8, 3, 5, 6})[i], ({3, 2, 1, 7})[i]
    look.frameColor, look.skin = ({14, 6, 9, 62})[i], ({3, 4, 2, 5})[i]
    local frame = ({39, 40, 41, 38})[i]
    if row == 1 then
        look.headwear, look.hatColor = ({31, 30, 32, 1})[i], ({14, 2, 42, 1})[i]
        look.mask = ({17, 1, 18, 1})[i]
        return "eyewear", frame, ({-.48, .26, .35, -.25})[i], i == 4 and .32 or .40, nil, 0, .085
    end
    look.eyewear = frame
    if i == 1 then
        look.armColor = 60
        return "armwear", 32, 1.25, .42, "hand_r", .008
    elseif i == 4 then
        return "mask", 18, .56, .26, nil, .038, .121
    end
    look.trousers, look.beltColor, look.buckleColor = 2, i == 2 and 42 or 43, 62
    return "belt", i == 2 and 28 or 27, i == 2 and .35 or -.08, .39, nil, .732, .087
end)

sheet("hals", function(look, i, body)
    return "neck", i+4, body == 1 and .08 or -.39, .274, nil, .199, .105
end)

sheet("distanz", function(look, i, body)
    return "neck", i+4, body == 1 and -.42 or .52, .78, nil, .143, .10
end, 4)

sheet("passform", function(look, i, body)
    look.outfit = ({1, 2, 4, 3})[i]
    look.fullness, look.build = body == 1 and 9 or 1, body == 1 and 9 or 1
    look.fitness, look.bust, look.chest = body == 1 and 1 or 7, 7, 7
    return "neck", i+4, body == 1 and -.61 or .54, .31, nil, .199, .125
end)

sheet("kragen", function(look, i, body)
    look.coat = ({4, 10, 17, 18})[i]
    look.coatColor, look.fullness = 31, body == 1 and 9 or 1
    return "neck", i+4, body == 1 and .45 or -.56, .38, nil, .19, .12
end)

sheet("rollen", function(look, i, body)
    look.eyewear, look.frameColor = i+33, ({43, 53, 38, 23})[i]
    look.color, look.age = ({8, 7, 1, 2})[i], ({1, 3, 2, 2})[i]
    look.hair = (body == 1 and {5, 4, 3, 8} or {8, 5, 6, 4})[i]
    look.coat = ({45, 11, 25, 30})[i]
    look.top, look.topColor = ({52, 26, 45, 1})[i], ({23, 31, 23, 1})[i]
    look.coatColor = ({23, 31, 43, 23})[i]
    return "neck", i+4, body == 1 and -.22 or .35, .50, nil, .092, .106
end)

sheet("ringe", function(look, i, body)
    if body == 1 then return "ringR3", i+4, 1.30, .084, "middle_01_r", .019 end
    return "ringL4", i+4, -1.30, .084, "ring_01_l", .016
end)

sheet("handschuhe", function(look, i, body)
    look.gloves = body == 1 and 2 or 3
    if body == 1 then return "ringL2", i+4, -1.30, .11, "index_01_l", .019 end
    return "ringR3", i+4, 1.30, .11, "middle_01_r", .019
end)

sheet("arme", function(look, i, body)
    if body == 1 then return "wristR", i+4, 1.23, .144, "hand_r", -.016 end
    return "wristL", i+4, -1.23, .144, "hand_l", -.016
end)

sheet("aermel", function(look, i, body)
    look.outfit, look.gloves = ({1, 2, 4, 3})[i], 2
    look.build, look.fitness, look.fullness, look.armSize = 9, 7, 9, 9
    if body == 1 then return "wristL", i+4, -1.05, .204, "hand_l", -.016 end
    return "wristR", i+4, 1.05, .204, "hand_r", -.016
end)

require("tests.lotfaden_graphics")(sheet)
require("tests.salzgold_graphics")(sheet)
for name, bytes in pairs(costs) do print(("%s  %.1f KiB"):format(name, bytes/1024)) end
print("PASS jewellery | hidden studio, both adult rigs, shop selections and fitted close-ups")
