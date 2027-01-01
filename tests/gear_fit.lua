-- Usage: check3d taschensitz. How bags and holsters sit on finished figures.
local Appearance = require("games.linden.gear.appearance")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Rotation = require("games.linden.character.animation.rotation")
window.open(640, 480, "Taschen", true)

-- Carry a point of a drawn model into the world.
local function placed(row, x, y, z)
    x, y, z = Rotation.apply({row[8], row[5], row[6], row[7]}, x * row[4], y * row[4], z * row[4])
    return x + row[1], y + row[2], z + row[3]
end

-- Return how far the loop of a holster is from the side of the hips and how far its pouch leans outwards.
local function holstered(body, fields, state, speed)
    local look, row = Look.neutral(), nil
    look.body = body
    for key, value in pairs(fields) do look[key] = value end
    state.look, state.mode, state.wave, state.gear = Look.encode(look), 2, 0, {hip = "holster"}
    local avatar, player = Avatar.new(), {id = 1, x = 0, z = 0, yaw = 0, speed = speed, distance = 0, state = state}
    for i = 1, 60 do avatar:animate(player, i / 60) end
    local motion, bed = avatar.motion, StrapBed.new(body, true)
    Appearance.wear({objects = function(_, _, _, place) row = place end}, avatar.pose, motion, look, state, 1)
    for _, part in ipairs(avatar.parts) do
        if part.kind ~= 1 then bed:add(part.mesh) end
    end
    local height = motion.arms.gear.seats.hip[2]
    local belt = bed:reach(1, 0, height - 0.02, height + 0.02, 0.04)
    local x, y = placed(row, 0.025, 0, 0)
    local low, deep = placed(row, 0.025, -0.1, 0)
    return (x - motion.x) / motion.scale - belt, (low - x) / (y - deep)
end

for body = 1, 2 do
    for _, fields in ipairs({{}, {build = 9, hipWidth = 9}, {build = 1}, {coat = 51}}) do
        for _, speed in ipairs({0, 1.5}) do
            local gap, lean = holstered(body, fields, {}, speed)
            assert(math.abs(gap) < 0.015, ("A holster is %.3f m away from the belt"):format(gap))
            assert(math.abs(lean) < 0.10, ("A holster leans by %.2f"):format(lean))
        end
    end
    local _, lean = holstered(body, {}, {sitting = true}, 0)
    assert(math.abs(lean) < 0.10, "A holster hangs down beside a chair")
end

print("PASS taschensitz")
