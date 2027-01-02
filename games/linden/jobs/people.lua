-- The people of the jobs: lists, search, log, and who gets which rank.
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Alias = require("games.linden.cast.alias")
local Roster = require("games.linden.jobs.roster")
local Shift = require("games.linden.jobs.shift")
local People = {requests = {}, changes = {}}
local requests, changes = People.requests, People.changes

-- The account behind a figure. An account may have several.
local function account(jobs, figure) return jobs.sim.service.cast:owner(figure:match("^[^:]+")) end

-- Whether this person may read about a job.
local function reads(who, job)
    local rank = Shift.rank(who.player, job)
    return who.role == "admin" or rank ~= nil and rank:may("lead")
end

-- A leader hires into and moves people within the ranks below the own one.
local function manages(who, rank)
    local own = rank and Shift.rank(who.player, rank.job)
    return who.role == "admin" or not rank or own ~= nil and own:may("lead") and rank:place() < own:place()
end

-- A phone number names a person. Whoever was listed by the operator but never joined has none yet, only the server
-- team sees those. The state is 0 for away, 1 for here and 2 for on duty in this job. Only the server team learns how
-- many jobs somebody has. For a leader nothing tells whether somebody also belongs to another one.
local function row(jobs, figure, who, here, job)
    local entry, member, admin = jobs.directory.figures[figure], here[figure], who.role == "admin"
    local rank = job and jobs.roster:rank(figure, job)
    local state = member and (job and Shift.works(member, job) and 2 or 1) or 0
    return Wire.row(entry and entry.number or figure, rank and rank.id or 0, state, admin and account(jobs, figure) or "",
        entry and entry.name or account(jobs, figure), admin and #jobs.roster:ranks(figure) or "")
end

-- The figure that a request means, with its name for the log. Leaders read that, so it never is the pseudonym.
local function find(jobs, id, who)
    local entry = jobs.directory.numbers[id]
    if entry and entry.dead then return end
    if entry then return entry.figure, entry.name end
    if who.role == "admin" and jobs.roster.list[id] then return id, Roster.unnamed end
end

local function name(jobs, figure)
    local entry = jobs.directory.figures[figure]
    return entry and entry.name or account(jobs, figure)
end

local function sorted(jobs, figures, higher)
    table.sort(figures, function(a, b)
        if higher and higher(a, b) ~= nil then return higher(a, b) end
        local first, second = name(jobs, a), name(jobs, b)
        return first == second and a < b or first < second
    end)
    return figures
end

-- The highest rank comes first.
function requests.people(jobs, who, data)
    local job, figures, here = jobs.jobs.list[tonumber(data)], {}, jobs:online()
    if not job then return "gone" end
    if not reads(who, job) then return "rights" end
    local members = jobs.roster:members(job)
    for figure in pairs(members) do
        if who.role == "admin" or jobs.directory.figures[figure] then figures[#figures + 1] = figure end
    end
    sorted(jobs, figures, function(a, b)
        if members[a] ~= members[b] then return members[a]:place() > members[b]:place() end
    end)
    for i, figure in ipairs(figures) do figures[i] = row(jobs, figure, who, here, job) end
    jobs:answer(who.player, "people " .. data, figures)
end

-- Look for somebody to hire into a job. The server team may browse, also without a job and its number 0. A leader has to
-- know the number or the beginning of a name.
function requests.find(jobs, who, data)
    local id, text = data:match("^(%d+) ?(.*)$")
    local job = jobs.jobs.list[tonumber(id)]
    if not id then return "invalid" end
    if who.role ~= "admin" and not (job and reads(who, job)) then return "rights" end
    if text ~= "" and not Text.valid(text, 32) then return "invalid" end
    local wanted, figures, here = Wire.fold(text), {}, jobs:online()
    for figure, entry in pairs(jobs.directory.figures) do
        local fits = entry.number == text
        if who.role == "admin" then
            local known = table.concat({entry.name, figure, account(jobs, figure), entry.number}, "\n")
            fits = Wire.fold(known):find(wanted, 1, true) ~= nil
        elseif Text.length(text) >= 3 then
            fits = fits or Wire.fold(entry.name):sub(1, #wanted) == wanted
        end
        if fits and not entry.dead then figures[#figures + 1] = figure end
    end
    sorted(jobs, figures)
    for i, figure in ipairs(figures) do figures[i] = row(jobs, figure, who, here, job) end
    jobs:answer(who.player, "find " .. data, figures)
end

-- The jobs of one person, as far as the one who asks may read about them. They follow by number, because the order of the
-- roster would tell a leader that there is another one.
function requests.person(jobs, who, id)
    local figure, rows = find(jobs, id, who), {}
    if who.role == "member" then return "rights" end
    if not figure then return "gone" end
    local ranks = jobs.roster:ranks(figure)
    table.sort(ranks, function(a, b) return a.job.id < b.job.id end)
    for _, rank in ipairs(ranks) do
        if reads(who, rank.job) then rows[#rows + 1] = Wire.row(rank.id, rank.job.id, rank.job.name, rank.title) end
    end
    jobs:answer(who.player, "person " .. id, rows)
end

-- The log of one job, or of all with the number 0. A leader reads it without the pseudonyms of the accounts.
function requests.log(jobs, who, data)
    local id, before = data:match("^(%d+) (%d+)$")
    local job, register, rows = jobs.jobs.list[tonumber(id)], jobs.jobs.register, {}
    if not id then return "invalid" end
    if who.role ~= "admin" and not (job and reads(who, job)) then return "rights" end
    local entries, more = register:page(tonumber(before), id ~= "0" and function(entry) return entry.job == tonumber(id) end or nil)
    for i, entry in ipairs(entries) do
        if who.role ~= "admin" then entry = setmetatable({account = "", figure = ""}, {__index = entry}) end
        rows[i] = register:row(entry)
    end
    jobs:answer(who.player, "log " .. data, rows, more and 1 or 0)
end

-- Give somebody a rank in a job, or end the job with the number 0. The old rank goes along, so two people never overwrite
-- each other unseen. The guest role of a game master takes no job.
function changes.set(jobs, who, data)
    local id, before, after = data:match("^(%S+) (%d+) (%d+)$")
    before, after = tonumber(before), tonumber(after)
    local figure, called = find(jobs, id, who)
    if not figure or before == after or Alias.isRole(figure) then return "invalid" end
    local ranks = jobs.jobs.ranks
    if before > 0 and not ranks[before] or after > 0 and not ranks[after] then return "gone" end
    local job = (ranks[before] or ranks[after]).job
    if after > 0 and ranks[after].job ~= job then return "invalid" end
    if who.role == "member" or not manages(who, ranks[before]) or not manages(who, ranks[after]) then return "rights" end
    if jobs.roster:rank(figure, job) ~= ranks[before] then return "changed" end
    if after > 0 then jobs:assign(figure, ranks[after], called, who.by) else jobs:dismiss(figure, job, called, who.by) end
end

-- Everybody may leave a job.
function changes.quit(jobs, who, id)
    local rank = Shift.find(who.player, function(rank) return rank.job.id == tonumber(id) end)
    if not rank then return "gone" end
    jobs:dismiss(Roster.figure(who.player), rank.job, who.by.name, who.by)
end

return People
