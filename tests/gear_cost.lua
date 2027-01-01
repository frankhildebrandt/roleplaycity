-- Usage: check3d taschenkosten. How long putting on bags holds up a frame, and what a figure wears until it is done.
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
window.open(640, 480, "Taschen", true)
local outfits = {{top = 5}, {coat = 51, hair = 8}, {dress = 120, hair = 8}, {bottom = 60, top = 8, coat = 3},
                 {skirt = 2, top = 5}, {shorts = 2}, {coat = 22, bottom = 12}, {top = 30, build = 9}}
local bags = {back = "pack", hip = "holster"}

local function person(i)
    local look = Look.neutral()
    look.body = i % 2 + 1
    for key, value in pairs(outfits[(i - 1) % #outfits + 1]) do look[key] = value end
    look.chest, look.build, look.fitness = 1 + i % 9, 1 + (i * 5) % 9, 1 + i % 7
    return {id = i, x = 0, z = 0, yaw = 0, speed = 1.4, distance = 0, state = {look = Look.encode(look), mode = 2, wave = 0}}
end

-- Animate one frame and return how many milliseconds it took.
local now = 1
local function frame(avatar, player, patient, urgent)
    now = now + 1 / 60
    player.distance = player.distance + player.speed / 60
    local start = clock.now()
    avatar:animate(player, now, nil, nil, urgent, patient and 5 or nil)
    return (clock.now() - start) * 1000
end

-- Return the longest frame and the number of frames until the bags sit. Nothing else about the figure may jump.
local function settle(avatar, player, urgent)
    local most, count = 0, 0
    repeat
        local pose, motion = avatar.pose, avatar.motion
        most, count = math.max(most, frame(avatar, player, true, urgent)), count + 1
        assert(not motion or avatar.pose == pose and avatar.motion == motion, "Bags keep the stride")
        assert(count < 600, "The bags never arrive")
        clock.sleep(4)
    until avatar.motion and avatar.motion.arms.gear.seats.back and avatar.motion.arms.gear.seats.hip
    return most, count
end

local rows = {{"Anlegen in einem Bild"}, {"Anlegen verteilt, längstes Bild"}, {"Ankunft ohne Taschen"},
              {"Ankunft mit Taschen, längstes Bild"}, {"Bilder bis zum Sitz"}}
local function add(row, value) table.insert(rows[row], value) end

for i = 1, 40 do
    local player, avatar = person(i), Avatar.new(i)
    if i % 4 == 0 then
        frame(avatar, player)
        player.state.gear = bags
        add(1, frame(avatar, player))
    elseif i % 4 == 1 then
        frame(avatar, player)
        player.state.gear = bags
        local most, count = settle(avatar, player, true)
        add(2, most)
        add(5, count)
    elseif i % 4 == 2 then
        add(3, frame(avatar, player, true))
    else
        player.state.gear = bags
        add(4, (settle(avatar, player)))
    end
end

-- The clothes of a patient figure end up like those of any other, whatever it puts on or takes off in between.
local function check(player, avatar)
    local other, twin = Avatar.new(), setmetatable({}, {__index = player})
    frame(other, twin)
    assert(#avatar.parts == #other.parts and avatar.strapped == other.strapped and not avatar.fitting)
    for i, part in ipairs(avatar.parts) do assert(part.key == other.parts[i].key, part.key) end
    for place, seat in pairs(other.parts.seats or {}) do
        for i = 1, 3 do assert(math.abs(seat[i] - avatar.parts.seats[place][i]) < 1e-6, place) end
    end
end
for i = 41, 44 do
    local player, avatar, before = person(i), Avatar.new(i), nil
    repeat frame(avatar, player, true) until not avatar.fitting
    check(player, avatar)
    player.state.gear, before = bags, avatar.parts
    frame(avatar, player, true)
    assert(i > 41 or avatar.fitting, "New straps take time")
    assert(not avatar.fitting or avatar.parts == before, "The old clothes stay on")
    player.state.gear = nil
    repeat frame(avatar, player, true) until not avatar.fitting
    check(player, avatar)
    player.state.gear = bags
    for _ = 1, 3 do frame(avatar, player, true) end
    player.state.look = person(i + 1).state.look
    repeat frame(avatar, player, true) until not avatar.fitting
    check(player, avatar)
    player.state.gear = {left = "sports"}
    repeat frame(avatar, player, true) until not avatar.fitting
    check(player, avatar)
end
for _, row in ipairs(rows) do
    local name = table.remove(row, 1)
    table.sort(row)
    print(("%-36s Median %5.1f  höchstens %5.1f"):format(name, row[math.ceil(#row / 2)], row[#row]))
end
assert(rows[2][math.ceil(#rows[2] / 2)] < 0.4 * rows[1][math.ceil(#rows[1] / 2)], "Straps hold up the frame")
print("PASS taschenkosten")
