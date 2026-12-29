local Game = require("games.linden")
local Look = require("games.linden.character.look")
local targets = require("games.linden.island.atlas").targets
local Style = setmetatable({fov = 27}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
assert(os.ensureDirectory("build"))
window.open(1440, 900, "Lindenholm · Rollenmode", true)
assert(not window.visible())
window.limit(0)
local scene = require("engine.client.scene").new(world, Style, require("engine.client.fonts").new())

local function dress(mask, hat, dye, coat, color, hair, eyewear)
    local l = Look.neutral()
    l.mask, l.headwear, l.hatColor = mask, hat, dye
    l.outfit, l.shirtColor, l.coat, l.coatColor = 4, 4, coat, color
    l.hair, l.eyewear, l.frameColor = hair, eyewear or 1, 3
    return l
end

-- Two local actors in actual streamed streets, with the same shadows and ambient motion as gameplay.
local function capture(venue, hour, turn, left, right)
    local origin = targets[venue].origin
    local angle, actors = math.rad(origin.yaw)+turn, {}
    local c, s = math.cos(angle), math.sin(angle)
    local function point(x, z, y)
        local px, pz = targets[venue].x+c*x+s*z, targets[venue].z-s*x+c*z
        return {x = px, y = world:height(px, pz)+y, z = pz}
    end
    for i, look in ipairs({left, right}) do
        local p = Game.spawn(i, "Gast " .. i)
        local offset = i == 1 and -0.31 or 0.31
        local spot = point(offset, 0.18*offset, 0)
        p.x, p.z, p.yaw = spot.x, spot.z, math.pi+angle-offset*1.35
        assert(not world:blocked(p.x, p.z, Game.radius), venue)
        look.body, look.profile, look.height = i, i%3+1, 2*i+2
        look.skin, look.eyes, look.color = 5-i, i+2, i*3
        p.state.look = Look.encode(look)
        actors[i] = p
    end
    local camera = {eye = point(0, 1.75, 1.56), target = point(0, 0, 1.51), yaw = -angle}
    world.environment = Game.environment.preview(hour)
    scene:update(actors[1], actors, 4, true)
    assert(#scene.tiles.queue == 0 and not scene.horizon.required)
    for frame = 1, 12 do
        for id, p in ipairs(actors) do scene.avatars[id]:animate(p, 4+frame/12, actors, world) end
    end
    scene:render(actors[1], actors, camera, 5)
    assert(not window.visible() and window.screenshot("build/masken-" .. venue .. ".png"))
    window.finish()
end

capture("restaurant", 11.5, -1.02, dress(5, 27, 28, 32, 40, 8), dress(6, 1, 3, 83, 106, 57, 8))
capture("wind", 15.5, 1.38, dress(8, 25, 30, 80, 49, 21), dress(7, 28, 14, 89, 29, 51, 4))
capture("baudi", 13, 0.85, dress(10, 26, 55, 95, 28, 22, 6), dress(9, 27, 71, 11, 34, 24))
capture("autohaus", 9.5, 1.18, dress(12, 19, 71, 33, 72, 39), dress(11, 26, 26, 102, 91, 13, 3))
capture("lichtflut", 17.4, 1.96, dress(13, 1, 3, 67, 3, 44), dress(16, 29, 28, 64, 105, 50))
capture("speicher", 18.1, -0.85, dress(14, 28, 9, 77, 43, 16), dress(15, 1, 3, 73, 104, 35))
print("PASS masks | six locations, twelve masks, two dressed actors, hidden world renderer")
