local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Simulation = require("engine.simulation")
local Style = setmetatable({}, {__index = require("games.linden.client")})
local Templates = require("games.linden.editor.templates")
local output = arg[3] or "build/climbing"
assert(os.ensureDirectory(output))
window.open(480, 640, "Lindenholm · Klettern", true)
window.limit(0)
local sim = Simulation.new(Game)
local world, p = sim.world, sim:join(1, "Nora")
local scene = require("engine.client.scene").new(world, Style, require("engine.client.fonts").new())
local time, actors = 0, {p}

-- Look at the climber from the side and keep one picture for every tenth of a second.
local function film(name, x, z, yaw, floor, body)
    p.x, p.z, p.yaw, p.state.floor, p.state.look = x, z, yaw, floor, Templates.codes[body]
    p.state.lift, p.vertical, p.state.ragdoll, p.down = nil, nil, nil, nil
    world.environment = Game.environment.preview(14)
    for _ = 1, 30 do
        time = time + 1/60
        scene:update(p, actors, time, true)
    end
    local y = Levels.view(world, floor):height(x, z)
    assert(sim:action(p, "jump") and p.climbing, name .. " has no edge to climb")
    local s, c = math.sin(yaw + 1.2), math.cos(yaw + 1.2)
    local eye = {x = x + 4.2*s, y = y + 2.4, z = z + 4.2*c}
    local target = {x = x - 0.3*math.sin(yaw), y = y + 1.5, z = z - 0.3*math.cos(yaw)}
    local view = {eye = eye, target = target, yaw = math.atan2(target.x - eye.x, eye.z - target.z)}
    for i = 0, 96 do
        if i % 12 == 0 then
            scene:render(p, actors, view, time)
            assert(window.screenshot(("%s/%s-%d.png"):format(output, name, i/12)))
            window.finish()
        end
        sim:step()
        time = time + 1/60
        scene:update(p, actors, time, true)
    end
end

local hotel
for _, b in ipairs(require("games.linden.klint.homes.stock").all()) do hotel = b.id == "layover-hotel" and b or hotel end
local x, z = hotel:point(hotel.w/2 - 0.8, 0)
film("parapet", x, z, -math.pi/2, hotel.top, 2)
film("crate", 161, 13046.3, 0, 0, 5)
