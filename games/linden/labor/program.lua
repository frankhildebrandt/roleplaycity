local Local = require("engine.packages.local_source")
local Frame = require("games.linden.labor.frame")
local Wind = require("games.linden.environment.wind")
local Program = {}

local function environment()
    local numbers = {}
    for _, name in ipairs({"abs", "acos", "asin", "atan", "atan2", "ceil", "cos", "deg", "exp", "floor",
                           "log", "max", "min", "pi", "rad", "sin", "sqrt", "tan"}) do
        numbers[name] = math[name]
    end
    return {math=numbers, assert=assert, error=error, ipairs=ipairs, pairs=pairs, tonumber=tonumber,
            tostring=tostring, type=type, format=string.format}
end

-- Keep only named scalar state across reloads. A failed trial must not mutate the last good state.
local function copy(input)
    local result, count = {}, 0
    for k, v in pairs(input or {}) do
        count = count+1
        assert(count <= 96 and type(k) == "string" and #k <= 48 and k:match("^[%w_]+$"), "Zustandsvariable prüfen")
        assert(type(v) == "boolean" or type(v) == "number" and math.abs(v) <= 1e15
            or type(v) == "string" and #v <= 256, "Zustand nur als Zahl, Text oder Wahrheitswert speichern")
        result[k] = v
    end
    return result
end

function Program.open(path, id, anchor, previous)
    local tick, source = Local.read(path, environment())
    assert(type(tick) == "function", "labor.lua muss eine Funktion zurückgeben")
    return {id=id, anchor=anchor, tick=tick, source=source, elapsed=previous and previous.elapsed or 0,
            state=copy(previous and previous.state)}
end

function Program.evaluate(program, world, me, models, step, event, value)
    local state, env = copy(program.state), world.environment or {}
    local frame = Frame.new(world, program.anchor, models)
    local elapsed = program.elapsed + step
    local weather = env.weather or {0,0,0,0}
    local context = {dt=step, time=elapsed, hour=(env.stamp or 0)/3600%24, event=event, value=value,
                     clouds=weather[1], rain=weather[2], fog=weather[3], wet=weather[4],
                     wind=Wind.speed(me.x, me.z, env.seconds or elapsed, weather)}
    program.tick(frame:api(me, context), state)
    program.state, program.elapsed, frame.sealed = copy(state), elapsed, true
    return frame
end

return Program
