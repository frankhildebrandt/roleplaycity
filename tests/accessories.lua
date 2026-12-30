-- Run with luajit tests/accessories.lua or from a graphics test with an open window.
-- A standalone run checks mesh construction and attachment without creating a GPU context.
local previous = Geometry
local mock = not Geometry or (arg and arg[1] == "test")
if mock then
    package.path = "./?/init.lua;" .. package.path
    local function collapsed(vertices, x, y, z, ax, ay, az, bx, by, bz)
        local u, v, w = ax-x, ay-y, az-z
        if vertices == 3 then
            local a, b, c = bx-x, by-y, bz-z
            u, v, w = v*c-w*b, w*a-u*c, u*b-v*a
        end
        return u*u + v*v + w*w < 1e-20
    end
    local function emit(vertices)
        return function(self, ...)
            assert(not self.uploaded)
            if vertices > 1 and collapsed(vertices, ...) then self.collapsed = true end
            for i = 1, select("#", ...) do assert(math.abs((select(i, ...))) < math.huge) end
            for i = 1, vertices * 3, 3 do
                local x, y, z = select(i, ...)
                self.width = math.max(self.width, math.abs(x))
                self.height = math.max(self.height, math.abs(y))
                self.depth = math.max(self.depth, -z)
                if vertices == 3 then self.top = math.max(self.top or -math.huge, y) end
            end
            self.drawn = true
        end
    end
    local function upload(self)
        assert(self.drawn and not self.uploaded)
        self.uploaded = true
    end
    local point, line, triangle = emit(1), emit(2), emit(3)
    Geometry = {new = function()
        return {box = point, triangle = triangle, oval = point, tube = line, upload = upload,
                width = 0, height = 0, depth = 0}
    end}
end

local Accessories = require("games.linden.character.accessories")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")

