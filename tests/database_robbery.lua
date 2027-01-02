-- Ties, the limit of a robbery, the protection of newcomers and a slipped weapon through their step of the database and
-- restarts in the middle of everything. `connect` opens another connection to the same empty schema for every run.
local Firearms = require("games.linden.police.firearms")
local Ledger = require("games.linden.robbery.ledger")
local Newcomers = require("games.linden.robbery.newcomers")
local Scene = require("tests.robbery.scene")
local Schema = require("games.linden.social.schema")

-- The steps that the previous server knows.
local function before()
    local steps = {}
    for i, step in ipairs(Schema) do
        if step == require("games.linden.robbery.schema") then return steps end
        steps[i] = step
    end
end

-- Figures from long ago count as experienced, the others start at zero. The previous server still works afterwards.
local function migrate(database)
    database:migrate(before())
    database:read("INSERT INTO phones (number, figure, created_at) VALUES (100001, 'Jule:0', now() - interval '8 days')")
    database:read("INSERT INTO phones (number, figure) VALUES (100002, 'Ole:0')")
    database:migrate(Schema)
    local newcomers = Newcomers.new({players = {}}, database)
    assert(not newcomers:protected({number = "100001"}) and newcomers:protected({number = "100002"}))
    database:migrate(before())
    database:read("DELETE FROM phones")
    assert(#database:read("SELECT person FROM online_time") == 0)
end

local function run(connect, store)
    local database = connect()
    local s = Scene.new(store, database)
    return s, database, s.ben, s.ida
end

local function stop(s, database)
    s:close()
    assert(database:flush(5) and database:waiting() == 0)
end

local function experience(s)
    for _, player in ipairs({s.ben, s.ida}) do s.raids.newcomers.online[player.number] = Newcomers.seconds end
end

-- Whoever is tied and robbed while the server stops finds the same after the restart.
local function rob(connect)
    local s, database, ben, ida = run(connect)
    s:surrender(ida)
    assert(s:raid(ben, "tie " .. ida.id .. " 1") == "green")
    experience(s)
    s.raids.newcomers:leave(ida)
    for _, player in ipairs({ben, ida}) do
        s.raids.newcomers.online[player.number] = Newcomers.seconds - 1
    end
    s.raids.newcomers:update()
    for _, player in ipairs({ben, ida}) do assert(not s.raids.newcomers:protected(player)) end
    s:change(ida, function(e) e.cash = 70000 end)
    s:surrender(ida)
    assert(not s:tie(ben, ida) and not s:step(ben, "search " .. ida.id, 5) and not s:step(ben, "take " .. ida.id .. " cash", 3))
    assert(ida.economy.cash == 70000 - Ledger.cash)
    assert(not s:raid(ben, "take " .. ida.id .. " pocket haze"))
    s:run(1)
    stop(s, database)
    return s.f.store, ben.economy.cash
end

local function again(connect, store, cash)
    local s, database, ben, ida = run(connect, store)
    assert(ben.economy.cash == cash and ida.economy.cash == 70000 - Ledger.cash)
    assert(ida.state.tie == 1 and ida.state.cuffs == 2 and s.raids.ledger:left(ida.number) == 0)
    for _, player in ipairs({ben, ida}) do assert(not s.raids.newcomers:protected(player)) end
    s.raids:receive(ida, "stop")
    assert(not ida.state.tie)
    stop(s, database)
end

local function calm(connect, store)
    local s, database, _, ida = run(connect, store)
    assert(not ida.state.tie and not ida.state.cuffs and s.raids.ledger:calms(ida.number))
    stop(s, database)
end

-- A slipped weapon keeps its former owner in the register across a restart.
local function slip(connect, store)
    local s, database, ben, ida = run(connect, store)
    s:stock(ben, {pistol = 1})
    s:stock(ida, {})
    s.police.firearms:follow(ben)
    local serial = s.police.firearms:of(ben.number)[1].serial
    s:put(ben, ida.x, ida.z + 1)
    s.sim.service:receive(ben, ("slip %d %s 0 pistol"):format(ida.id, Scene.key(ben, "pistol")))
    assert(Scene.total("pistol", ida) == 1)
    stop(s, database)

    database = connect()
    local arms = Firearms.new(database)
    assert(#arms.list == 1 and arms.list[1].serial == serial and arms.list[1].owner == ben.number)
    assert(arms:of(ida.number)[1].serial == serial and #arms:of(ben.number) == 0)
end

return function(connect)
    migrate(connect())
    local store, cash = rob(connect)
    again(connect, store, cash)
    calm(connect, store)
    slip(connect, store)
end
