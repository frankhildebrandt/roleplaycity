-- The rights of a business in the database: they come with the step, survive a restart and a while with the previous
-- server, and no rank loses its other rights over them. `connect` opens another connection to the same empty schema.
local Catalog = require("games.linden.jobs.catalog")
local Rights = require("games.linden.jobs.rights")
local Roster = require("games.linden.jobs.roster")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.jobs.business_schema")
local by = {name = "Ada", account = "Ada"}

local function start(database)
    local jobs = Catalog.new()
    Roster.new(jobs):load(database)
    return jobs
end

-- How the server before this step saves a rank.
local function previous(database, id, title, rights)
    database:write([[INSERT INTO job_ranks (id, job, place, title, pay, grade, rights, extra) VALUES ($1, 4, 1, $2, 0, 1, $3, '')
        ON CONFLICT (id) DO UPDATE SET place = excluded.place, title = excluded.title, pay = excluded.pay, grade = excluded.grade,
        rights = excluded.rights, extra = excluded.extra]], id, title, rights)
end

local function rights(jobs, id)
    return Rights.write(jobs.ranks[id].rights)
end

return function(connect)
    local database, step = connect(), nil
    for i, sql in ipairs(Schema) do if sql == own then step = i end end
    database:migrate({unpack(Schema, 1, step - 1)})
    database:write("INSERT INTO jobs (id, name, base) VALUES (4, 'Café am Kai', 0)")
    previous(database, 40, "Chefin", "duty,lead")
    assert(database:flush(5))

    database:migrate(Schema)
    local jobs = start(database)
    assert(rights(jobs, 40) == "duty,lead")
    jobs:saveRank(jobs.list[4], jobs.ranks[40], {title = "Chefin", pay = 0, grade = 1, rights = Rights.read("duty,lead,ledger,bill", 0)}, by)
    assert(database:flush(5))

    database = connect()
    assert(rights(start(database), 40) == "duty,lead,ledger,bill", "A restart loses rights")
    previous(database, 40, "Inhaberin", "duty,lead,cars")
    assert(database:flush(5))
    jobs = start(database)
    assert(rights(jobs, 40) == "duty,cars,lead,ledger,bill" and jobs.ranks[40].title == "Inhaberin", "The previous server drops rights")
end
