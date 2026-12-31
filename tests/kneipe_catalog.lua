-- Native client only. Use the launcher's temporary directory for the blank workshop document.
local visit = require("tests.kneipe")
local World = require("engine.world")
local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Document = require("games.linden.workshop.document")
local Project = require("games.linden.workshop.project")
local Placement = require("games.linden.workshop.placement")

local path = "kneipe-workshop-" .. tostring(clock.now()):gsub("%.", "") .. ".lua"
assert(not io.open(path, "rb"))
local file = assert(io.open(path, "wb"))
assert(file:write(Document.new({}).text))
assert(file:close())
local project = Project.load(Game.layout, nil, path)
assert(os.remove(path))
local pub = require("games.linden.placements.kneipe")
local count = 0
for _, item in ipairs(project.items) do
    if item.id:match("^kneipe_") then
        assert(not item.draft and item.triangles > 0, item.id)
        count = count + 1
    end
end
assert(count == 47, "Incomplete pub catalogue")

-- Check the actual Westhafen venue and the alley to the neighbouring house.
local harbour = World.new(Game.layout)
local target = Atlas.targets.kneipe
visit(harbour, target.origin)
for _, item in ipairs(harbour.objects.all) do
    if math.abs(item.x - target.origin.x) < 7 and math.abs(item.z - target.origin.z) < 15 then
        local issue = Placement.check(harbour, item, item)
        assert(not issue, item.shape.id .. " " .. tostring(issue))
    end
end
local walker = Game.spawn(1, "Mira")
assert(Game.action(harbour, walker, {walker}, "travel:kneipe"))
local function arrive(x, z)
    x, z = target.origin.x + x, target.origin.z + z
    harbour:move(walker, x - walker.x, z - walker.z, Game.radius)
    assert(math.abs(walker.x - x) + math.abs(walker.z - z) < 0.001, "Blocked Westhafen alley")
end
arrive(-7.35, target.distance)
arrive(-7.35, -14.99)
arrive(4.5, -14.99)
arrive(4.5, -11.51)

-- A second player sees both states and can keep a door from closing in the server simulation.
local sim = Simulation.new(Game)
local host, guest = sim:join(1, "Nora"), sim:join(2, "Ole")
local function snapshot()
    for _ = 1, 8 do sim:step() end
    return assert(Protocol.readSnapshot(Protocol.snapshot(sim, guest), Game))
end
for _, x in ipairs({-4.84, -0.82}) do
    host.x, host.z = target.origin.x + x, target.origin.z - 10.77
    guest.x, guest.z = host.x, target.origin.z - 12.22
    local verb, door = Game.interaction(sim.world, host, sim.players)
    assert(verb == "open" and sim:action(host, "use"))
    assert(snapshot().open[door.id])
    guest.z = door.z
    assert(not sim:action(host, "use") and snapshot().open[door.id])
    guest.z = target.origin.z - 12.22
    assert(sim:action(guest, "use") and not snapshot().open[door.id])
end

-- Test the real terrain with a fresh index for each plot and keep all arrival points clear.
for i, lot in ipairs(Atlas.plots) do
    local objects = project.build({}, project.objects.library)
    local origin = {x = lot.x + 19, z = lot.z + 14, yaw = -33.3 * i}
    pub(objects, origin)
    local world = World.new(Game.layout.withObjects(objects))
    assert(not world:blocked(lot.x, lot.z, Game.radius), lot.id)
    visit(world, origin)
end
assert(not project.doc.dirty and #project.doc.rows == 0)
print(("PASS Kuttermond: %d models, Westhafen and %d temporary island layouts"):format(count, #Atlas.plots))
