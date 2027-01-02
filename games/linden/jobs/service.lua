-- The job app on the server. The server team manages everything, a leader the people below the own rank, and every
-- member sees the own jobs. The requests lie in the parts below. Each gets who asks:
--   player, role ("admin", "leader" or "member"), by (the names for the log)
-- The role only opens the app. Which job somebody leads is a question of the rank there, see Shift.rank.
local Lineage = require("games.linden.character.lineage")
local Rights = require("games.linden.jobs.rights")
local Roster = require("games.linden.jobs.roster")
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local Jobs = {pause = 180}
Jobs.__index = Jobs

local requests, changes = {}, {}
for _, name in ipairs({"people", "editing", "estate", "company", "funds"}) do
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
    if Shift.find(player, function(rank) return rank:may("lead") end) then return "leader" end
    return player.rank and "member" or nil
end

-- The account of a job that runs as a business. Only the island has accounts.
function Jobs:business(job)
    local exchange = self.world.exchange
    return exchange and exchange.companies:of(job)
end

-- Whether somebody may look into one of these businesses.
local function concerned(self, player, changed)
    for id in pairs(changed) do
        if player.jobs == "admin" or Shift.rank(player, self.jobs.list[id]) then return true end
    end
    return false
end

-- After a booking everybody with a tablet in hand who may look into the business asks again for what is on screen. A busy
-- counter books several times a second, so the changes of `pause` ticks go together, and one message tells of them all.
local function refresh(self)
    if self.sim.tick < (self.fresh or 0) then return end
    self.fresh = self.sim.tick + Jobs.pause
    local changed = self.world.exchange and self.world.exchange.companies:changed() or {}
    for _, player in pairs(self.sim.players) do
        if player.device == 2 and concerned(self, player, changed) then self.send(player.id, "jobs stale") end
    end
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
    refresh(self)
end

local function describe(self, player, rank)
    local job = rank.job
    return Wire.row(rank.id, job.id, job.base, rank.pay, rank.grade, Shift.works(player, job) and 1 or 0, Rights.write(rank.rights),
        self:business(job) and 1 or 0, job.name, rank.title)
end

-- The own jobs for phone, tablet and doors. The first one counts for everything on duty. With the number of a job in
-- `news` its owner also gets a notice about it. Only this player ever learns about all of them.
function Jobs:tell(player, news)
    local rows = {"job " .. Wire.row(news or 0, table.concat(self.world.locks:of(player), ","))}
    Shift.find(player, function(rank) rows[#rows + 1] = describe(self, player, rank) end)
    self.send(player.id, table.concat(rows, "\n"))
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
        if self.roster:rank(Roster.figure(player), job) then sync(self, player) end
    end
end

-- After a change to one job of a figure. It learns about that at once if it is here.
local function inform(self, figure, job)
    local player = self:online()[figure]
    if player then sync(self, player, job.id) end
end

-- Give a figure a rank in a job. All its other jobs stay.
function Jobs:assign(figure, rank, name, by)
    self.roster:assign(figure, rank, name, by)
    inform(self, figure, rank.job)
end

-- End one job of a figure.
function Jobs:dismiss(figure, job, name, by)
    self.roster:dismiss(figure, job, name, by)
    inform(self, figure, job)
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
        reason = handler(self, {player = player, role = who,
                                by = {name = player.characterName or player.name, account = player.account}}, detail)
    end
    if reason then self.send(player.id, "jobs refused " .. reason)
    elseif changes[verb] then self.send(player.id, "jobs done") end
end

-- Whoever starts over with a new figure leaves the jobs of the old one. Leaders read its name in the log, so this happens
-- while the directory still knows it.
function Jobs:retire(player)
    local figure = Lineage.replaced(player)
    if not figure then return end
    local entry = self.directory.figures[figure]
    for _, rank in ipairs(self.roster:ranks(figure)) do
        self.roster:dismiss(figure, rank.job, entry and entry.name or Roster.unnamed,
            {name = "Neuanfang der Figur", account = player.account})
    end
end

return Jobs
