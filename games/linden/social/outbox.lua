-- Posts on their way into the database. Nobody sees one before the database has it, and its author hears about a failure
-- while the draft is still there. Without a database every post goes through at once.
local Outbox = {patience = 5 * 60}
Outbox.__index = Outbox

-- `undo` is the statement that removes the rows of a post by its id.
function Outbox.new(sim, database, undo)
    return setmetatable({sim = sim, database = database, undo = undo, pending = {}}, Outbox)
end

-- `done(stored)` hears the outcome once. Returns the reason if there is no point in waiting. An answer that comes too late
-- may find another post under the same id.
function Outbox:send(id, done, sql, ...)
    if not self.database then return done(true) end
    if self.database.failed then return "storage" end
    local post = {done = done, tick = self.sim.tick}
    self.pending[id] = post
    self.database:confirm(function(stored)
        if self.pending[id] ~= post then return end
        self.pending[id] = nil
        done(stored)
    end, sql, ...)
end

-- Give up on what the database does not confirm. It may still store it later, then the next statement removes it again.
function Outbox:update()
    for id, post in pairs(self.pending) do
        if self.sim.tick - post.tick >= Outbox.patience then
            self.pending[id] = nil
            self.database:write(self.undo, id)
            post.done(false)
        end
    end
end

return Outbox
