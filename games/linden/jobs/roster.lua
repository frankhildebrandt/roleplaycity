-- Which figure has which rank. A figure has one job at most. The database keeps it.
local Ranks = require("games.linden.duty.ranks")
local Roster = {}
Roster.__index = Roster
local first = {polizei = 0, klinik = 5, werkstatt = 10}

-- A character reset changes the suffix. Old assignments cannot follow the previous identity.
function Roster.figure(player)
    return player.name .. (player.resetUsed and ":1" or ":0")
end

-- Accept only plain data from the operator, never executable configuration.
local function parse(text)
    local list = {}
    for line in text:gmatch("[^\n]+") do
        line = line:gsub("#.*", "")
        if line:find("%S") then
            local account, group, grade = line:match("^%s*([%w_%-]+:[01])%s+(%a+)%s+([1-5])%s*$")
            if not account or #account > 18 or not first[group] or list[account] then return end
            list[account] = first[group] + tonumber(grade)
        end
    end
    return list
end

-- Read one bounded file. A missing or ambiguous one never grants a rank.
local function import(path)
    local file = path and io.open(path, "rb")
    if not file then return {} end
    local data, err = file:read(256 * 1024 + 1)
    file:close()
    local list = not err and #(data or "") <= 256 * 1024 and parse(data or "")
    if not list then io.stderr:write("Invalid duty roster. Nobody was assigned from it.\n") end
    return list or {}
end

-- The file only fills an empty roster, with the ranks of a new server. Without a database it does so at every start.
function Roster.new(jobs, path)
    local self = setmetatable({jobs = jobs, list = {}, shifts = {}}, Roster)
    for figure, id in pairs(import(path)) do self.list[figure] = jobs.ranks[id] end
    return self
end

local function keep(self, figure, rank)
    if not rank then return self.jobs:write("DELETE FROM job_members WHERE figure = $1", figure) end
    self.jobs:write([[INSERT INTO job_members (figure, rank, shift_desk) VALUES ($1, $2, $3)
        ON CONFLICT (figure) DO UPDATE SET rank = excluded.rank, shift_desk = excluded.shift_desk]],
        figure, rank.id, self.shifts[figure] or 0)
end

-- From here on the database decides. `adopt` follows once everything else was read, because it already writes.
function Roster:load(database)
    self.imported, self.list, self.shifts = self.list, {}, {}
    self.jobs:load(database)
    for _, row in ipairs(database:read("SELECT figure, rank, shift_desk FROM job_members")) do
        self.list[row[1]] = self.jobs.ranks[tonumber(row[2])]
        if tonumber(row[3]) > 0 then self.shifts[row[1]] = tonumber(row[3]) end
    end
end

-- As long as nothing was ever changed in the database, it takes over the people of the file.
function Roster:adopt()
    local people = self.jobs.register.serial == 0 and self.imported or {}
    self.imported = nil
    for figure, rank in pairs(people) do
        self:assign(figure, self.jobs.ranks[rank.id], figure:match("^[^:]+"), {name = "fraktionen.txt", account = "-"})
    end
end

local function continues(rank, desk)
    return rank and rank:may("duty") and rank:desk() == desk
end

-- Store plain-clothes shifts with the membership. Their shared outfit cannot identify a station.
function Roster:shift(figure, desk)
    if self.shifts[figure] == desk then return end
    self.shifts[figure] = desk
    self.jobs:write("UPDATE job_members SET shift_desk = $2 WHERE figure = $1", figure, desk or 0)
end

-- A station or rights change also ends the shifts of absent members.
function Roster:renew(job)
    for figure, desk in pairs(self.shifts) do
        local rank = self.list[figure]
        if rank.job == job and not continues(rank, desk) then self:shift(figure, nil) end
    end
end

-- Give a figure a rank, or none. `by` names who decided. Leaving a job and joining another one are two entries.
function Roster:assign(figure, rank, person, by)
    local before = self.list[figure]
    if before == rank then return end
    self.list[figure] = rank
    if not continues(rank, self.shifts[figure]) then self.shifts[figure] = nil end
    keep(self, figure, rank)
    local old, new = before and before.job, rank and rank.job
    if old and old ~= new then self.jobs:note(by, old, {figure = figure, subject = person, before = before.title}) end
    if new then
        self.jobs:note(by, new, {figure = figure, subject = person, before = old == new and before.title or nil, after = rank.title})
    end
end

function Roster:rank(player)
    return self.list[Roster.figure(player)]
end

function Roster:members(job)
    local list = {}
    for figure, rank in pairs(self.list) do if rank.job == job then list[figure] = rank end end
    return list
end

-- Bring a player in line with the job. The duty only goes on in the same station and while the rank allows it.
function Roster:check(player)
    local figure, state = Roster.figure(player), player.state
    local rank = self.list[figure]
    player.rank = rank
    local desk = self.shifts[figure] or Ranks.department(Ranks.uniform(state.duty))
    if continues(rank, desk) then
        state.duty = rank:dress()
        if self.shifts[figure] then state.vest = nil end
    else
        state.duty, state.vest = nil, nil
        self:shift(figure, nil)
    end
end

return Roster
