local Fixture = require("tests.admin.fixture")
local Camera = require("engine.client.camera")
local Game = require("games.linden")
local Diagnostics = require("games.linden.admin.diagnostics")
local aim = require("games.linden.admin.aim")
local f, p, inbox = Fixture()
local world, camera = f.sim.world, Camera.new()

local function ray(x, y, z, dx, dy, dz, car)
    return aim(world, {eye={x=x, y=y, z=z}, target={x=x+dx, y=y+dy, z=z+dz}}, car)
end

-- Existing landmarks, vehicle hulls and a live entrance must share one depth order.
local tower, d = ray(-18, 31, -78, 0, 0, -1)
assert(tower:match("Haus #%d+ · Uhrturm") and math.abs(d-11) < 0.001)
local door, threshold = ray(-0.5, 1.3, 6.35, 0, 0, -1)
assert(door:match("^Tür #%d+") and math.abs(threshold-6.28) < 0.001)
local car, distance = ray(-10.7, 1.3, 22, 0, 0, -1)
assert(car:find(require("games.linden.vehicles.registration").of(1), 1, true) and math.abs(distance-4.965) < 0.001)
assert(ray(-10.7, 1.3, 22, 0, 0, -1, 1) ~= car)
local ground, height = ray(-0.5, 1.3, 6.35, 0, -1, 0)
assert(ground == "Boden" and math.abs(height-1.3) < 0.01)
assert(ray(-0.5, 200, 6.35, 0, 1, 0):find("Freie Sicht"))

p.x, p.z, p.state.lift = 0, 12, 8.5
camera.yaw, camera.pitch, camera.first = math.pi/2, -math.pi/12, true
camera:place(world, p)
world.environment = Game.environment.preview(8.5, 8672)
local view = {me=p, camera=camera, inbox=inbox, world=world, location=Game.location(world, p)}
local values = {}
for _, row in ipairs(Diagnostics.read(view)) do values[row[1]] = row[2] end
assert(values.Ort:find("Altstadt") and values.Karte:find("#" .. world.grid:at(0,12).id))
assert(values.Blick:find("O  90.0°") and values.Blick:find("+15.0°", 1, true))
assert(values.Boden:find("Asphalt") and values["Höhe"]:find("8.50 m"))
assert(values.Spielzeit == "08:30:00" and values.Welt:find("02:24:32"))
require("tests.admin.activity")(view)
assert(values.Version:find("Protokoll") and Diagnostics.copy(view):find("Kamera yaw 1.570796"))
