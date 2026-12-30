local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local shader = require("engine.client.shader")

assert(os.ensureDirectory("build"))
window.open(1600, 960, "KCPD", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, shader)

-- Re-equip one avatar on travel and at each locker change without changing the saved look.
for body = 1, 2 do
    local look = Look.neutral()
    look.body = body
    local p = {id = 1, x = 0, z = 0, speed = 0, yaw = 0, state = {wave = 0, duty = 2, look = Look.encode(look)}}
    local avatar = Avatar.new()
    avatar:animate(p, 0)
    local home = avatar.parts[3].texture
    p.z = 12008
    avatar:animate(p, 1)
    local klint = avatar.parts[3].texture
    assert(klint ~= home and avatar.look.kcpd == 0)
    local textures, armor = {}, nil
    for i = 1, 3 do
        p.state.vest = i
        avatar:animate(p, i+1)
        local vest = avatar.parts[5]
        assert(avatar.parts[3].texture == klint and vest.kind == 4 and vest.mesh and not textures[vest.texture])
        textures[vest.texture] = true
        if i == 2 then armor = vest.mesh end
        if i == 3 then assert(armor == vest.mesh) end
    end
    p.z = 0
    avatar:animate(p, 5)
    assert(avatar.parts[3].texture == home and not avatar.look.kcpd)
end

local function sheet(name, setup)
    Studio.sheet(renderer, "kcpd-duty-" .. name, 5, 2, function(p, i)
        local look = Look.neutral()
        local rank = (i-1)%5+1
        look.body = math.ceil(i/5)
        look.hair, look.skin = look.body == 1 and 13 or 66, rank
        p.state.duty = rank
        p.kcpd = 0
        local distance = setup(p, look, rank)
        p.state.look = Look.encode(look)
        if distance then return distance, .93 end
        if p.state.sitting then return 4.7, look.body == 1 and .86 or .78 end
        return 4.1, look.body == 1 and 1.33 or 1.23
    end)
end

sheet("lineup", function(p, look, rank)
    p.kcpd = ({0, 1, 2, 3, 0})[rank]
    return 9.1
end)
for _, back in ipairs({false, true}) do
    local suffix = back and "back" or "front"
    sheet(suffix, function(p) p.yaw = back and math.pi or 0 end)
    sheet("vest-" .. suffix, function(p, look, rank)
        p.kcpd = ({1, 2, 3, 1, 2})[rank]
        p.yaw = (back and math.pi or 0) + (rank > 3 and .94 or 0)
    end)
end
sheet("motion", function(p, look, rank)
    p.kcpd, p.yaw = (rank-1)%3+1, -.65
    look.build, look.fitness = rank%2 == 1 and 9 or 1, 7
    if rank <= 3 then p.speed, p.distance = 5.8, .47*rank else p.state.wave = 1.1 end
end)
sheet("seated", function(p, look, rank)
    p.kcpd, p.yaw, p.state.sitting = (rank-1)%3+1, .61, true
    look.build, look.fitness, look.fullness = 1, 1, rank%2 == 1 and 9 or 1
    look.bust, look.chest = 9, 9
end)
print("PASS KCPD duty, island change and fitted vests")
