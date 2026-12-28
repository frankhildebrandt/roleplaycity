local Atlas = require("games.linden.island.atlas")
local Camera = require("games.linden.workshop.camera")
local Document = require("games.linden.workshop.document")
local Placement = require("games.linden.workshop.placement")
local Project = require("games.linden.workshop.project")
local layout = require("games.linden.layout")

local doc = Document.new({})
local bank = {id = "bank", x = 1303, z = -2406, yaw = 15}
assert(not doc.dirty and not doc:undo() and not doc:redo())
doc:change(nil, bank)
assert(doc.dirty and doc.text:find('id = "bank", x = 1303, z = %-2406, yaw = 15'))
assert(doc:undo() and not doc.dirty and doc:redo())
local chair = {id = "stuhl", x = -7.25, z = 5, yaw = 350, scale = 1.5, lift = 0.1}
doc:change(1, chair)
assert(loadstring(doc.text)()[1].lift == 0.1)
assert(doc:undo() and doc.rows[1] == bank)
doc:change(1, nil)
assert(not doc.dirty and not doc:redo())

local project = Project.load(layout)
project.doc = Document.new({})
local world = project:rebuild()
assert(#project.items >= 5 and not world:blocked(bank.x, bank.z, 0.35))
local function check(id, x, z, skip)
    local item = project.origin:preview(id, {x = x, z = z, yaw = 15})
    return Placement.check(world, item, skip)
end
assert(not check("bank", bank.x, bank.z))
assert(check("bank", 0, 6) and check("bank", 1700, -2350))
assert(check("bank", 1303, -2386) and check("bank", 1298, -2405))
assert(not check("seehaus", Atlas.targets.B04.x + 19, Atlas.targets.B04.z + 14))

project.doc:change(nil, bank)
world = project:rebuild()
local item = project.objects.editable[1]
assert(world:blocked(bank.x, bank.z, 0.35))
assert(check("bank", bank.x, bank.z) and not check("bank", bank.x, bank.z, item))
assert(Placement.pick(project.objects, {x = bank.x, y = 8, z = bank.z}, {x = 0, y = -1, z = 0}) == item)

-- A rebuilt plan can edit its own bench while the same model stays fixed in the courtyards.
local benches = 0
for _, seat in ipairs(project.objects.all) do
    if seat.shape == item.shape and seat.fixed then
        assert(not seat.index and world:blocked(seat.x, seat.z, 0.35))
        assert(not Placement.pick(project.objects, {x = seat.x, y = 8, z = seat.z}, {x = 0, y = -1, z = 0}))
        benches = benches + 1
    end
end
assert(benches >= 4 and not item.fixed)

local old = window.size
window.size = function() return 1320, 820 end
local camera = Camera.new(58)
for _, target in ipairs(Atlas.plots) do
    camera:travel(target)
    camera.yaw = 2.45
    camera:place(world, 978)
    local x, z = camera:ground(world, camera:ray(489, 410))
    assert(math.abs(x - target.x) + math.abs(z - target.z) < 0.01)
end
window.size = old
