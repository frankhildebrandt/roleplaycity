local Lab = require("games.linden.labor")
local Selection = require("games.linden.labor.selection")
local Bridge = require("games.linden.packages.bridge")
local Game = require("games.linden")
local World = require("engine.world")
local packs = require("engine.packages.client").new(Game.packages)
local world = World.new(Game.layout)
local me = {x=1303, z=-2401, yaw=0, state={}}
local a = {x=1303, z=-2404, yaw=0, lift=0}
local root = "packages/lotse"
local lab = Lab.new()
local path = root .. "/labor.lua"
local idle = {yaw=0}
assert(world.objects.library.baudi_hof_poller)
assert(not world:blocked(a.x, a.z, 0.32))
assert(lab:reload(path, "lotse", a, world, me))
assert(lab.frame.prompt and #lab.frame.items == 3 and #lab.frame.boxes == 3)
assert(not world:blocked(a.x, a.z, 0.32), "online probe must be cosmetic")
world.labor = lab.frame
assert(world:blocked(a.x, a.z, 0.32), "local collision missing")
assert(lab:step(world, me, 0.5, "use"))
local height = lab.program.state.height
assert(lab.program.state.open and height > 0 and height < 1)
assert(lab:reload(path, "lotse", a, world, me))
assert(lab.program.state.height == height and lab.program.state.open)
local temp = os.tmpname()
local function edit(code)
    local f = assert(io.open(temp, "wb"))
    assert(f:write(code) and f:close())
    return lab:reload(temp, "lotse", a, world, me)
end
local before, program = lab.frame, lab.program
for _, bad in ipairs({"syntax error", "return 7", "while true do end", "return function() while true do end end",
        "return function(w,s) s.open=false error('kaputt') end", "return function(w,s) s.bad=w end",
        "return function(w) w.prop('a','bank',{x=0/0}) end", "return function() print('leak') end",
        "return function(w) w.prop('a','unbekannt') end", string.dump(function() return true end)}) do
    local ok, err = edit(bad)
    assert(not ok and type(err) == "string" and lab.frame == before and lab.program == program)
    assert(lab.program.state.open and not lab.failure)
end
assert(lab:step(world, me, 1))
world.labor = lab.frame
assert(not world:blocked(a.x,a.z,0.32), "open posts must clear the passage")
assert(edit([[return function(w,s)
    assert(io==nil and os==nil and package==nil and debug==nil and require==nil and jit==nil)
    if w.event=="alarm" then s.open=false error("alarm") end
    w.prop("r","bank",{x=2,yaw=45})
end]]))
local old = lab.frame
assert(not lab:step(world, me, 0, "alarm") and lab.frame==old and lab.program.state.open and lab.failure)
local ref = assert(Selection.list(world, me, 12):match("%d+@bank@[^\n]+"))
assert(edit(('return function(w) w.replace(%q, nil, {lift=0.1}) end'):format(ref)))
local source = assert(Selection.find(world, ref, a))
assert(lab.frame.hidden[source] and math.abs(lab.frame.items[1].y-source.y-0.1) < 1e-5)
assert(not edit(('return function(w) w.hide(%q) end'):format(ref.."1")))
assert(os.remove(temp))
world.labor = nil
assert(not Bridge.run(packs, world, me, idle, "lab load lotse file 0", root))
assert(Bridge.enable(packs))
assert(not Bridge.run(packs, world, me, idle, "lab load lotse file 0", root))
Bridge.toggleLab(packs)
assert(packs.labor and Bridge.run(packs, world, me, idle, "lab load lotse file 0", root))
assert(not packs:stage("drop\nlotse") and not packs:canPublish())
assert(not Bridge.run(packs, world, me, idle, "lab save lotse", root))
packs.labor:visible(me)
assert(Bridge.run(packs, world, me, idle, "lab save lotse", root):match("^1303%.000"))
assert(Bridge.run(packs, world, me, idle, "lab event storm on"):match("storm=true"))
assert(packs.labor.frame.weather[2] == 0.85 and not world.labor)
Bridge.disable(packs)
assert(not packs.bridge and not packs.labor and not world.labor)

-- A disconnected session must not capture a frame from the next connection.
local Session = require("engine.client.session")
assert(Bridge.enable(packs))
Bridge.toggleLab(packs)
assert(Bridge.run(packs, world, me, idle, "lab load lotse file 0", root))
local snapshot = packs.labor
packs.bridge.capture = function() error("stale frame") end
Session.close({packages=packs, host={disconnect=function() end}}, "Test")
packs:capture()
assert(not snapshot.frame and not packs.labor and not packs.bridge)
print("PASS Lua-Labor · 3 Poller, Passage, Zustand, fehlerhafte Quellen, Auswahl, lokale Freigabe")
require("tests.labor_figure")
