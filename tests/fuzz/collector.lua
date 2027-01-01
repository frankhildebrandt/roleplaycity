-- Run many steps and keep every Lua error once, with the step that led to it.
local Collector = {shown = 1600}
Collector.__index = Collector

function Collector.new(seed)
    math.randomseed(seed)
    return setmetatable({seed = seed, calls = 0, list = {}, known = {}}, Collector)
end

-- The step is only described if it fails. Returns whether it got through.
function Collector:try(describe, action, ...)
    self.calls = self.calls + 1
    local ok, trace = xpcall(action, debug.traceback, ...)
    if ok then return true end
    local place = trace:match("^[^\n]*"):gsub("%d+ %(", "(")
    if not self.known[place] then
        self.known[place] = true
        local step = type(describe) == "function" and describe() or describe
        self.list[#self.list + 1] = step:gsub("%c", "|") .. "\n" .. trace:sub(1, Collector.shown)
    end
    return false
end

function Collector:finish()
    assert(#self.list == 0, ("%d different errors in %d calls with seed %d\n\n%s"):format(
        #self.list, self.calls, self.seed, table.concat(self.list, "\n\n")))
end

return Collector
