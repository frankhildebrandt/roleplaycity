local Accessories = require("games.linden.character.accessories")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Wardrobe = require("games.linden.character.wardrobe")
local Studio = require("tests.studio")
local faces = require("tests.mask_faces")
local hats = {3, 4, 36, 48, 23, 89, 96, 54, 60, 2, 92, 70}

local series = {headwear = true, mask = true, armwear = true, belt = true, roles = true, tiles = true}
assert(not arg[3] or series[arg[3]], "Unknown Kaizeug series")
assert(os.ensureDirectory("build"))
window.open(1560, 1200, "Kaizeug", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, require("engine.client.shader"))

-- Count the actual skinned layers as well as the separate near and distant head attachments.
local function layers(body)
    local look = Look.neutral()
    look.body, look.hair, look.beard = body, 8, 5
    local function parts()
        local _, outfit = Wardrobe.fit(look)
        local frames, hair, strands = 0, nil, 0
        for _, piece in ipairs(outfit) do
            if piece.kind == 2 then strands, hair = strands+1, piece.mesh end
            if piece.kind == 9 then frames = frames+1 end
        end
        return hair, strands, frames
    end
    local function mask(distance, count)
        local receiver = {}
        function receiver:attach(model, _, joint)
            assert(joint == "head")
            self[#self+1] = model
        end
        Accessories.draw(receiver, nil, look, distance)
        assert(#receiver == count)
        return receiver[count]
    end
    local loose = assert(parts())
    look.headwear = 38
    local tucked = assert(parts())
    assert(loose ~= tucked)
    for id = 22, 27 do
        local fabric = id == 23 or id == 26
        local hat = fabric or id == 22
        local count = hat and 2 or 1
        look.mask, look.headwear, look.eyewear, look.glasses = id, 38, 32, 1
        local hair, strands, frames = parts()
        assert(hair == tucked and strands == (id == 22 and 2 or 1) and frames == (fabric and 2 or 0))
        local near, far = mask(1, count), mask(12, count)
        assert(near ~= far and near:bytes() > far:bytes())
        look.headwear, look.eyewear, look.glasses = 1, 1, 3
        hair, strands, frames = parts()
        assert(hair == (hat and loose or tucked) and frames == (fabric and 1 or 0))
        assert((mask(1, 1) == near) == not fabric and (mask(12, 1) == far) == not fabric)
        if not fabric then
            look.hair = 9
            assert(mask(1, 1) ~= near and mask(12, 1) ~= far)
            look.hair = 8
        end
    end
end

-- Pair each free fitting with a side view in the tallest glasses, then check the back on a shaved head.
local function portrait(p, body, i, view)
    local look = Look.neutral()
    look.body, look.skin, look.outfit = body, (i+body)%6+1, 4
    look.hair, look.profile, look.color = view == 3 and 9 or 8, (i+view)%3+1, 4
    if view == 2 or view == 4 then
        local face = view == 2 and faces.broad or faces.narrow
        for key, v in pairs(face) do look[key] = v end
        look.eyewear, look.frameColor = 32, 3
    end
    p.id, p.yaw = 1, ({0.63, -1.43, 2.64, 0})[view]
    return look
end

if not arg[3] or arg[3] == "headwear" then
    for body = 1, 2 do
        for view = 1, 4 do
            Studio.sheet(renderer, ("kaizeug-hats-%d-%d"):format(body, view), 4, 3, function(p, i)
                local look = portrait(p, body, i, view)
                look.headwear, look.hatColor = i+37, hats[i]
                p.state.look = Look.encode(look)
                local distance, target = Studio.portrait(p, look, 3)
                return distance*0.94, target+0.087*Stature.scale(body, look.height), 0
            end)
        end
    end
end

if not arg[3] or arg[3] == "mask" then
    for body = 1, 2 do
        layers(body)
        for view = 1, 4 do
            Studio.sheet(renderer, ("kaizeug-mask-%d-%d"):format(body, view), 3, 2, function(p, i)
                local look = portrait(p, body, i, view)
                look.mask = i+21
                if view == 2 or view == 4 then
                    look.headwear, look.hatColor = i == 1 and 38 or 40, 3
                    if body == 1 then look.beard = 5 end
                end
                p.state.look = Look.encode(look)
                local distance, target = Studio.portrait(p, look, 3)
                local extra = (look.mask == 27 or look.headwear == 38) and 0.06 or 0
                return distance*(extra > 0 and 1 or 0.82), target+extra*Stature.scale(body, look.height), 0
            end)
        end
    end
end

if not arg[3] or arg[3] == "roles" then
    require("tests.kaizeug_roles")(renderer)
end

if not arg[3] or arg[3] == "armwear" then
    local Hands = require("tests.armwear_studio")
    Hands.renderer = renderer
    for body = 1, 2 do
        for view = 1, 4 do
            Hands.sheet(("kaizeug-%d-%d"):format(body, view), 3, 2, function(look, pose, i)
                look.body, look.armwear, look.armColor = body, 34+i, ({39, 2, 23, 89, 53, 30})[i]
                look.armEnd = view == 2 and 2 or 3
                pose.left, pose.hand, pose.angle = view % 2 == 0, true, 1.35
                pose.distance = view == 1 and 1.81 or 1.58
                if view == 3 then
                    look.armSize, look.fitness, look.build = 9, 7, 9
                    pose.frames, pose.angle, pose.distance = 42, 0.94, 2.15
                elseif view == 4 then
                    look.armSize, look.fitness, look.build = 1, 1, 1
                    pose.emote, pose.angle, pose.distance = 1, 0.25, 2.1
                end
            end)
        end
    end
end

if not arg[3] or arg[3] == "belt" then
    require("tests.kaizeug_belts")(renderer)
end

if not arg[3] or arg[3] == "tiles" then
    require("tests.kaizeug_tiles")(renderer, hats)
end

assert(not window.visible())
print("PASS Kaizeug | both rigs, " .. (arg[3] or "headwear, masks, armwear, belts, role outfits and shop tiles"))
