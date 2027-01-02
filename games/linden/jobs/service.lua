-- The job app on the server. The server team manages everything, a leader the people below the own rank, and every
-- member sees the own job. The requests lie in the parts below. Each gets who asks:
--   player, role ("admin", "leader" or "member"), rank (the own one, if any), by (the names for the log)
local Lineage = require("games.linden.character.lineage")
local Rights = require("games.linden.jobs.rights")
local Roster = require("games.linden.jobs.roster")
local Wire = require("games.linden.records.wire")
local Jobs = {}
Jobs.__index = Jobs

local requests, changes = {}, {}
for _, name in ipairs({"people", "editing", "estate"}) do
    local part = require("games.linden.jobs." .. name)
    for verb, handler in pairs(part.requests) do requests[verb] = handler end
    for verb, handler in pairs(part.changes) do changes[verb] = handler end
end

function Jobs.new(sim, send, directory)
    return setmetatable({sim = sim, send = send, directory = directory, world = sim.world, jobs = sim.world.jobs,
                         roster = sim.world.roster}, Jobs)
end

-- A server without a gateway knows no roles and lets everybody.
local function role(self, player)
    if player.admin or self.sim.open then return "admin" end
    return player.rank and (player.rank:may("lead") and "leader" or "member") or nil
end

-- Tell a tablet when its owner gains or loses the app, and unlock what nobody is left to unlock.
function Jobs:update()
    for _, player in pairs(self.sim.players) do
        local state = player.phone and role(self, player) or nil
        if player.jobs ~= state then
            player.jobs = state
            self.send(player.id, "jobs role " .. (state or "-"))
        end
    end
    self.world.locks:release(self.sim.players)
end

-- The own job for phone, tablet and doors. With `news` its owner also gets a notice.
function Jobs:tell(player, news)
    local rank = player.rank
    if not rank then return self.send(player.id, "job " .. (news and 1 or 0)) end
    local job = rank.job
    self.send(player.id, "job " .. Wire.row(news and 1 or 0, rank.id, job.id, job.base, rank.pay, rank.grade,
        Rights.write(rank.rights), job.name, rank.title, table.concat(self.world.locks:of(rank), ",")))
end

-- Reconcile a connected member after either an assignment or a change to the rank itself.
local function sync(self, player, news)
    self.roster:check(player)
    self.world.pool:check(player)
    self:tell(player, news)
end

-- Bring everybody of a job in line after a change to it.
function Jobs:renew(job)
    self.roster:renew(job)
    for _, player in pairs(self.sim.players) do
        if player.rank and player.rank.job == job then sync(self, player) end
    end
end

-- Give a figure another rank, or none, and tell it if it is here.
function Jobs:assign(figure, rank, name, by)
    self.roster:assign(figure, rank, name, by)
    local player = self:online()[figure]
    if player then sync(self, player, true) end
end

function Jobs:online()
    local list = {}
    for _, player in pairs(self.sim.players) do list[Roster.figure(player)] = player end
    return list
end

-- The rows that fit, below their number and what else the page needs.
function Jobs:answer(player, place, rows, ...)
    self.send(player.id, "jobs answer " .. place .. "\n" .. Wire.row(#rows, ...) .. "\n" .. table.concat(Wire.fit(rows), "\n"))
end

-- Ask for the role again with every request, since it can end between two of them. A handler returns the reason if it
-- refuses.
function Jobs:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    local handler, who = requests[verb] or changes[verb], role(self, player)
    if not handler then return end
    local reason = "rights"
    if who then
        reason = handler(self, {player = player, role = who, rank = player.rank,
                                by = {name = player.characterName or player.name, account = player.name}}, detail)
    end
    if reason then self.send(player.id, "jobs refused " .. reason)
    elseif changes[verb] then self.send(player.id, "jobs done") end
end

-- Whoever starts over with a new figure leaves the job of the old one.
function Jobs:retire(player)
    self.roster:assign(Lineage.replaced(player), nil, player.name, {name = "Neuanfang der Figur", account = player.name})
end

return Jobs
