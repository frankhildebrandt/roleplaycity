-- Run with luajit tests/accessories.lua or from a graphics test with an open window.
-- A standalone run checks mesh construction and attachment without creating a GPU context.
local previous = Geometry
if not Geometry or (arg and arg[1] == "test") then
    package.path = "./?/init.lua;" .. package.path
    local function emit(self, ...)
        assert(not self.uploaded)
        for i = 1, select("#", ...) do assert(math.abs((select(i, ...))) < math.huge) end
        self.drawn = true
    end
    local function upload(self)
        assert(self.drawn and not self.uploaded)
        self.uploaded = true
    end
    Geometry = {new = function()
        return {box = emit, triangle = emit, oval = emit, tube = emit, upload = upload}
    end}
end

local Accessories = require("games.linden.character.accessories")
local Look = require("games.linden.character.look")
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
    return renderer.model
end

for body, name in ipairs({"male", "female"}) do
    local look = Look.neutral()
    look.body = body
    renderer.pose = Rig and Rig.new("assets/characters/" .. name .. ".glb"):pose() or {}
    check(look, 0)
    for field, joint in pairs(slots) do
        local seen = {}
        for choice = 2, 4 do
            look[field] = choice
            local model = check(look, 1)
            assert(renderer.joint == joint and not seen[model], field)
            if field:find("L") then assert(renderer.x < 0, field) end
            if field:find("R") then assert(renderer.x > 0, field) end
            seen[model] = true
            look.height = choice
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
    look.neck = 4
    check(look, 3, 30)
    for upper = 1, Look.limits.outfit do
        look.outfit = upper
        for style = 2, 4 do
            look.wristL, look.wristR, look.neck = style, style, style
            check(look, 17)
        end
    end
end
print("PASS accessories | both bodies, all slots, joint sides, mesh reuse and distance")
Geometry = previous
