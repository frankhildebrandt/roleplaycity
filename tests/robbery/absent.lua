-- Whoever leaves in the middle of a robbery stays in the world for a while and can be robbed on. Nothing is lost or doubled.
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local sim, ben, ida = s.sim, s.ben, s.ida
local raids = s.raids

-- Nobody lingers without a robbery.
sim:part(s.doctor.id)
assert(not sim.players[5])
s.doctor = s.f:join(5, "Nora")
for i, player in ipairs({s.chief, s.officer, s.doctor}) do s:put(player, Scene.field.x, Scene.field.z + 200 + 8 * i) end

-- The victim leaves while somebody takes something. The robbery goes on.
s:surrender(ida)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:raid(ben, "take " .. ida.id .. " pocket haze"))
s:run(1)
sim:part(ida.id)
assert(sim.players[ida.id] == ida and ida.absent and s.police:working(ben))
s:run(2.5)
assert(Scene.total("haze", ben) == 5 and Scene.total("haze", ida) == 0)
assert(not s:step(ben, "tie " .. ida.id .. " 1", 4) and ida.state.tie == 1)

-- Coming back in another slot takes over the same things, and the tie is still there.
local back = s.f:join(9, ida.name)
assert(not sim.players[4] and sim.players[9] == back and sim.count == 5)
assert(back.state.tie == 1 and back.state.cuffs == 2 and back.number == ida.number)
assert(Scene.total("haze", back) == 0 and Scene.total("spark", back) == 3 and Scene.total("haze", ben) == 5)
assert(math.abs(back.x - ida.x) < 1 and math.abs(back.z - ida.z) < 1)
ida = back

-- After two minutes or without anybody near the figure is gone and saved. Nobody else gets its number before.
sim:part(ida.id)
s:run(60)
assert(sim.players[9] == ida)
s:run(61)
assert(not sim.players[9])
ida = s.f:join(4, ida.name)
assert(ida.state.tie == 1)
sim:part(ida.id)
s:put(ben, Scene.field.x, Scene.field.z + 90)
s:run(0.6)
assert(not sim.players[4])
ida = s.f:join(4, ida.name)
s:face(ben, ida)
sim:part(ida.id)
assert(sim.players[4] == ida)
assert(not sim:join(4, "Ria") and sim.players[4] == ida and sim.count == 5)

-- The robber loses the connection in the middle of a step. Their figure stands there and takes nothing any more.
ida = s.f:join(4, ida.name)
s:run(0.5)
s:face(ben, ida)
local spark, before = Scene.total("spark", ida), Scene.content(ben)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:raid(ben, "take " .. ida.id .. " pocket spark"))
s:run(1)
sim:part(ben.id)
assert(sim.players[ben.id] == ben and not s.police:working(ben))
s:run(3)
assert(sim.players[ben.id] == ben and not ben.state.tend)
assert(Scene.total("spark", ida) == spark and Scene.content(ben) == before)
ben = s.f:join(3, ben.name)

-- The same if the figure goes at once.
assert(not s:raid(ben, "take " .. ida.id .. " pocket spark"))
s:run(1)
sim:part(ben.id)
sim:leave(ben.id)
s:run(3)
assert(Scene.total("spark", ida) == spark)
ben = s.f:join(3, ben.name)
assert(Scene.content(ben) == before and not ben.state.tend)

-- Nobody can be called who is not connected, and a message waits for the phone to come back.
s:put(s.doctor, ben.x + 3, ben.z)
sim.service.directory:keep(s.doctor.phone, ida.number, "Ida", false)
sim:part(ida.id)
assert(sim.players[ida.id] == ida)
s.f.sent = {}
s.f:send(s.doctor, "text " .. ida.number .. " hallo")
assert(s.f.sent[#s.f.sent][2] == "post " .. ida.number .. " me text hallo")
for _, message in ipairs(s.f.sent) do assert(message[1] ~= ida.id, message[2]) end
s.f:send(s.doctor, "call " .. ida.number)
assert(s.f.sent[#s.f.sent][2]:find("offline"), s.f.sent[#s.f.sent][2])

-- Coming back and leaving again does not end the scene, and the word still works after it.
ida = s.f:join(4, ida.name)
assert(s:heard(ida, "1", "last " .. s.doctor.number):find("text hallo", 1, true))
sim:part(ida.id)
assert(sim.players[ida.id] == ida)
ida = s.f:join(4, ida.name)

-- A robber cannot hide behind the word. After the word of the victim everybody may leave at once.
s.raids:receive(ben, "stop")
assert(not raids.ledger:calms(ben.number) and raids:holds(ben))
s.raids:receive(ida, "stop")
assert(raids.ledger:calms(ida.number) and not raids:holds(ben))
sim:part(ida.id)
assert(not sim.players[ida.id])

-- A robber who loses the connection at the wheel gives it up and stands beside the car.
local car = sim.world.vehicles.list[3]
ben.x, ben.z = car.x + 1.6 * math.cos(car.yaw), car.z - 1.6 * math.sin(car.yaw)
s:put(s.doctor, ben.x + 2, ben.z)
assert(sim.world.vehicles:use(ben, sim.players) and car.driver == ben.id)
raids.robbers[ben.number] = {tick = sim.tick, victim = ida.number}
sim:part(ben.id)
assert(sim.players[ben.id] == ben and not car.driver and not ben.state.car)
s:close()
