-- The people of the jobs: lists, search, log, and who gets which rank.
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Alias = require("games.linden.cast.alias")
local People = {requests = {}, changes = {}}
local requests, changes = People.requests, People.changes

-- The account behind a figure. An account may have several.
local function account(jobs, figure) return jobs.sim.service.cast:owner(figure:match("^[^:]+")) end

-- Whether this person may read about a job.
local function reads(who, job)
    return who.role == "admin" or who.role == "leader" and who.rank.job == job
end

-- A leader hires into and moves people within the ranks below the own one.
local function manages(who, rank)
    return who.role == "admin" or not rank
        or who.role == "leader" and rank.job == who.rank.job and rank:place() < who.rank:place()
end

-- A phone number names a person. Whoever was listed by the operator but never joined has none yet, only the server
-- team sees those. The state is 0 for away, 1 for here and 2 for on duty.
local function row(jobs, figure, who, here)
    local entry, rank, member = jobs.directory.figures[figure], jobs.roster.list[figure], here[figure]
    local state = member and (member.state.duty and 2 or 1) or 0
    if rank and not reads(who, rank.job) then rank, state = {id = -1}, 0 end
    return Wire.row(entry and entry.number or figure, rank and rank.id or 0, state,
        who.role == "admin" and account(jobs, figure) or "", entry and entry.name or account(jobs, figure))
end

local function find(jobs, id, who)
    local entry = jobs.directory.numbers[id]
    if entry then return entry.figure, entry.name end
    if who.role == "admin" and jobs.roster.list[id] then return id, account(jobs, id) end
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
    for i, figure in ipairs(figures) do figures[i] = row(jobs, figure, who, here) end
    jobs:answer(who.player, "people " .. data, figures)
end

-- The server team may browse. A leader has to know the number or the beginning of a name, and does not learn where else
-- somebody works.
function requests.find(jobs, who, text)
    if who.role == "member" then return "rights" end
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
        if fits then figures[#figures + 1] = figure end
    end
    sorted(jobs, figures)
    for i, figure in ipairs(figures) do figures[i] = row(jobs, figure, who, here) end
    jobs:answer(who.player, "find" .. (text ~= "" and " " .. text or ""), figures)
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

-- Give somebody a rank, or none with the number 0. The old rank goes along, so two people never overwrite each other
-- unseen. The guest role of a game master takes no job.
function changes.set(jobs, who, data)
    local id, before, after = data:match("^(%S+) (%d+) (%d+)$")
    before, after = tonumber(before), tonumber(after)
    local figure, called = find(jobs, id, who)
    if not figure or before == after or Alias.isRole(figure) then return "invalid" end
    local old, new = jobs.roster.list[figure], jobs.jobs.ranks[after]
    if after > 0 and not new then return "gone" end
    if (old and old.id or 0) ~= before then return "changed" end
    if who.role == "member" or not manages(who, old) or not manages(who, new) then return "rights" end
    jobs:assign(figure, new, called, who.by)
end

return People