-- Check the saved shop presets across the old 32- and 64-choice boundaries.
local function presets(body)
    local first = {headwear = 50, eyewear = 52, armwear = 41, belt = 33}
    local look = Look.neutral()
    look.body = body
    local initial = Ownership.initial(Look.encode(look))
    local items = require("games.linden.character.klint.extras")
    assert(#items == 96)
    local seen = {}
    for _, item in ipairs(items) do
        local draft = Look.neutral()
        draft.body = body
        for key, value in pairs(item[3]) do draft[key] = value end
        local copy = Look.decode(Look.encode(draft))
        for key, value in pairs(item[3]) do assert(copy[key] == value, item[1]) end
        assert(not Ownership.accept(initial, look, copy, false, false))
        local owned = Ownership.add(initial, copy)
        assert(Ownership.valid(owned) and Ownership.accept(owned, look, copy, false, false))
        for key, start in pairs(first) do
            for cut = 2, start + 23 do
                assert(Ownership.has(owned, key, cut) == (copy[key] == cut), item[1])
            end
            if item[3][key] then seen[key .. copy[key]] = true end
        end
    end
    for key, start in pairs(first) do
        for cut = start, start + 23 do assert(seen[key .. cut], key .. cut) end
    end
end

for body = 1, 2 do presets(body) end

local slots = {neck = "spine_03", hat = "head", mask = "head", earL = "head", earR = "head",
               wristL = "lowerarm_l", wristR = "lowerarm_r"}
for _, side in ipairs({"L", "R"}) do
    for i, bone in ipairs({"thumb_02", "index_01", "middle_01", "ring_01", "pinky_01"}) do
        slots["ring" .. side .. i] = bone .. "_" .. side:lower()
    end
end

-- Compare local Y after the renderer's Z, X and Y rotations to the proximal phalanx.
local function checkRing(pose, joint, x, y, z, yaw, pitch, roll)
    local nextJoint = joint:gsub("_02_", "_03_"):gsub("_01_", "_02_")
    local bx, by, bz = pose:pivot(joint)
    local tx, ty, tz = pose:pivot(nextJoint)
    local dx, dy, dz = bx-tx, by-ty, bz-tz
    local sin, cos = math.sin, math.cos
    local vx = -sin(roll)*cos(yaw) + cos(roll)*sin(pitch)*sin(yaw)
    local vy = cos(roll)*cos(pitch)
    local vz = sin(roll)*sin(yaw) + cos(roll)*sin(pitch)*cos(yaw)
    local length = math.sqrt(dx*dx + dy*dy + dz*dz)
    local fraction = ((bx-x)*dx + (by-y)*dy + (bz-z)*dz) / (length*length)
    assert(fraction > 0.45 and fraction < 0.7, joint)
    assert((vx*dx + vy*dy + vz*dz) / length > 0.999, joint)
end

local renderer = {}
function renderer:attach(model, pose, joint, x, y, z, yaw, pitch, roll)
    assert(pose == self.pose and (Rig or model.uploaded))
    self.count = self.count + 1
    self.model, self.joint, self.x, self.y = model, joint, x, y
    if not Rig then return end
    if joint:find("_0%d_") then checkRing(pose, joint, x, y, z, yaw, pitch, roll) end
    local px, py, pz = pose:point(joint, x, y, z)
    assert(math.abs(px) + math.abs(py) + math.abs(pz) < 3)
end

local function check(look, count, distance)
    renderer.count = 0
    Accessories.draw(renderer, renderer.pose, look, distance)
    assert(renderer.count == count, "Unexpected number of attachments")
    if mock and count == 1 and renderer.joint ~= "head" then
        assert(not renderer.model.collapsed, "Degenerate jewellery triangle or tube on " .. renderer.joint)
    end
    return renderer.model
end

-- Measure emitted vertices so a new cache key alone cannot pass as a change of fit.
local function checkFit(body)
    local look = Look.neutral()
    look.body = body
    for _, slot in ipairs({"neck", "wristL", "wristR"}) do
        for style = 2, Look.limits[slot] do
            look[slot], look.build, look.fitness = style, 1, 7
            local slim = check(look, 1)
            look.build, look.fitness = 9, 1
            local broad = check(look, 1)
            assert(broad.depth > slim.depth or broad.width > slim.width, slot)
            look[slot] = 1
        end
    end
    for style = 5, Look.limits.neck do
        look.neck, look.fullness, look.outfit = style, 1, 4
        local slim = check(look, 1)
        look.fullness = 9
        local broad = check(look, 1)
        assert(broad.depth > slim.depth and broad.width > slim.width, "Necklace must follow fullness")
        local far = check(look, 1, 4)
        assert(far ~= broad and check(look, 1, 9.99) == far and check(look, 1, 3.99) == broad)
        look.outfit = 8
        local open = check(look, 1)
        assert(open.depth < broad.depth, "Pendant must sit closer to an open neckline")
        look.jacket = 2
        assert(check(look, 1) == open)
        if style >= 9 then
            look.outfit, look.dress = 4, 31
            assert(check(look, 1) == open, "Pendant must sit on the exposed neckline of a gown")
            look.dress, look.swim = 1, 2
            assert(check(look, 1) == open, "Pendant must sit on the exposed neckline of a swimsuit")
            look.swim = 1
        end
        look.jacket, look.neck, look.fullness = 1, 1, 5
    end
    for style = 2, 4 do
        look.hat, look.shape = style, 5
        local hat = check(look, 1)
        look.shape = 1
        assert(check(look, 1).width > hat.width, "Hat must follow head width")
        look.hat, look.mask, look.depth, look.chinHeight = 1, style, 1, 1
        local mask = check(look, 1)
        look.depth, look.chinHeight = 7, 7
        local fitted = check(look, 1)
        assert(fitted.depth > mask.depth and fitted.height > mask.height, "Mask must clear nose and chin")
        look.glasses = 2
        assert(check(look, 1).top < fitted.top, "Mask must sit below the frame")
        look.glasses, look.mask = 1, 1
    end
    for key in pairs(slots) do
        if key:match("^ring") then
            for style = 2, Look.limits[key] do
                look[key], look.gloves = style, 1
                local ring = check(look, 1)
                look.gloves = 2
                local gloved = check(look, 1)
                assert(gloved.width > ring.width and gloved.height == ring.height, key)
                look.armwear, look.armEnd = 25, 3
                local gala = check(look, 1)
                assert(gala.width > ring.width and gala.width < gloved.width and gala.height == ring.height, key)
                look.armwear, look.armEnd = 1, 1
            end
            look[key] = 1
        end
    end
end

-- A fitted mesh should survive between frames and be collectible after the last wearer leaves.
local function checkCache(body)
    local look = Look.neutral()
    look.body = body
    look.mask, look.profile, look.chin = 3, 3, 9
    local models = setmetatable({check(look, 1)}, {__mode = "v"})
    renderer.model = nil
    collectgarbage()
    assert(models[1] and check(look, 1) == models[1])
    look, renderer.model = nil, nil
    collectgarbage()
    collectgarbage()
    assert(not models[1], "Unused fit retained indefinitely")
end

-- Two-digit cuts used to collide with the next glove allowance or sleeve number.
local function checkGroups(body)
    local look = Look.neutral()
    look.body, look.gloves, look.ringL4 = body, 2, 2
    local classic = check(look, 1)
    look.armwear, look.armEnd, look.armSide, look.ringL4 = 25, 3, 2, 12
    local leaf = check(look, 1)
    assert(leaf ~= classic)
    look.ringL4, look.ringR4 = 1, 2
    assert(check(look, 1) == classic)
    look.ringR4 = 12
    assert(check(look, 1) ~= leaf)
    look.armSide = 3
    assert(check(look, 1) == leaf)
    look.ringR4, look.armwear, look.wristR, look.outfit = 1, 1, 12, 4
    local shell = check(look, 1)
    look.wristR, look.outfit = 2, 1
    assert(check(look, 1) ~= shell)
end

for body, name in ipairs({"male", "female"}) do
    local look = Look.neutral()
    look.body = body
    renderer.pose = Rig and Rig.new("assets/characters/" .. name .. ".glb"):pose() or {}
    if mock then
        checkFit(body)
        checkCache(body)
        checkGroups(body)
    end
    check(look, 0)
    for field, joint in pairs(slots) do
        local seen = {}
        for choice = 2, Look.limits[field] do
            look[field] = choice
            local decoded = Look.decode(Look.encode(look))
            assert(decoded[field] == choice, field)
            local model = check(decoded, 1)
            assert(renderer.joint == joint and not seen[model], field)
            if field:find("L") then assert(renderer.x < 0, field) end
            if field:find("R") then assert(renderer.x > 0, field) end
            seen[model] = true
            look.height = (choice - 1) % Look.limits.height + 1
            if Rig then renderer.pose:rotate(joint, 0.25, -0.15, 0.1) end
            assert(check(look, 1) == model, "Mesh rebuilt for an unchanged accessory")
        end
        look[field] = 1
    end

    look.earL, look.ears = 2, 1
    local stud, y = check(look, 1), renderer.y
    look.ears = 7
    assert(check(look, 1) == stud and y - renderer.y > 0.01, "Piercing must follow the lobe")
    look.earL, look.wristR, look.outfit = 1, 2, 4
    local bare = check(look, 1)
    look.outfit = 8
    assert(check(look, 1) == bare)
    look.gloves = 2
    assert(check(look, 1) ~= bare)
    look.jacket = 2
    local padded = check(look, 1)
    assert(padded ~= bare)
    look.jacket = 4
    assert(check(look, 1) == padded)
    look.outfit, look.jacket = 2, 1
    look.gloves = 1
    assert(check(look, 1) == padded)
    look.wristR, look.ringL1 = 1, 2
    local ring = check(look, 1)
    look.gloves = 4
    assert(check(look, 1) ~= ring)
    look.gloves = 1

    for key in pairs(slots) do look[key] = 2 end
    check(look, 17)
    check(look, 7, 4)
    check(look, 5, 8)
    check(look, 4, 10)
    check(look, 2, 12)
    for style = 5, Look.limits.neck do
        look.neck = style
        check(look, 5, 9.99)
        check(look, 4, 10)
    end
    look.neck = 4
    check(look, 3, 30)
    for upper = 1, Look.limits.outfit do
        look.outfit = upper
        for style = 2, Look.limits.neck do
            local bracelet = math.min(style, Look.limits.wristL)
            look.wristL, look.wristR, look.neck = bracelet, bracelet, style
            check(look, 17)
        end
    end
    if Rig then
        local motion = require("games.linden.character.motion").new(renderer.pose, body, 9)
        local p = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = {wave = 0}}
        for i = 1, 6 do
            p.speed, p.distance = i == 1 and 5.8 or 0, 0.6
            p.state.wave, p.state.sitting = i == 2 and 1 or 0, i == 6
            p.state.device = i >= 3 and i <= 5 and i - 2 or nil
            motion:apply(p, i)
            check(look, 17)
        end
    end
end
print("PASS accessories | both bodies, 96 Klint presets, isolated ownership, joint sides, mesh reuse and distance")
Geometry = previous
