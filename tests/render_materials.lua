local Scenes = require("tests.render_scenes")
local Materials = require("games.linden.scenery.materials")

-- One picture per generated material: a floor, a wall, a pillar and a ball in the paint it usually wears.
local paints = {
    {"grass", 0x879e58}, {"soil", 0x746147}, {"gravel", 0x9a9182}, {"sand", 0xd5c598},
    {"rock", 0x88887c}, {"asphalt", 0x5c6266}, {"concrete", 0xccc6b8}, {"plaster", 0xe9bb83},
    {"brick", 0xaa5e48}, {"roof", 0x9c5040}, {"planks", 0x92563d}, {"bark", 0x745741},
    {"leaves", 0x709a56}, {"needles", 0x3e674f},
}

local function sample(color)
    local g = Geometry.new()
    g:box(0, 0.06, 0, 9, 0.12, 9, color)
    g:box(0, 1.6, -4.4, 9, 3.2, 0.3, color)
    g:tube(2.6, 0, -2.2, 2.6, 2.6, -2.2, 0.42, 0.42, 24, color)
    g:oval(-2.5, 1.05, -2.3, 0.95, 0.95, 0.95, 24, color)
    g:upload()
    return g
end

return function(client, game)
    Scenes.resize(1600, 1000)
    Scenes.start(client, game)
    local x, z = -255, 72
    local y = client.world:height(x, z)
    local place = {name = "muster", x = x, z = z + 1.2, yaw = 0, pitch = 0.16, hour = 10.5, sky = "sun", first = true}
    Scenes.enter(client, game, place)
    Scenes.settle(client)
    for i, paint in ipairs(paints) do
        local mesh = sample(Materials[paint[1]] + paint[2])
        client.scene.fixtures = {draw = function(_, renderer) renderer:draw(mesh, x, y, z, 0, 0, 0) end}
        client:render(0, ("build/muster-%02d-%s.png"):format(i, paint[1]))
        mesh:release()
    end
    print("PASS materials", #paints)
end
