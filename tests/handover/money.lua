-- Cash that is traded or robbed only changes hands, also with the chief of a business. The books name no source for it, and
-- no till moves.
local Book = require("games.linden.treasury.book")
local Rights = require("games.linden.jobs.rights")
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local sim, ben, ida = s.sim, s.ben, s.ida
local companies, jobs, store = sim.service.companies, sim.world.jobs, sim.profiles.store

local author = {name = "Ada", account = "Ada"}
local firm = jobs:create("Kaffeekontor", 0, author)
local chief = jobs:saveRank(firm, nil, {title = "Chef", pay = 0, grade = 1, rights = Rights.read("deposit,withdraw", 0)}, author)
assert(not companies:book(firm, function(account) account.company = true end))
for _, name in ipairs({"Ben", "Ida"}) do sim.service.jobs:assign(name .. ":0", chief, name, author) end
s.f:send(ben, ("jobs deposit %d 5000"):format(firm.id))
assert(companies:of(firm).balance == 5000)

-- The books as they are on the disk, and the cash of both after everything was saved.
local function state()
    for _, player in pairs(sim.players) do assert(sim.profiles:save(player)) end
    for _ = 1, 20 do assert(not store:audit()) end
    local book, sum = assert(store:books()), store:circulation()
    assert(sum.cash + sum.bank + sum.till == Book.net(book.all) and sum.till == 5000 and not book.all.unknown)
    return Book.encode(book)
end

local function ask(player, message)
    s:run(0.6)
    sim.service:receive(player, message)
end

local books, cash, other = state(), ben.economy.cash, ida.economy.cash
ask(ben, "trade ask " .. ida.id)
ask(ida, "trade accept")
ask(ben, "trade cash 1500")
ask(ida, "trade cash 700")
s:run(1.1)
ask(ben, "trade confirm " .. ben.trade.stamp)
ask(ida, "trade confirm " .. ida.trade.stamp)
assert(ben.economy.cash == cash - 800 and ida.economy.cash == other + 800 and state() == books)

s:surrender(ida)
s:run(1)
assert(not s:step(ben, "search " .. ida.id, 5) and not s:step(ben, "take " .. ida.id .. " cash", 3))
assert(ida.economy.cash == other + 800 - 50000 and ben.economy.cash == cash - 800 + 50000 and state() == books)

-- Slipping moves no money at all, only the thing.
assert(Scene.total("rope", ben) == 1)
ask(ben, ("slip %d %s 1 rope"):format(ida.id, Scene.key(ben, "rope")))
assert(Scene.total("rope", ida) == 1 and state() == books and companies:of(firm).balance == 5000)
s:close()
