-- Splits the time of a frame into the steps that make a new figure visible. Every step counts without the steps inside it.
local Steps = {clock = "CPU-Zeit des Hauptfadens"}
local loader = package.loadlib(os.getenv("RPC_LUAJIT") or "/opt/homebrew/lib/libluajit-5.1.dylib", "luaopen_ffi")
local cpu
if loader then
    loader()
    local ffi = require("ffi")
    ffi.cdef("unsigned long long clock_gettime_nsec_np(int);")
    cpu = function() return tonumber(ffi.C.clock_gettime_nsec_np(16)) / 1e9 end
else
    Steps.clock, cpu = "Uhrzeit", clock.now
end

local open, frame = {}, {}

local function close(name, start, before, ...)
    local took = cpu() - start
    frame[name] = (frame[name] or 0) + (took - open[#open]) * 1000
    open[#open] = nil
    if #open > 0 then open[#open] = open[#open] + took end
    return ...
end

local function measured(name, run)
    return function(...)
        open[#open + 1] = 0
        return close(name, cpu(), nil, run(...))
    end
end

local function wrap(owner, key, name) owner[key] = measured(name, owner[key]) end

-- Overwriting a bound function frees what it points to. A proxy around the class and its objects leaves it alone.
local function class(name, statics, methods)
    local bound, proxy, sample = _G[name], {}, nil
    for key, title in pairs(statics) do proxy[key] = measured(title, bound[key]) end
    local new, wrapped = proxy.new, {}
    proxy.new = function(...)
        local object = new(...)
        if not sample then
            sample = object
            for key, title in pairs(methods) do wrapped[key] = measured(title, object[key]) end
            local meta = debug.getmetatable(object)
            local index = meta.__index
            meta.__index = function(self, key) return wrapped[key] or (type(index) == "table" and index[key] or index(self, key)) end
        end
        return object
    end
    _G[name] = setmetatable(proxy, {__index = bound})
end

class("Rig", {new = "glb laden"}, {part = "Netz", sew = "Netz", lay = "Netz", start = "Netz starten", startSewing = "Netz starten",
                                    field = "Kopfform"})
class("Surface", {new = "Textur", lined = "Futter"}, {patterns = "Stoffmuster"})
_G.growHair = measured("Körperhaar", growHair)
_G.collectgarbage = measured("gc", collectgarbage)
local Avatar = require("games.linden.avatar")
for _, key in ipairs({"prepare", "canShow", "trim", "release"}) do
    if Avatar[key] then wrap(Avatar, key, "Avatar." .. key) end
end
wrap(Avatar, "animate", "Avatar.animate")
wrap(Avatar, "draw", "Avatar.draw")
for _, key in ipairs({"finish", "step"}) do wrap(require("games.linden.character.fitting"), key, "Garderobe") end
wrap(require("games.linden.character.motion"), "new", "Motion.new")
wrap(require("games.linden.character.motion"), "apply", "Motion.apply")
wrap(require("games.linden.gear.appearance"), "wear", "Taschen zeichnen")

local started, startedCpu
function Steps.begin()
    frame, started, startedCpu = {}, clock.now(), cpu()
end

function Steps.finish()
    return {wall = (clock.now() - started) * 1000, cpu = (cpu() - startedCpu) * 1000, steps = frame}
end

function Steps.list(steps)
    local names, text = {}, {}
    for name, time in pairs(steps) do if time >= 0.05 then names[#names + 1] = name end end
    table.sort(names, function(a, b) return steps[a] > steps[b] end)
    for i, name in ipairs(names) do text[i] = ("%s %.1f"):format(name, steps[name]) end
    return table.concat(text, ", ")
end

return Steps
