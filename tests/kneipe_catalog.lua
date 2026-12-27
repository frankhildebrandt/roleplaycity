-- Native client only. Use the launcher's temporary directory for the blank workshop document.
local visit = require("tests.kneipe")
local World = require("engine.world")
local Game = require("games.linden")
local plots = require("games.linden.island.atlas").plots
local Document = require("games.linden.workshop.document")
local Project = require("games.linden.workshop.project")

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
assert(count == 37, "Incomplete pub catalogue")

-- Test the real terrain with a fresh index for each plot and keep all arrival points clear.
for i, lot in ipairs(plots) do
    local objects = project.build({}, project.objects.library)
    local origin = {x = lot.x + 19, z = lot.z + 14, yaw = -33.3 * i}
    pub(objects, origin)
    local world = World.new(Game.layout.withObjects(objects))
    assert(not world:blocked(lot.x, lot.z, Game.radius), lot.id)
    visit(world, origin)
end
assert(not project.doc.dirty and #project.doc.rows == 0)
print(("PASS Kuttermond: %d imported workshop models, %d temporary island layouts"):format(count, #plots))
