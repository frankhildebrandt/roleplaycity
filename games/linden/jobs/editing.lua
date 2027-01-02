-- The jobs and their ranks. Only the server team changes them. A revision goes along with every change, so two people
-- never overwrite each other unseen.
local Rights = require("games.linden.jobs.rights")
local Shift = require("games.linden.jobs.shift")
local Catalog = require("games.linden.jobs.catalog")
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Editing = {requests = {}, changes = {}}
local requests, changes = Editing.requests, Editing.changes

local function count(members)
    local number = 0
    for _ in pairs(members) do number = number + 1 end
    return number
end

function requests.list(jobs, who)
    local rows = {}
    if who.role ~= "admin" then return "rights" end
    for _, job in ipairs(jobs.jobs:sorted()) do
        rows[#rows + 1] = Wire.row(job.id, count(jobs.roster:members(job)), #job.ranks, job.base, job.name)
    end
    jobs:answer(who.player, "list", rows)
end

-- A job with its ranks, the highest first.
function requests.job(jobs, who, data)
    local job, rows = jobs.jobs.list[tonumber(data)], {}
    if not job then return "gone" end
    if who.role ~= "admin" and not Shift.rank(who.player, job) then return "rights" end
    for i = #job.ranks, 1, -1 do
        local rank = job.ranks[i]
        rows[#rows + 1] = Wire.row(rank.id, rank.pay, rank.grade, Rights.write(rank.rights), rank.title)
    end
    jobs:answer(who.player, "job " .. data, rows, job.revision, job.base, job.name,
        jobs:business(job) and 1 or 0)
end

-- The job that a change means, or the reason why it can not be made.
local function open(jobs, who, id, revision)
    local job = jobs.jobs.list[tonumber(id)]
    if who.role ~= "admin" then return nil, "rights" end
    if not id then return nil, "invalid" end
    if not job then return nil, "gone" end
    if job.revision ~= tonumber(revision) then return nil, "changed" end
    return job
end

-- The next number may belong to an old business whose account nobody can read right now.
function changes.create(jobs, who, data)
    local base, name = data:match("^([0-3]) (.+)$")
    if who.role ~= "admin" then return "rights" end
    if not name or not Text.valid(name, Catalog.name) then return "invalid" end
    name = Text.trim(name)
    if jobs.jobs:taken(name) then return "taken" end
    if jobs.jobs:full() then return "full" end
    if jobs.world.exchange and not jobs.world.exchange.companies:readable({id = jobs.jobs:unused()}) then return "error" end
    jobs.jobs:create(name, tonumber(base), who.by)
end

-- The three stations keep their building, all other jobs may change it.
function changes.rename(jobs, who, data)
    local id, revision, base, name = data:match("^(%d+) (%d+) ([0-3]) (.+)$")
    local job, reason = open(jobs, who, id, revision)
    if not job then return reason end
    base, name = tonumber(base), Text.valid(name, Catalog.name) and Text.trim(name)
    if not name or job.id <= 3 and base ~= job.base then return "invalid" end
    if jobs.jobs:taken(name, job) then return "taken" end
    jobs.jobs:rename(job, name, base, who.by)
    jobs:renew(job)
end

-- Everybody loses the job first, so each of them appears in the log. A business has to close before.
function changes.drop(jobs, who, data)
    local id, revision = data:match("^(%d+) (%d+)$")
    local job, reason = open(jobs, who, id, revision)
    if not job then return reason end
    if job.id <= 3 then return "invalid" end
    if jobs:business(job) then return "company" end
    if jobs.world.exchange and not jobs.world.exchange.companies:readable(job) then return "error" end
    for figure in pairs(jobs.roster:members(job)) do
        local entry = jobs.directory.figures[figure]
        jobs:dismiss(figure, job, entry and entry.name or figure:match("^[^:]+"), who.by)
    end
    jobs.world.locks:purge(job)
    jobs.world.pool:purge(job)
    jobs.jobs:remove(job, who.by)
end

local function draft(job, parts)
    local title, pay, grade, rights = Text.trim(parts[2] or ""), (parts[3] or ""):match("^%d%d?%d?%d?%d?%d?%d?$"),
        (parts[4] or ""):match("^[1-5]$"), Rights.read(parts[5] or "", job.base)
    if #parts ~= 5 or not title or not Text.valid(title, Catalog.title) or not pay or tonumber(pay) > Catalog.pay
        or not grade or not rights then return end
    return {title = title, pay = tonumber(pay), grade = tonumber(grade), rights = rights}
end

-- A rank as the app shows it. The number 0 adds a new one above all others.
function changes.rank(jobs, who, data)
    local parts = Wire.split(data, "\t")
    local id, revision, number = parts[1]:match("^(%d+) (%d+) (%d+)$")
    local job, reason = open(jobs, who, id, revision)
    if not job then return reason end
    local rank, wanted = jobs.jobs.ranks[tonumber(number)], draft(job, parts)
    if number ~= "0" and (not rank or rank.job ~= job) then return "gone" end
    if not wanted then return "invalid" end
    if number == "0" and #job.ranks >= Catalog.ranks then return "full" end
    jobs.jobs:saveRank(job, rank, wanted, who.by)
    jobs:renew(job)
end

local function chosen(jobs, who, data)
    local id, revision, number, step = data:match("^(%d+) (%d+) (%d+) ?(%-?1?)$")
    local job, reason = open(jobs, who, id, revision)
    if not job then return nil, reason end
    local rank = jobs.jobs.ranks[tonumber(number)]
    if not rank or rank.job ~= job then return nil, "gone" end
    return rank, tonumber(step)
end

function changes.move(jobs, who, data)
    local rank, step = chosen(jobs, who, data)
    if not rank then return step end
    if not step or not jobs.jobs:move(rank, step, who.by) then return "invalid" end
    jobs:renew(rank.job)
end

-- A rank with people can not go, and neither can the last one. Doors and cars that asked for it now ask for the next one.
function changes.cut(jobs, who, data)
    local rank, reason = chosen(jobs, who, data)
    if not rank then return reason end
    local job = rank.job
    if #job.ranks == 1 then return "last" end
    for _, other in pairs(jobs.roster:members(job)) do if other == rank then return "used" end end
    local heir = job.ranks[rank:place() + 1] or job.ranks[rank:place() - 1]
    jobs.world.locks:pass(rank.id, heir.id)
    jobs.world.pool:pass(rank.id, heir.id)
    jobs.jobs:removeRank(rank, who.by)
    jobs:renew(job)
end

return Editing
