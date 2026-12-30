local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Studio = require("tests.studio")
local shader = require("engine.client.shader")

assert(os.ensureDirectory("build"))
window.open(1600, 920, "Dienstkleidung", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1024, shader)

-- Change only the replicated rank, keeping the same character code throughout the shift.
local function change(body)
    local original = Look.neutral()
    original.body, original.hair, original.glasses = body, 49, 3
    original.hat, original.jacket, original.neck = 2, 3, 4
    local code = Look.encode(original)
    local player = {id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = {wave = 0, look = code}}
    local avatar = Avatar.new()
    local function fit(rank, time)
        player.state.duty = rank
        avatar:animate(player, time)
        assert(player.state.look == code and avatar.look.duty == rank)
        assert(avatar.look.body == body and avatar.look.hair == original.hair)
        return avatar.parts
    end
    local civilian = fit(nil, 0)
    local styles, textures = {}, {}
    for id = 1, 10 do
        local parts = fit(id, id)
        local top, trousers = parts[3], parts[4]
        assert(top.kind == 4 and trousers.kind == 4 and top.mesh and trousers.mesh)
        assert(top.texture and not textures[top.texture] and top.texture ~= civilian[3].texture)
        if id >= 9 then
            assert(parts[5].near and parts[5].texture == top.texture and parts[5].mesh ~= top.mesh)
        end
        local shoes = parts[id >= 9 and 6 or 5]
        if id <= 5 then
            local matched = false
            for _, item in ipairs(civilian) do
                if item.mesh == shoes.mesh and item.texture == shoes.texture then matched = true end
            end
            assert(shoes.kind == 4 and matched)
        else
            assert(shoes.kind == 14 and shoes.variant == 13)
        end
        textures[top.texture] = true
        local cut = avatar.look.outfit
        assert(not styles[cut] or styles[cut] == top.mesh)
        styles[cut] = top.mesh
        assert(fit(id, id + .1) == parts)
    end
    local restored = fit(nil, 11)
    assert(Look.encode(avatar.look) == code and restored[3].mesh == civilian[3].mesh)
end

local styles = {{16, 20, 27, 30, 3}, {66, 38, 58, 61, 70}}

-- Each column keeps the same rank. The two rows exercise both base figures.
local function sheet(group, name, setup)
    Studio.sheet(renderer, "duty-" .. group .. name, 5, 2, function(p, i)
        local body, rank = math.ceil(i/5), (i-1)%5 + 1
        local look = Look.neutral()
        look.body, look.hair, look.skin = body, styles[body][rank], ({2, 4, 5, 3, 1})[rank]
        look.profile, look.age, look.color = (rank-1)%3 + 1, rank == 5 and 3 or 1, rank == 5 and 7 or 2
        look.glasses = rank == 4 and 3 or 1
        p.state.duty = rank + (group == "klinik" and 5 or 0)
        local distance, target = setup(p, look, rank)
        p.state.look = Look.encode(look)
        return distance, target
    end)
end

for body = 1, 2 do change(body) end
for _, group in ipairs({"polizei", "klinik"}) do
    sheet(group, "", function() return 9.1, .93 end)
    sheet(group, "-front", function(p, look)
        p.yaw = 0
        return 3.9, look.body == 1 and 1.36 or 1.26
    end)
    sheet(group, "-back", function(p, look)
        p.yaw, look.hair = math.pi, look.body == 1 and 13 or 66
        return 3.9, look.body == 1 and 1.36 or 1.26
    end)
    sheet(group, "-side", function(p, look)
        p.yaw = look.body == 1 and -1.23 or 1.23
        look.build, look.fitness, look.height = 9, 1, 9
        return 9.9, 1
    end)
    sheet(group, "-run", function(p, look, rank)
        p.speed, p.distance, p.yaw = 5.8, .47*rank, .70
        look.build, look.fitness, look.height = 1, 7, 1
        look.hair = ({8, 45, 50, 57, 71})[rank]
        return 9.1, .86
    end)
    sheet(group, "-wave", function(p, look, rank)
        p.state.wave, p.yaw = 1.1, -.65
        look.build, look.fitness, look.height = 9, 7, 9
        look.hair = ({61, 48, 62, 49, 8})[rank]
        return 10.2, 1.02
    end)
    sheet(group, "-sit", function(p, look)
        p.state.sitting, p.yaw = true, .52
        look.build, look.fitness, look.height, look.hair = 1, 1, 1, 49
        return 7.6, .69
    end)
end
assert(not window.visible())
print("PASS all duty uniforms, rank changes, animated fits and civilian restoration")
