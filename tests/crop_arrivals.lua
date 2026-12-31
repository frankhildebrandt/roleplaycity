-- Exercise network look changes with actual worker jobs. Force the per-frame limit independently of worker speed.
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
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

return function(renderer)
    for body = 1, 2 do
        local own = player(1, body, 270)
        local me = Avatar.new()
        me:animate(own, 1, nil, nil, true)
        assert(not own.cropJobs and me.look.top == 270)
        local p, other = player(2, body, 277), player(3, body, 277)
        assert(p.cropJobs.top277 == other.cropJobs.top277)
        local avatar = Avatar.new()
        avatar:animate(p, 1, nil, nil, false, true)
        assert(avatar.provisional and avatar.look.top == 1 and avatar.look.outfit == 4)
        change(p, 278)
        assert(p.cropJobs.topCups278 and not p.cropJobs.top277)
        finish(avatar, p)
        change(p, 279)
        avatar:animate(p, 1, nil, nil, false, true)
        assert(avatar.look.top == 278)
        finish(avatar, p)
        change(p, 16)
        assert(not p.cropJobs and not p.cropSkin)
        finish(avatar, p)

        -- A request may still be decoding when the network replaces the entire look.
        local look = Look.decode(p.state.look)
        look.top, look.age, look.skin = 271, 3, 5
        p.state.look = Look.encode(look)
        Avatar.prepare(p, false)
        local old = p.cropSkin.face
        Avatar.canShow(p)
        look.age, look.skin = 2, 3
        p.state.look = Look.encode(look)
        Avatar.prepare(p, false)
        assert(old ~= p.cropSkin.face)
        local start = clock.now()
        while not Avatar.canShow(p) do assert(clock.now() - start < 5) end
        finish(avatar, p)
        assert(avatar.look.age == 2 and avatar.look.skin == 3 and not p.cropSkin)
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
    print("PASS crop arrivals | priority, shared jobs, pending outfit, replacement and distance")
end
