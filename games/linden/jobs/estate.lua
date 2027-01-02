-- What belongs to a job: doors, the models of its car pool and the bays. The server team hands them out where it stands.
-- Members take and return the cars.
local Access = require("games.linden.klint.kcpd.access")
local Locks = require("games.linden.jobs.locks")
local Pool = require("games.linden.jobs.pool")
local Shift = require("games.linden.jobs.shift")
local models = require("games.linden.vehicles.catalog")
local Wire = require("games.linden.records.wire")
local Estate = {requests = {}, changes = {}}
local requests, changes = Estate.requests, Estate.changes

local function place(jobs, player)
    return jobs.sim.game.location(jobs.world, player)
end

local function open(jobs, who, id)
    local job = jobs.jobs.list[tonumber(id)]
    if not job then return nil, "gone" end
    if who.role ~= "admin" then return nil, "rights" end
    return job
end

local function title(jobs, id)
    local rank = jobs.jobs.ranks[id]
    return rank and "Ab " .. rank.title or "Alle Ränge"
end

-- The lowest rank has to belong to the job. 0 lets everybody of the job with the right.
local function lowest(jobs, job, id)
    local rank = jobs.jobs.ranks[tonumber(id)]
    return id == "0" and 0 or rank and rank.job == job and rank.id or nil
end

function requests.doors(jobs, who, data)
    local job, reason = open(jobs, who, data)
    if not job then return reason end
    local rows = {}
    for i, entry in ipairs(jobs.world.locks:list(job)) do rows[i] = Wire.row(entry.key, entry.lowest, entry.name) end
    jobs:answer(who.player, "doors " .. data, rows, job.base)
end

-- The closest door. One that another job got from the server team has to be given back there first.
function changes.door(jobs, who, data)
    local job, reason = open(jobs, who, data)
    if not job then return reason end
    local locks, door = jobs.world.locks, Access.door(jobs.world, who.player)
    if not door then return "door" end
    local entry = locks.entries[Locks.key(door)]
    if entry then return entry.job == job.id and "same" or "owned" end
    if locks:full() then return "full" end
    entry = {key = Locks.key(door), job = job.id, lowest = 0, name = place(jobs, who.player)}
    locks:keep(entry)
    jobs.jobs:note(who.by, job, {subject = "Tür", after = entry.name})
    for _, other in pairs(jobs.jobs.list) do jobs:renew(other) end
end

function changes.lowest(jobs, who, data)
    local id, rank, key = data:match("^(%d+) (%d+) (.+)$")
    local job, reason = open(jobs, who, id)
    if not job then return reason end
    local entry, wanted = jobs.world.locks.entries[key], lowest(jobs, job, rank)
    if not entry or entry.job ~= job.id or not wanted then return "gone" end
    jobs.jobs:note(who.by, job, {subject = "Tür · " .. entry.name, before = title(jobs, entry.lowest), after = title(jobs, wanted)})
    entry.lowest = wanted
    jobs.world.locks:keep(entry)
    jobs:renew(job)
end

function changes.undoor(jobs, who, data)
    local id, key = data:match("^(%d+) (.+)$")
    local job, reason = open(jobs, who, id)
    if not job then return reason end
    local entry = jobs.world.locks.entries[key]
    if not entry or entry.job ~= job.id then return "gone" end
    jobs.world.locks:cut(entry)
    jobs.jobs:note(who.by, job, {subject = "Tür", before = entry.name, after = "Entfernt"})
    for _, other in pairs(jobs.jobs.list) do jobs:renew(other) end
end

-- Models and bays in one answer. A row begins with its kind.
function requests.cars(jobs, who, data)
    local job, reason = open(jobs, who, data)
    if not job then return reason end
    local rows, pool = {}, jobs.world.pool
    for _, car in ipairs(pool:models(job)) do rows[#rows + 1] = Wire.row("car", car.kind, car.lowest) end
    for _, bay in ipairs(pool:bays(job)) do rows[#rows + 1] = Wire.row("bay", bay.id, bay.name) end
    jobs:answer(who.player, "cars " .. data, rows)
end

-- Add a model to the pool or change the lowest rank for it.
function changes.car(jobs, who, data)
    local id, kind, rank = data:match("^(%d+) (%d+) (%d+)$")
    local job, reason = open(jobs, who, id)
    if not job then return reason end
    local spec, pool, wanted = models[tonumber(kind)], jobs.world.pool, lowest(jobs, job, rank)
    if not spec or not wanted then return "invalid" end
    local car = pool:model(job, tonumber(kind))
    if car and car.lowest == wanted then return "same" end
    jobs.jobs:note(who.by, job, {subject = "Fuhrpark · " .. spec.name, before = car and title(jobs, car.lowest),
        after = title(jobs, wanted)})
    car = car or {job = job.id, kind = tonumber(kind)}
    car.lowest = wanted
    pool:keep(car)
end

function changes.uncar(jobs, who, data)
    local id, kind = data:match("^(%d+) (%d+)$")
    local job, reason = open(jobs, who, id)
    if not job then return reason end
    local car = jobs.world.pool:model(job, tonumber(kind))
    if not car then return "gone" end
    jobs.world.pool:cut(car)
    jobs.jobs:note(who.by, job, {subject = "Fuhrpark · " .. models[car.kind].name, before = title(jobs, car.lowest), after = "Entfernt"})
end

-- A car will stand where the player stands now, or where the car of the player does, and point the same way.
function changes.bay(jobs, who, data)
    local job, reason = open(jobs, who, data)
    if not job then return reason end
    local player, pool = who.player, jobs.world.pool
    if (player.state.floor or 0) ~= 0 or player.state.depth or player.flight then return "ground" end
    if #pool:bays(job) >= Pool.most then return "full" end
    local spot = jobs.world.vehicles.list[player.state.car] or player
    local bay = pool:open(job, {x = spot.x, z = spot.z, yaw = spot.yaw, name = place(jobs, player)})
    jobs.jobs:note(who.by, job, {subject = "Stellplatz", after = bay.name})
end

function changes.unbay(jobs, who, data)
    local id, number = data:match("^(%d+) (%d+)$")
    local job, reason = open(jobs, who, id)
    if not job then return reason end
    for _, bay in ipairs(jobs.world.pool:bays(job)) do
        if bay.id == tonumber(number) then
            jobs.world.pool:close(bay)
            jobs.jobs:note(who.by, job, {subject = "Stellplatz", before = bay.name, after = "Entfernt"})
            return
        end
    end
    return "gone"
end

-- The rank of a member in the job with this number.
local function own(who, id)
    return Shift.find(who.player, function(rank) return rank.job.id == tonumber(id) end)
end

-- The cars a member may take from one job, the number of the one taken there and whether a bay is near.
function requests.pool(jobs, who, id)
    local rank, pool, rows = own(who, id), jobs.world.pool, {}
    if not rank or not rank:may("cars") then return "rights" end
    for _, car in ipairs(pool:models(rank.job)) do if rank:reaches(car.lowest) then rows[#rows + 1] = Wire.row(car.kind) end end
    local car, bay = who.player.jobCar, pool:bays(rank.job)[1]
    jobs:answer(who.player, "pool " .. id, rows, car and car.job == rank.job.id and car.id or 0,
        pool:at(who.player, rank.job) and 1 or 0, bay and bay.name or "")
end

function changes.take(jobs, who, data)
    local id, kind = data:match("^(%d+) (%d+)$")
    local rank = own(who, id)
    if not rank then return "rights" end
    return jobs.world.pool:take(who.player, rank, tonumber(kind))
end

function changes.back(jobs, who) return jobs.world.pool:back(who.player) end

return Estate
