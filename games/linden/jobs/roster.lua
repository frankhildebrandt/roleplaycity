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
    local self = setmetatable({jobs = jobs, list = {}}, Roster)
    for figure, id in pairs(import(path)) do self.list[figure] = jobs.ranks[id] end
    return self
end

local function keep(self, figure, rank)
    if not rank then return self.jobs:write("DELETE FROM job_members WHERE figure = $1", figure) end
    self.jobs:write([[INSERT INTO job_members (figure, rank) VALUES ($1, $2)
        ON CONFLICT (figure) DO UPDATE SET rank = excluded.rank]], figure, rank.id)
end

-- From here on the database decides. `adopt` follows once everything else was read, because it already writes.
function Roster:load(database)
    self.imported, self.list = self.list, {}
    self.jobs:load(database)
    for _, row in ipairs(database:read("SELECT figure, rank FROM job_members")) do
        self.list[row[1]] = self.jobs.ranks[tonumber(row[2])]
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

-- Give a figure a rank, or none. `by` names who decided. Leaving a job and joining another one are two entries.
function Roster:assign(figure, rank, person, by)
    local before = self.list[figure]
    if before == rank then return end
    self.list[figure] = rank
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
    local rank, state = self:rank(player), player.state
    player.rank = rank
    if not state.duty then return end
    local dress = rank and rank:may("duty") and rank:dress()
    if not dress or Ranks.department(dress) ~= Ranks.department(state.duty) then state.duty, state.vest = nil, nil
    else state.duty = dress end
end

return Roster
