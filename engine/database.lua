-- The game keeps its data in memory and never waits for the database. Changes queue up here and are written in order.
-- After a lost connection the outcome of the last statement is unknown and it runs again, so every statement must
-- lead to the same result when repeated.
local Database = {}
Database.__index = Database

function Database.new(link)
    return setmetatable({link = link, first = 1, last = 0, queue = {}, retry = 0}, Database)
end

-- The operator configures the connection. Its peer authentication needs no password.
function Database.configured()
    local address = os.getenv("RPC_DATABASE")
    if not address or address == "" then return end
    assert(net.database, "RPC_DATABASE needs the dedicated server on Linux or macOS")
    return Database.new(net.database(address))
end

-- Returns the job. It is `done` once the database has the change, and never if it refused the statement.
function Database:write(sql, ...)
    local values = {...}
    for i = 1, #values do values[i] = tostring(values[i]) end
    self.last = self.last + 1
    self.queue[self.last] = {sql = sql, values = values}
    return self.queue[self.last]
end

-- `heard(stored)` runs as soon as the database has accepted or refused the change. Until then its outcome is open.
function Database:confirm(heard, sql, ...)
    self:write(sql, ...).heard = heard
end

function Database:waiting()
    return self.last - self.first + 1
end

local function offline(self, now)
    if not self.failed then io.stderr:write("Database offline: " .. self.link:error() .. "\n") end
    self.failed, self.running, self.retry = true, nil, now + 1
end

local function finish(self)
    local job = self.queue[self.first]
    self.queue[self.first], self.running = nil, nil
    self.first = self.first + 1
    if job.heard then job.heard(job.done == true) end
end

-- Returns true if another statement can follow at once. A refused statement would be refused again, so it is dropped.
local function advance(self, now)
    if now < self.retry then return end
    if not self.running then
        local status = self.link:open()
        if status == "offline" then return offline(self, now) end
        if status ~= "ready" or self:waiting() == 0 then return end
        self.failed = nil
        local job = self.queue[self.first]
        self.running = self.link:send(job.sql, job.values)
        if not self.running then return offline(self, now) end
    end
    local status = self.link:poll()
    if status == "offline" then return offline(self, now) end
    if status == "pending" then return end
    if status == "refused" then io.stderr:write("Database refused a change: " .. self.link:error() .. "\n")
    else self.queue[self.first].done = true end
    finish(self)
    return true
end

function Database:update()
    local now = clock.now()
    for _ = 1, 32 do
        if not advance(self, now) then return end
    end
end

-- Only for the start and the end of a server, when nobody waits for the next tick.
function Database:flush(seconds)
    local deadline = clock.now() + seconds
    while self:waiting() > 0 and clock.now() < deadline do
        self:update()
        clock.sleep(1)
    end
    return self:waiting() == 0
end

-- Long tables arrive in many small pieces, so only give way between two looks. Waiting a millisecond each time made the
-- start ten times slower.
local function await(self, call)
    local deadline = clock.now() + 10
    while true do
        local status = call()
        if status ~= "pending" then return status end
        assert(clock.now() < deadline, "The database does not answer")
        clock.sleep(0)
    end
end

-- Read before the server opens its port. A configured database that cannot be reached must stop the start.
function Database:read(sql)
    assert(self:waiting() == 0, "Read before the first change")
    local link = self.link
    assert(await(self, function() return link:open() end) == "ready", "Database offline: " .. link:error())
    assert(link:send(sql, {}) and await(self, function() return link:poll() end) == "done", link:error())
    return link:rows()
end

-- Each step runs once and together with its mark. Published steps never change, new ones follow at the end. After a
-- rollback an older server meets a newer database, so a step may only add what the previous version can ignore.
function Database:migrate(steps)
    self:read("SET client_min_messages TO warning; CREATE TABLE IF NOT EXISTS schema_steps (step integer PRIMARY KEY)")
    local done = tonumber(self:read("SELECT coalesce(max(step), 0) FROM schema_steps")[1][1])
    for step = done + 1, #steps do
        self:read(("%s; INSERT INTO schema_steps VALUES (%d)"):format(steps[step], step))
    end
end

return Database
