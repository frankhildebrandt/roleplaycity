-- Several jobs of one figure through a migration, restarts, a while with the previous server and a crash between any two
-- statements. `connect` opens another connection to the same empty schema.
local Catalog = require("games.linden.jobs.catalog")
local Duty = require("games.linden.duty")
local Roster = require("games.linden.jobs.roster")
local Schema = require("games.linden.social.schema")
local own = require("games.linden.jobs.extras_schema")
local by = {name = "Ada", account = "Ada"}

local function start(database)
    local jobs = Catalog.new()
    local self = {jobs = jobs, roster = Roster.new(jobs)}
    self.roster:load(database)
    return self
end

-- The jobs of a figure, the one that the previous server knows in front.
local function of(run, figure)
    local list = {}
    for i, rank in ipairs(run.roster:ranks(figure)) do list[i] = rank.job.id .. "/" .. rank.id end
    return table.concat(list, " ")
end

local function rows(database, from)
    return tonumber(database:read("SELECT count(*) FROM " .. from)[1][1])
end

-- The statements of the server before this step.
local previous = {}

function previous.keep(database, figure, rank, desk)
    database:write([[INSERT INTO job_members (figure, rank, shift_desk) VALUES ($1, $2, $3)
        ON CONFLICT (figure) DO UPDATE SET rank = excluded.rank, shift_desk = excluded.shift_desk]], figure, rank, desk or 0)
end

function previous.job(database, id, name)
    database:write([[INSERT INTO jobs (id, name, base) VALUES ($1, $2, $3)
        ON CONFLICT (id) DO UPDATE SET name = excluded.name, base = excluded.base]], id, name, 0)
    database:write([[INSERT INTO job_ranks (id, job, place, title, pay, grade, rights, extra)
        VALUES ($1, $2, 1, $3, 0, 1, $4, '') ON CONFLICT (id) DO NOTHING]], id * 10, id, "Mitglied", "duty,doors")
end

