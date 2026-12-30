local Clearance = require("games.linden.klint.airport.clearance")
local Frame = require("games.linden.scenery.city.frame")
local Scanner = {x=Clearance.lane, z=Clearance.detector, seconds=3.2}
local lit = false

-- The alarm is one replicated bit beside the security door, so late observers see it as well.
local function key(world)
    local gate = world.objects and world.objects.airportSecurity
    return gate and gate.alarmId
end

function Scanner.active(world)
    local id = key(world)
    return id ~= nil and world.open[id] == true
end

function Scanner.trigger(sim)
    local id = key(sim.world)
    if not id then return end
    sim.world.open[id] = true
    sim.scannerUntil = sim.tick + math.floor(Scanner.seconds/sim.dt)
end

function Scanner.expire(sim)
    if not sim.scannerUntil or sim.tick < sim.scannerUntil then return end
    sim.world.open[key(sim.world)], sim.scannerUntil = nil, nil
end

-- Flash three times a second, in step with the tone.
function Scanner.update(world)
    local seconds = world.environment and world.environment.seconds or 0
    lit = Scanner.active(world) and (seconds*3%1 < 0.62 and "flash" or "dark")
end

function Scanner.light(renderer)
    if lit == "flash" then renderer:light(Scanner.x,2.2,Scanner.z,6.5,0xff2a18,2.6,true) end
end

-- Cover the green lamps of the built-in frame on both faces.
local function lamps(color)
    local g = Geometry.new()
    local k = Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=0},0)
    for s=-1,1,2 do
        k:box(0,2.627,s*0.49,0.5,0.074,0.014,color)
        for t=-1,1,2 do k:box(t*1.14,2.163,s*0.462,0.096,0.121,0.014,color) end
    end
    g:upload()
    return g
end

function Scanner.draw(meshes,renderer,eye)
    if not lit or (eye.x-Scanner.x)^2+(eye.z-Scanner.z)^2 > 60^2 then return end
    meshes[lit] = meshes[lit] or lamps(lit == "flash" and 0x01ff2416 or 0x3a1512)
    renderer:draw(meshes[lit],Scanner.x,0,Scanner.z,0,0,0)
end

return Scanner
