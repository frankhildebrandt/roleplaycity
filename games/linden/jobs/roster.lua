-- Which ranks a figure has. It may belong to several jobs, with one rank in each, but only works in one of them at a time.
-- `list` holds the first job and `extras` all others by their number. The database keeps them apart for the previous server,
-- which only knows the first one. In the game nothing tells them apart.
local Lineage = require("games.linden.character.lineage")
local Listing = require("games.linden.jobs.listing")
local Posts = require("games.linden.jobs.posts")
local KCPD = require("games.linden.duty.kcpd")
local Ranks = require("games.linden.duty.ranks")
local Roster = {figure = Lineage.figure, unnamed = "Figur ohne Namen"}
Roster.__index = Roster

-- The file only fills an empty roster, with the ranks of a new server. Without a database it does so at every start.
function Roster.new(jobs, path)
    local self = setmetatable({jobs = jobs, list = {}, extras = {}, shifts = {}}, Roster)
    for figure, id in pairs(Listing(path)) do self.list[figure] = jobs.ranks[id] end
    return self
end

-- From here on the database decides. `adopt` follows once everything else was read, because it already writes.
function Roster:load(database)
    self.imported = self.list
    self.jobs:load(database)
    self.list, self.extras, self.shifts = Posts.read(database, self.jobs.ranks)
end

-- As long as nothing was ever changed in the database, it takes over the people of the file.
function Roster:adopt()
    local people = self.jobs.register.serial == 0 and self.imported or {}
    self.imported = nil
    for figure, rank in pairs(people) do
        self:assign(figure, self.jobs.ranks[rank.id], Roster.unnamed, {name = "fraktionen.txt", account = "-"})
    end
end

-- All ranks of a figure.
function Roster:ranks(figure)
    local ranks = {}
    for _, rank in pairs(self.extras[figure] or {}) do ranks[#ranks + 1] = rank end
    table.sort(ranks, function(a, b) return a.job.id < b.job.id end)
    if self.list[figure] then table.insert(ranks, 1, self.list[figure]) end
    return ranks
end

-- The rank of a figure in one job, if it belongs to it.
function Roster:rank(figure, job)
    local first, extras = self.list[figure], self.extras[figure]
    return first and first.job == job and first or extras and extras[job.id] or nil
end

function Roster:members(job)
    local list = {}
    for figure, rank in pairs(self.list) do if rank.job == job then list[figure] = rank end end
    for figure, extras in pairs(self.extras) do list[figure] = list[figure] or extras[job.id] end
    return list
end

local function continues(rank, desk)
    return rank:may("duty") and rank:desk() == desk
end

-- The desk that the database keeps with a job. The profile remembers a uniform, which is enough for the first job.
local function desk(self, figure, rank)
    local shift = self.shifts[figure]
    if not shift or shift.job ~= rank.job.id or self.list[figure] == rank and rank:dress() ~= Ranks.plain then return 0 end
    return shift.desk
end

local function keep(self, figure, rank)
    Posts[self.list[figure] == rank and "first" or "extra"](self.jobs, figure, rank, desk(self, figure, rank))
end

-- Store in which job somebody begins a shift, or that the shift is over. Plain clothes cannot tell it by themselves.
function Roster:shift(figure, rank)
    local before = self.shifts[figure]
    if rank and before and before.job == rank.job.id and before.desk == rank:desk() or not rank and not before then return end
    self.shifts[figure] = rank and {job = rank.job.id, desk = rank:desk()} or nil
    for _, other in ipairs(self:ranks(figure)) do
        if other == rank or before and before.job == other.job.id then keep(self, figure, other) end
    end
end

-- A station or rights change also ends the shifts of absent members.
function Roster:renew(job)
    for figure, shift in pairs(self.shifts) do
        if shift.job == job.id and not continues(self:rank(figure, job), shift.desk) then self:shift(figure, nil) end
    end
end

-- Give a figure a rank in a job. It keeps its other jobs. `by` names who decided.
function Roster:assign(figure, rank, person, by)
    local job = rank.job
    local before, first, shift = self:rank(figure, job), self.list[figure], self.shifts[figure]
    if before == rank then return end
    if not first or first.job == job then self.list[figure] = rank
    else
        self.extras[figure] = self.extras[figure] or {}
        self.extras[figure][job.id] = rank
    end
    if shift and shift.job == job.id and not continues(rank, shift.desk) then self.shifts[figure] = nil end
    keep(self, figure, rank)
    self.jobs:note(by, job, {figure = figure, subject = person, before = before and before.title, after = rank.title})
end

-- Another job takes the place of the first one. It is written there before it disappears from the others.
local function succeed(self, figure, rank)
    self.list[figure], self.extras[figure][rank.job.id] = rank, nil
    keep(self, figure, rank)
    Posts.cut(self.jobs, figure, rank.job)
end

-- End one job. All others stay.
function Roster:dismiss(figure, job, person, by)
    local rank, shift = self:rank(figure, job), self.shifts[figure]
    if not rank then return end
    if shift and shift.job == job.id then self.shifts[figure] = nil end
    if self.list[figure] ~= rank then
        self.extras[figure][job.id] = nil
        Posts.cut(self.jobs, figure, job)
    else
        local heir = self:ranks(figure)[2]
        self.list[figure] = nil
        if heir then succeed(self, figure, heir) else Posts.leave(self.jobs, figure) end
    end
    self.jobs:note(by, job, {figure = figure, subject = person, before = rank.title})
end

-- Whether a stored shift belongs to the clothes in the profile. The previous server leaves those of extra jobs behind.
local function current(self, figure, shift, state)
    local job = self.jobs.list[shift.job]
    local rank = job and self:rank(figure, job)
    return rank and Ranks.department(Ranks.uniform(rank:dress())) == Ranks.department(Ranks.uniform(state.duty))
end

-- The rank somebody goes on working with. The dead work no more. Who is already here stays in that job. A login in uniform only knows the station.
local function working(self, figure, player, ranks)
    if player.dead then return end
    local shift, state = self.shifts[figure], player.state
    if shift and not player.rank and not current(self, figure, shift, state) then shift = nil end
    local number = shift and shift.desk or Ranks.department(Ranks.uniform(state.duty))
    local job = shift and shift.job or state.duty and player.rank and player.rank.job.id
    for _, rank in ipairs(number and ranks or {}) do
        if (not job or rank.job.id == job) and continues(rank, number) then return rank end
    end
end

-- Bring a player in line with the jobs, see Shift. The duty only goes on in the same job and station and while the rank
-- allows it. The body of a dead figure keeps its clothes.
function Roster:check(player)
    local figure, state = Roster.figure(player), player.state
    local ranks = self:ranks(figure)
    local rank = working(self, figure, player, ranks)
    player.rank, player.others = rank or ranks[1], {}
    for _, other in ipairs(ranks) do if other ~= player.rank then table.insert(player.others, other) end end
    if not player.dead then state.duty = rank and rank:dress() or nil end
    if not KCPD.uniformed(state.duty) then state.vest = nil end
    self:shift(figure, rank)
end

return Roster