-- Everything from before the step is still there afterwards, and the previous server goes on working with the result.
local function migrate(database)
    local step
    for i, sql in ipairs(Schema) do if sql == own then step = i end end
    database:migrate({unpack(Schema, 1, step - 1)})
    previous.keep(database, "Mira:0", 3)
    previous.keep(database, "Emil:0", 15)
    previous.job(database, 4, "Klint Cabs")
    previous.keep(database, "Nora:0", 40, 4)
    assert(database:flush(5))
    local before = database:read("SELECT figure, rank, shift_desk FROM job_members ORDER BY figure")
    database:migrate(Schema)
    local after = database:read("SELECT figure, rank, shift_desk FROM job_members ORDER BY figure")
    assert(#before == 3 and #after == 3)
    for i, row in ipairs(before) do assert(table.concat(row, " ") == table.concat(after[i], " ")) end
    local run = start(database)
    assert(of(run, "Mira:0") == "1/3" and of(run, "Emil:0") == "3/15" and of(run, "Nora:0") == "4/40" and #run.jobs:sorted() == 4)
    assert(run.roster.shifts["Nora:0"].desk == 4)
    return run
end

-- Two jobs, one of them on duty, and back after a restart.
local function restart(connect)
    local database = connect()
    local run = start(database)
    local club = run.jobs:create("Moorwölfe", 0, by)
    run.roster:assign("Emil:0", run.jobs.ranks[40], "Emil", by)
    run.roster:assign("Emil:0", club.ranks[1], "Emil", by)
    local emil = {name = "Emil", x = 0, z = 0, state = {floor = 0}}
    run.roster:check(emil)
    assert(Duty.toggle(run, emil, "duty:" .. club.id) and emil.rank == club.ranks[1])
    assert(database:flush(5))
    assert(rows(database, "job_members") == 3 and rows(database, "job_extras WHERE figure = 'Emil:0'") == 2)
    assert(rows(database, "job_extras WHERE shift_desk > 0") == 1 and rows(database, "job_members WHERE figure = 'Emil:0' AND shift_desk > 0") == 0)

    database = connect()
    run = start(database)
    club = run.jobs.list[club.id]
    assert(of(run, "Emil:0") == ("3/15 4/40 %d/%d"):format(club.id, club.ranks[1].id))
    local back = {name = "Emil", x = 0, z = 0, state = {}}
    run.roster:check(back)
    assert(back.state.duty == 11 and back.rank == club.ranks[1] and #back.others == 2)

    -- A uniform in an extra job is kept there, since the previous server would take the vest of the first one.
    run.roster:assign("Emil:0", run.jobs.ranks[2], "Emil", by)
    assert(Duty.toggle(run, back, "duty"))
    back.state.duty, back.rank = 2, run.jobs.ranks[2]
    run.roster:shift("Emil:0", back.rank)
    assert(database:flush(5) and rows(database, "job_extras WHERE job = 1 AND shift_desk = 1") == 1)
    run.roster:dismiss("Emil:0", run.jobs.list[1], "Emil", by)
    run.roster:check(back)
    assert(not back.state.duty and back.rank == run.jobs.ranks[15] and database:flush(5))

    -- Dissolving a job also takes the rows of the extra table along.
    run.roster:dismiss("Emil:0", club, "Emil", by)
    run.jobs:remove(club, by)
    assert(database:flush(5) and rows(database, "job_extras WHERE job = " .. club.id) == 0)
    return of(run, "Emil:0")
end

-- While the previous server runs it only changes the first job. Both tables fit together again afterwards.
local function rollback(connect, expected)
    local database = connect()
    assert(of(start(database), "Emil:0") == expected and expected == "3/15 4/40")
    previous.keep(database, "Emil:0", 40)
    assert(database:flush(5))
    assert(of(start(database), "Emil:0") == "4/40", "The same job in both tables counts once")
    assert(rows(database, "job_extras") == 0)
    local run = start(database)
    run.roster:assign("Emil:0", run.jobs.ranks[6], "Emil", by)
    assert(database:flush(5))
    database:write("DELETE FROM job_members WHERE figure = $1", "Emil:0")
    previous.job(database, 1, "Polizei")
    assert(database:flush(5))
    run = start(database)
    assert(of(run, "Emil:0") == "2/6", "The next job moves up")
    run.roster:dismiss("Emil:0", run.jobs.list[2], "Emil", by)
    assert(database:flush(5) and of(start(database), "Emil:0") == "", "A dismissal lasts")
end

-- Cut a change off behind every one of its statements. Nobody loses a job that the change does not end, and repeating the
-- last statement, as after a lost connection, does no harm.
local function crash(connect, name, change, kept)
    local database = connect()
    local function scene()
        database:write("DELETE FROM job_extras")
        database:write("DELETE FROM job_members")
        assert(database:flush(5))
        local run = start(database)
        for _, id in ipairs({3, 7, 12}) do run.roster:assign("Emil:0", run.jobs.ranks[id], "Emil", by) end
        assert(database:flush(5))
        return run
    end
    local run, list = scene(), {}
    run.jobs.database = {write = function(_, sql, ...) if not sql:find("job_log") then list[#list + 1] = {sql, ...} end end}
    change(run)
    assert(#list > 0, name)
    for count = 0, #list do
        scene()
        for i = 1, count do database:write(unpack(list[i])) end
        if count > 0 then database:write(unpack(list[count])) end
        assert(database:flush(5))
        local again = start(database)
        for _, id in ipairs(kept) do
            assert(again.roster:rank("Emil:0", again.jobs.list[id]), ("%s lost job %d after %d statements"):format(name, id, count))
        end
        assert(#again.roster:ranks("Emil:0") <= 3)
        if count == #list then assert(of(again, "Emil:0") == of(run, "Emil:0"), name) end
    end
end

return function(connect)
    migrate(connect())
    rollback(connect, restart(connect))
    crash(connect, "leaving the first job", function(run) run.roster:dismiss("Emil:0", run.jobs.list[1], "Emil", by) end, {2, 3})
    crash(connect, "leaving an extra job", function(run) run.roster:dismiss("Emil:0", run.jobs.list[2], "Emil", by) end, {1, 3})
    crash(connect, "a promotion", function(run) run.roster:assign("Emil:0", run.jobs.ranks[8], "Emil", by) end, {1, 2, 3})
end
