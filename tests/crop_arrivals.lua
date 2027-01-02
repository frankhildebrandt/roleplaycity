-- Exercise network look changes with actual worker jobs. Force the per-frame limit independently of worker speed.
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Ranks = require("games.linden.duty.ranks")
local Photos = require("games.linden.character.skin_photos")
local Studio = require("tests.studio")
assert(Avatar.prepare, "Enable RPC_CROP_PILOT")

local function player(id, body, cut)
    local p = {id = id, x = 0, z = 0, yaw = 0, speed = 0, distance = 0, state = {walk = 1, wave = 0}}
    local look = Look.neutral()
    look.body, look.top, look.outfit, look.trousers, look.bottom = body, cut, 8, 8, 60
    p.state.look = Look.encode(look)
    Avatar.prepare(p, id == 1)
    return p
end

local function change(p, cut)
    local look = Look.decode(p.state.look)
    look.top = cut
    p.state.look = Look.encode(look)
    Avatar.prepare(p, false)
end

local function finish(avatar, p)
    local start = clock.now()
    repeat
        avatar:animate(p, 1)
        assert(clock.now() - start < 5, "Outfit did not arrive")
    until not p.cropJobs
    assert(avatar.look.top == Look.decode(p.state.look).top and not avatar.provisional)
end

-- The translucent top also holds the body photograph through its lining.
local function lining(avatar)
    for _, part in ipairs(avatar.parts) do
        if part.kind == 1 and (part.variant == -64 or part.variant == -128) then
            assert(avatar.parts.photos[part.texture], "Lining kept an untracked skin texture")
            return part.texture
        end
    end
    error("Expected the inset skin of top 278")
end

-- Keep shared photos until the last wearer leaves. A brief return cancels retirement.
local function returning(avatar, p)
    local kept = Photos.count()
    local face, inset = avatar.parts[1].texture, lining(avatar)
    local second = Avatar.new()
    finish(second, p)
    assert(second.parts[1].texture == face and lining(second) == inset)
    avatar:release(1)
    Avatar.trim(2)
    assert(Photos.count() == kept)
    second:release(2)
    Avatar.trim(2.25)
    local again = Avatar.new()
    finish(again, p)
    Avatar.trim(3)
    assert(again.parts[1].texture == face and lining(again) == inset and Photos.count() == kept)
    again:release(3)
    Avatar.trim(3.6)
    assert(Photos.count() < kept, "Nobody wears these photos any more")
end

-- Dress a stranger over several frames, as the scene does.
local function patiently(avatar, p, frames)
    local start = clock.now()
    for i = 1, frames or math.huge do
        avatar:animate(p, 1 + i / 60, nil, nil, false, 5)
        Avatar.trim(1)
        if not frames and not avatar.fitting and not p.cropJobs then return end
        assert(clock.now() - start < 5, "Outfit did not arrive")
        clock.sleep(1)
    end
end

return function(renderer)
    for body = 1, 2 do
        local own = player(1, body, 270)
        local me = Avatar.new()
        me:animate(own, 1, nil, nil, true)
        assert(not own.cropJobs and me.look.top == 270)
        local p, other = player(2, body, 277), player(3, body, 277)
        assert(p.cropJobs.top277 == other.cropJobs.top277)
        -- Police and clinic uniforms cancel both requests. Plain-clothes shifts keep the same network look.
        for _, duty in ipairs({1, 6}) do
            p.state.duty = duty
            Avatar.prepare(p, false)
            assert(not p.cropCode and not p.cropJobs)
            p.state.duty = Ranks.plain
            Avatar.prepare(p, false)
            assert(p.cropJobs.top277 == other.cropJobs.top277)
        end
        local avatar = Avatar.new()
        avatar:animate(p, 1)
        assert(avatar.provisional and avatar.look.top == 1 and avatar.look.outfit == 4)
        change(p, 278)
        assert(p.cropJobs.topCups278 and not p.cropJobs.top277)
        finish(avatar, p)
        change(p, 279)
        avatar:animate(p, 1)
        assert(avatar.look.top == 278)
        finish(avatar, p)
        change(p, 16)
        assert(not p.cropJobs)
        finish(avatar, p)

        -- A request may still be decoding when the network replaces the entire look.
        local look = Look.decode(p.state.look)
        look.top, look.age, look.skin = 271, 3, 5
        p.state.look = Look.encode(look)
        Avatar.prepare(p, false)
        patiently(avatar, p, 2)
        assert(avatar.look.top == 16, "The old clothes stay on")
        look.top, look.age, look.skin = 278, 2, 3
        p.state.look = Look.encode(look)
        Avatar.prepare(p, false)
        patiently(avatar, p)
        assert(avatar.look.top == 278 and avatar.look.age == 2 and avatar.look.skin == 3)
        local start = clock.now()
        while Avatar.trim(1) > 0 do assert(clock.now() - start < 5, "Abandoned photos remained queued") end
        returning(avatar, p)
    end
    -- Keep the camera fixed to compare both sides of the distance threshold at readable scale.
    local draw = Avatar.draw
    function Avatar:draw(target, p, time)
        draw(self, target, p, time, p.testDistance)
    end
    Studio.sheet(renderer, "crop-lod", 4, 2, function(p, i)
        local body, cut = i <= 4 and 1 or 2, (i - 1) % 4 < 2 and 278 or 276
        p.state.look = player(4, body, cut).state.look
        p.testDistance = i % 2 == 1 and 29.9 or 30
        return 5, body == 1 and 1.37 or 1.26, 1
    end)
    Avatar.draw = draw
    print("PASS crop arrivals | priority, shared jobs, replacement, photo lifetime and distance")
end
