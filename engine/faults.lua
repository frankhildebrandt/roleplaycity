-- Keeps a log of Lua errors that the operator can read and nobody can flood, and knows who keeps causing them.
local Faults = {burst = 5, window = 60, pause = 30, longest = 600, memory = 1800}
Faults.__index = Faults

function Faults.new()
    return setmetatable({from = 0, written = 0, skipped = 0, culprits = {}}, Faults)
end

-- LuaJIT itself only names parts of the source in these messages. Any other text may quote a name, a message or a key.
local function harmless(text)
    return text:find("^attempt to ") or text:find("^bad argument #%d+ to '[%w_?]+' %(%a+ expected, got [%a ]+%)$")
        or text == "stack overflow" or text == "not enough memory"
end

-- The handler for xpcall: where an error happened, and what it says as long as that cannot be private.
function Faults.trace(message)
    local text = type(message) == "string" and message:match("^[^\n]*") or ""
    local place, reason = text:match("^([%w_./\\-]+:%d+): (.*)$")
    reason = reason or text
    local trace = debug.traceback("", 2):gsub('%[string "[^\n]-"%]', "[string]")
    return (place and place .. ": " or "") .. (harmless(reason) and reason or "message withheld") .. trace
end

function Faults.write(trace)
    io.stderr:write("Lua error: " .. trace .. "\n")
end

-- A few errors a minute reach the log in full, the others are only counted.
function Faults:report(trace, now)
    if now - self.from >= Faults.window then
        if self.skipped > 0 then io.stderr:write(("Left out %d more Lua errors\n"):format(self.skipped)) end
        self.from, self.written, self.skipped = now, 0, 0
    end
    if self.written == Faults.burst then self.skipped = self.skipped + 1 return end
    self.written = self.written + 1
    Faults.write(trace)
end

-- The first error costs only the connection. Each further one doubles the time before the same person gets back in.
function Faults:blame(name, now)
    for other, culprit in pairs(self.culprits) do
        if now - culprit.at > Faults.memory then self.culprits[other] = nil end
    end
    local culprit = self.culprits[name] or {count = 0}
    culprit.count, culprit.at = culprit.count + 1, now
    culprit.back = culprit.count > 1 and now + math.min(Faults.longest, Faults.pause * 2^(culprit.count - 2)) or now
    self.culprits[name] = culprit
end

function Faults:barred(name, now)
    local culprit = self.culprits[name]
    return culprit ~= nil and now < culprit.back
end

return Faults
