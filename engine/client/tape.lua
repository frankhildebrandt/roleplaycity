-- Holds back what the server sends while a long exposure plays the world more slowly than it runs. Nothing gets lost:
-- every packet takes effect later, in the same order and at the same distance as it arrived.
local Tape = {}
Tape.__index = Tape

function Tape.new(session)
    session.tape = setmetatable({session = session, first = 1, length = 0, start = clock.now(), entries = {},
                                 players = session.players, open = session.open, tick = session.tick}, Tape)
    return session.tape
end

local function add(self, entry)
    entry.at = clock.now() - self.start
    self.length = self.length + 1
    self.entries[self.length] = entry
end

function Tape:object(data) add(self, {data = data}) end

function Tape:snapshot(snap) add(self, {snap = snap}) end

-- Move on to this many seconds after the start. Afterwards "players", "open" and "tick" belong to that moment.
function Tape:play(seconds)
    while self.first <= self.length and self.entries[self.first].at <= seconds do
        local entry = self.entries[self.first]
        self.entries[self.first], self.first = nil, self.first + 1
        if entry.data then self.session.replication:receive(entry.data)
        else self.players, self.open, self.tick = entry.snap.players, entry.snap.open, entry.snap.tick end
    end
end

-- Return to the present.
function Tape:close()
    self:play(math.huge)
    if self.session.tape == self then self.session.tape = nil end
end

return Tape
