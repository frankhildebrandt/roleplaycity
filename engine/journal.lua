-- Hands reports for the team to the gateway, one after the other and without ever waiting. While nobody takes them, a
-- limited number stays here. What does not fit is counted and reported as missing later.
local Journal = {most = 500, patience = 25, pause = 5}
Journal.__index = Journal

local escapes = {['"'] = '\\"', ["\\"] = "\\\\", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t"}

local function quote(text)
    return '"' .. text:gsub('[%c"\\]', function(c) return escapes[c] or ("\\u%04x"):format(c:byte()) end) .. '"'
end

-- JSON for plain data. A list has a first entry, and everything empty is left out.
local function encode(value)
    if type(value) == "string" then return quote(value) end
    if type(value) == "number" then
        assert(value == value and math.abs(value) < 1e15, "Invalid number in a report")
        return value % 1 == 0 and ("%.0f"):format(value) or ("%.3f"):format(value)
    end
    if type(value) ~= "table" then return tostring(value) end
    local parts = {}
    if value[1] ~= nil then
        for i, entry in ipairs(value) do parts[i] = encode(entry) end
        return "[" .. table.concat(parts, ",") .. "]"
    end
    for name, entry in pairs(value) do
        if type(entry) ~= "table" or next(entry) ~= nil then parts[#parts + 1] = quote(name) .. ":" .. encode(entry) end
    end
    return "{" .. table.concat(parts, ",") .. "}"
end

Journal.encode = encode

function Journal.new(pipe)
    return setmetatable({pipe = pipe, queue = {}, missing = {}, rest = 0}, Journal)
end

local function lose(self, kind, count)
    self.missing[kind] = (self.missing[kind] or 0) + count
end

function Journal:post(event)
    if not self.pipe then return end
    event.at = event.at or math.floor(clock.unix())
    if #self.queue >= Journal.most then lose(self, table.remove(self.queue, 1).kind, 1) end
    self.queue[#self.queue + 1] = {kind = event.kind, text = encode(event)}
end

-- The losses come first. They count again if this report does not get through either.
local function following(self)
    local kind, count = next(self.missing)
    if not kind then return table.remove(self.queue, 1) end
    self.missing[kind] = nil
    return {lost = kind, count = count,
            text = encode({kind = "lost", of = kind, count = count, at = math.floor(clock.unix())})}
end

local function again(self, report)
    if report.lost then return lose(self, report.lost, report.count) end
    table.insert(self.queue, 1, report)
end

local function settle(self, now, status)
    local report = self.sending
    self.pipe:reset()
    self.sending = nil
    if status == "ok" then return end
    if status == "invalid" then
        if report.kind then lose(self, report.kind, 1) end
        return
    end
    again(self, report)
    self.rest = now + Journal.pause
end

function Journal:update(now)
    if not self.pipe then return end
    if not self.sending then
        if now < self.rest or not (self.queue[1] or next(self.missing)) then return end
        local report = following(self)
        if not self.pipe:begin(report.text) then
            again(self, report)
            self.rest = now + Journal.pause
            return
        end
        self.sending, self.expires = report, now + Journal.patience
    end
    local status = now >= self.expires and "offline" or self.pipe:poll()
    if status ~= "" then settle(self, now, status) end
end

-- The last reports of a server that ends. It waits a moment for them and not longer.
function Journal:flush(seconds)
    if not self.pipe then return end
    local limit = clock.now() + seconds
    while (self.sending or self.queue[1]) and clock.now() < limit and clock.now() >= self.rest do
        self:update(clock.now())
        clock.sleep(1)
    end
end

return Journal
