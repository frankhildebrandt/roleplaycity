-- All jobs with their ranks. Everything stays in memory, and every change also goes to the database and into the log.
local Money = require("games.linden.economy.money")
local Defaults = require("games.linden.jobs.defaults")
local Rank = require("games.linden.jobs.rank")
local Register = require("games.linden.jobs.register")
local Rights = require("games.linden.jobs.rights")
local Wire = require("games.linden.records.wire")
local Catalog = {most = 200, ranks = 50, name = 32, title = 32, pay = 1000000}
Catalog.__index = Catalog

local function include(self, job)
    self.list[job.id] = job
    for _, rank in ipairs(job.ranks) do self.ranks[rank.id] = Rank.new(job, rank) end
end

function Catalog.new()
    local self = setmetatable({list = {}, ranks = {}, register = Register:new()}, Catalog)
    for _, job in ipairs(Defaults()) do
        job.revision = 0
        include(self, job)
    end
    return self
end

function Catalog:load(database)
    self.database, self.register, self.list, self.ranks = database, Register:new(database), {}, {}
    for _, row in ipairs(database:read("SELECT id, name, base FROM jobs")) do
        local id = tonumber(row[1])
        self.list[id] = {id = id, name = row[2], base = tonumber(row[3]), revision = 0, ranks = {}}
    end
    for _, row in ipairs(database:read("SELECT id, job, title, pay, grade, rights, extra, business FROM job_ranks ORDER BY job, place")) do
        local id, job = tonumber(row[1]), self.list[tonumber(row[2])]
        local rank = Rank.new(job, {id = id, title = row[3], pay = tonumber(row[4]), grade = tonumber(row[5]),
                                    rights = Rights.read(table.concat(row, ",", 6, 8), job.base) or {}})
        job.ranks[#job.ranks + 1], self.ranks[id] = rank, rank
    end
end

-- Whether the database is known to be away. Without one everything only lives in memory, and nothing is missing.
function Catalog:offline()
    return self.database ~= nil and self.database.failed == true
end

function Catalog:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

-- The stations come first, all others follow by name.
function Catalog:sorted()
    local jobs = {}
    for _, job in pairs(self.list) do jobs[#jobs + 1] = job end
    table.sort(jobs, function(a, b)
        if a.id <= 3 or b.id <= 3 then return a.id < b.id end
        return Wire.fold(a.name) < Wire.fold(b.name)
    end)
    return jobs
end

-- Who changed what in a job, by the names of that moment.
function Catalog:note(by, job, change)
    self.register:add({name = by.name, account = by.account, job = job.id, place = job.name, figure = change.figure or "",
        subject = change.subject, before = change.before or "-", after = change.after or "-"})
end

function Catalog:taken(name, except)
    for _, job in pairs(self.list) do
        if job ~= except and Wire.fold(job.name) == Wire.fold(name) then return true end
    end
    return false
end

function Catalog:full()
    local count = 0
    for _ in pairs(self.list) do count = count + 1 end
    return count >= Catalog.most
end

local function after(list)
    local last = 0
    for id in pairs(list) do last = math.max(last, id) end
    return last + 1
end

-- The number of the next job. It was never used, so neither an old entry of the log nor an old business can turn up there.
function Catalog:unused()
    local id = after(self.list)
    for _, entry in ipairs(self.register.list) do id = math.max(id, entry.job + 1) end
    while self.claimed and self.claimed(id) do id = id + 1 end
    return id
end

local function storeRank(self, rank)
    self:write([[INSERT INTO job_ranks (id, job, place, title, pay, grade, rights, extra, business)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        ON CONFLICT (id) DO UPDATE SET place = excluded.place, title = excluded.title, pay = excluded.pay,
        grade = excluded.grade, rights = excluded.rights, extra = excluded.extra, business = excluded.business]],
        rank.id, rank.job.id, rank:place(), rank.title, rank.pay, rank.grade, Rights.columns(rank.rights))
end

local function storeJob(self, job)
    self:write([[INSERT INTO jobs (id, name, base) VALUES ($1, $2, $3)
        ON CONFLICT (id) DO UPDATE SET name = excluded.name, base = excluded.base]], job.id, job.name, job.base)
end

local function touch(job) job.revision = job.revision + 1 end

-- Create a job with one rank, so somebody can join it at once.
function Catalog:create(name, base, by)
    local job = {id = self:unused(), name = name, base = base, revision = 0, ranks = {}}
    self.list[job.id] = job
    storeJob(self, job)
    self:note(by, job, {subject = "Job", after = "Angelegt"})
    self:saveRank(job, nil, {title = "Mitglied", pay = 0, grade = 1, rights = Rights.read("duty,doors,cars", base)}, by)
    return job
end

-- With the station a rank also loses the rights that belong to the old one.
function Catalog:rename(job, name, base, by)
    if job.name ~= name then self:note(by, job, {subject = "Name", before = job.name, after = name}) end
    if job.base ~= base then
        self:note(by, job, {subject = "Dienststelle", before = Catalog.stations[job.base], after = Catalog.stations[base]})
    end
    job.name, job.base = name, base
    storeJob(self, job)
    for _, rank in ipairs(job.ranks) do
        rank.rights = Rights.read(Rights.write(rank.rights), base)
        storeRank(self, rank)
    end
    touch(job)
end

Catalog.stations = {[0] = "Keine", "Polizei", "Klinik", "Werkstatt"}

local function compare(self, job, rank, draft, by)
    local function note(what, before, now)
        if before ~= now then self:note(by, job, {subject = what .. " · " .. draft.title, before = before, after = now}) end
    end
    note("Rang", rank.title, draft.title)
    note("Gehalt", Money.format(rank.pay), Money.format(draft.pay))
    note("Uniform", rank.grade, draft.grade)
    local gained, lost = Rights.beyond(draft.rights, rank.rights), Rights.beyond(rank.rights, draft.rights)
    if gained ~= "" then self:note(by, job, {subject = "Recht erteilt · " .. draft.title, after = gained}) end
    if lost ~= "" then self:note(by, job, {subject = "Recht entzogen · " .. draft.title, before = lost}) end
end

-- Take a draft over. Without a rank it becomes a new one above all others.
function Catalog:saveRank(job, rank, draft, by)
    if rank then
        compare(self, job, rank, draft, by)
        for key, value in pairs(draft) do rank[key] = value end
    else
        draft.id = after(self.ranks)
        rank = Rank.new(job, draft)
        self.ranks[rank.id], job.ranks[#job.ranks + 1] = rank, rank
        self:note(by, job, {subject = "Rang", after = rank.title})
    end
    touch(job)
    storeRank(self, rank)
    return rank
end

-- Move a rank one step up or down.
function Catalog:move(rank, step, by)
    local job, place = rank.job, rank:place()
    local other = job.ranks[place + step]
    if not other then return false end
    job.ranks[place], job.ranks[place + step] = other, rank
    self:note(by, job, {subject = "Reihenfolge · " .. rank.title, before = "Stufe " .. place, after = "Stufe " .. place + step})
    touch(job)
    storeRank(self, rank)
    storeRank(self, other)
    return true
end

function Catalog:removeRank(rank, by)
    local job = rank.job
    table.remove(job.ranks, rank:place())
    self.ranks[rank.id] = nil
    self:note(by, job, {subject = "Rang", before = rank.title, after = "Gelöscht"})
    self:write("DELETE FROM job_ranks WHERE id = $1", rank.id)
    for _, left in ipairs(job.ranks) do storeRank(self, left) end
    touch(job)
end

function Catalog:remove(job, by)
    self:note(by, job, {subject = "Job", after = "Aufgelöst"})
    for _, rank in ipairs(job.ranks) do self.ranks[rank.id] = nil end
    self.list[job.id] = nil
    self:write("DELETE FROM jobs WHERE id = $1", job.id)
end

return Catalog
