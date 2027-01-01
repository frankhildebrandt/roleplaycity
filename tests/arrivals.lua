-- People who come into sight leave the heavy work to other threads and share a small part of every frame. This suite
-- counts calls and charges every upload a fixed price on a clock of its own, so a busy computer changes nothing.
local BodyHair = require("games.linden.character.body_hair")
local Look = require("games.linden.character.look")
local Cast = require("tests.arrival_cast")
local native, now, frame, atOnce = Rig, 0, 0, 0
local price = {mesh = 0.0004, texture = 0.003}

-- Whatever holds up the frame for long: reading files and computing meshes outside of a job.
local function slow(result)
    atOnce = atOnce + 1
    return result
end

local mesh = {__index = {hangs = function() return false end, short = function() return false end,
                         flare = function() return 0 end, hem = function() return 0 end}}

local function part(_, name)
    return setmetatable({name = name}, mesh)
end

-- A job is done two frames after its start. Taking its result costs the upload.
local function job(result, cost)
    local due = frame + 2
    return {ready = function() return frame >= due end, take = function()
        assert(frame >= due, "Nobody may wait for a job")
        now = now + cost
        return result
    end}
end

local rigs = {}
local function rig(path)
    rigs[path] = rigs[path] or native.new(path)
    local source = rigs[path]
    return {
        part = function(...) return slow(part(...)) end, start = function(...) return job(part(...), price.mesh) end,
        sew = function(...) return slow(part(...)) end, startSewing = function(...) return job(part(...), price.mesh) end,
        has = function(_, name) return source:has(name) end, pose = function() return source:pose() end,
        field = function() return {} end,
    }
end

local decoding = {}
local Surface = {
    prepare = function(path)
        decoding[path] = decoding[path] or frame + 2
        return frame >= decoding[path]
    end,
    new = function(path)
        if not decoding[path] or frame < decoding[path] then slow() end
        now = now + price.texture
        return {patterns = function() end, release = function() end}
    end,
    lined = function() return slow({release = function() end}) end, trim = function() return 0 end,
}

local function hair() return {part(nil, "tufts"), part(nil, "distant")} end
local silent = {__index = function() return function() end end}
local function stub() return setmetatable({}, silent) end

local env = setmetatable({
    Rig = {new = function(path) return slow(rig(path)) end},
    RigJob = {new = function(path) return job(rig(path), 0) end}, Surface = Surface,
    LiningJob = {new = function() return job({release = function() end}, price.mesh) end},
    HairJob = {new = function() return job(hair(), price.mesh) end}, growHair = function() return slow(hair()) end,
    SkinBatch = {new = stub}, StaticModel = {new = stub}, StrapBed = {new = function() return {add = function() end, reach = function() return 0.1 end} end},
    clock = setmetatable({now = function() return now end}, {__index = clock}),
}, {__index = _G})
local loaded = {["games.linden.character.look"] = Look}
function env.require(name)
    if loaded[name] == nil then
        local path = name:gsub("%.", "/")
        local chunk = loadfile(path .. ".lua") or loadfile(path .. "/init.lua")
        loaded[name] = chunk and setfenv(chunk, env)(name) or require(name)
    end
    return loaded[name]
end
local Avatar = env.require("games.linden.avatar")
Avatar.warm({pulse = function() end})
atOnce = 0

local function person(i, gear)
    return {id = i, x = 0, z = 0, yaw = 0, speed = 0, distance = 0,
            state = {look = Cast.look(i), mode = 2, wave = 0, floor = 0, gear = gear}}
end

-- Return the longest share of a frame in seconds.
local function play(people, each)
    local longest = 0
    for count = 1, 5000 do
        -- The workshop for tops is the real one and needs a moment.
        clock.sleep(1)
        frame = frame + 1
        now = now + 1 / 60
        local before, fitting = now, false
        for _, one in ipairs(people) do
            one.avatar:animate(one.player, frame / 60, nil, nil, false, 5)
            fitting = fitting or one.avatar.fitting ~= nil
            if each then each(one) end
        end
        longest = math.max(longest, now - before)
        if not fitting then return longest, count end
    end
    error("Somebody never arrives")
end

-- Body hair grows once somebody comes close, so it does not count as clothing.
local function keys(avatar)
    local list, hairy = {}, false
    for _, one in ipairs(avatar.parts) do
        if one.kind == 19 then hairy = true else list[#list + 1] = one.key or one.mesh.name end
    end
    return table.concat(list, "|"), hairy
end

-- What the same person wears without any patience.
local function expected(player)
    local avatar = Avatar.new()
    avatar:animate(setmetatable({}, {__index = player}), frame / 60)
    return (keys(avatar))
end

local bags = {back = "pack", hip = "holster"}
local crowd = {}
for i = 2, 25 do
    crowd[#crowd + 1] = {player = person(i, i % 3 == 0 and bags or nil), avatar = Avatar.new(i)}
end
local longest, frames = play(crowd, function(one)
    assert((one.avatar.parts == nil) == one.avatar.hidden, "Nobody shows up before the clothes are complete")
end)
assert(atOnce == 0, atOnce .. " heavy steps held up a frame")
assert(longest <= 0.002 + price.texture + 1e-6, ("The uploads of one frame took %.1f ms"):format(longest * 1000))
for _, one in ipairs(crowd) do
    assert(not one.avatar.hidden and not one.avatar.provisional)
    local worn, hairy = keys(one.avatar)
    assert(worn == expected(one.player), "Patience changed the clothes of " .. one.player.id)
    assert(hairy == BodyHair.any(one.avatar.look) and one.avatar.shaved, "Body hair belongs to a close arrival")
end

-- Somebody who changes keeps the old clothes on until the new ones are complete.
atOnce = 0
local one = {player = person(3, bags), avatar = crowd[2].avatar}
local before = one.avatar.parts
one.player.state.look = Cast.look(18)
play({one}, function(changing)
    assert(not changing.avatar.hidden and (changing.avatar.fitting == nil or changing.avatar.parts == before))
end)
assert(atOnce == 0 and one.avatar.parts ~= before and (keys(one.avatar)) == expected(one.player))

-- Whoever needs the clothes now gets them, even with a fitting under way. Leaving drops it.
local hasty = {player = person(40), avatar = Avatar.new(40)}
hasty.player.state.look = Cast.look(29)
hasty.avatar:animate(hasty.player, frame / 60, nil, nil, false, 5)
assert(hasty.avatar.hidden and hasty.avatar.fitting)
hasty.avatar:animate(hasty.player, frame / 60, nil, nil, true)
assert(not hasty.avatar.hidden and not hasty.avatar.fitting and (keys(hasty.avatar)) == expected(hasty.player))
hasty.player.state.look = Cast.look(30)
hasty.avatar:animate(hasty.player, frame / 60, nil, nil, false, 5)
hasty.avatar:release(frame / 60)
assert(not hasty.avatar.fitting)
print(("  24 people in %d frames, longest share %.1f ms"):format(frames, longest * 1000))
