-- Every place that creates or destroys money names its source. First a scan of the source code finds whoever changes a
-- balance past Flows, then each real way in which money moves on the server is compared with the books.
local AdminFixture = require("tests.admin.fixture")
local Access = require("games.linden.klint.homes.access")
local Accounts = require("games.linden.accounts.record")
local Book = require("games.linden.treasury.book")
local Boxes = require("games.linden.tenancy.boxes")
local Characters = require("games.linden.character.service")
local City = require("games.linden.treasury.city")
local Condition = require("games.linden.replication.condition")
local Containers = require("games.linden.tenancy.containers")
local Dealers = require("games.linden.ownership.dealers")
local Delivery = require("tests.errands.scene")
local Flows = require("games.linden.treasury.flows")
local Garages = require("games.linden.ownership.garages")
local Goods = require("games.linden.economy.goods")
local Holdings = require("tests.holdings")
local Impound = require("games.linden.ownership.impound")
local Kit = require("tests.luggage")
local Locksmith = require("games.linden.police.locksmith")
local Lots = require("games.linden.berth.lots")
local Money = require("games.linden.economy.money")
local Pawn = require("games.linden.economy.pawn")
local Rights = require("games.linden.jobs.rights")
local Scene = require("tests.police.scene")
local Shops = require("games.linden.business.shops")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local Tariff = require("games.linden.klint.rental.tariff")
local Tax = require("games.linden.treasury.tax")
local Terms = require("games.linden.errands.terms")
local Transfer = require("games.linden.berth.transfer")
local Tuning = require("games.linden.vehicles.tuning")
local rent = require("games.linden.tenancy.rent").quote

-- Who may change a field that looks like money, each with everything it changes in this order. Whoever needs a new line
-- here should rather use Flows.change, Money.move or an account.
local allowed = {
    ["the ways to change money"] = {
        ["treasury/flows.lua Flows.change"] = "draft[field] flows[source]",
        ["economy/money.lua Money.move"] = "to[credit] from[debit]",
        ["accounts/record.lua Record.post"] = "account.balance {balance}",
        ["treasury/city.lua City.charge"] = "draft.bank Record.post",
        ["treasury/city.lua City.change"] = "Flows.during Record.post",
        ["jobs/payroll.lua Payroll.settle"] = "Record.post",
        ["economy/service.lua salary"] = "draft.bank",
        ["economy/booking.lua -"] = "Flows.during",
    },
    ["reads, copies or opens a record"] = {
        ["economy/record.lua Record.new"] = "{cash}",
        ["economy/record.lua Record.decode"] = "{cash}",
        ["accounts/record.lua Record.new"] = "{balance}",
        ["accounts/record.lua Record.copy"] = "{balance}",
        ["accounts/record.lua Record.decode"] = "account.balance",
        ["accounts/record.lua kinds.entry"] = "{balance}",
    },
    ["a deal with a business, which books both sides in one step"] = {
        ["economy/cart.lua purchase"] = "e[payment]",
        ["business/init.lua Companies:sell"] = "Record.post Record.post Record.post",
        ["business/bills.lua Bills.pay"] = "draft[source]",
        ["business/wages.lua Wages.collect"] = "draft.bank Record.post",
        ["business/closing.lua Closing.close"] = "Record.post",
        ["business/closing.lua empty"] = "account.balance",
        ["jobs/funds.lua move"] = "draft.bank Record.post",
        ["jobs/funds.lua person"] = "draft.bank Record.post",
        ["jobs/funds.lua changes.transfer"] = "Record.post Record.post",
        ["jobs/company.lua changes.order"] = "Flows.during Record.post",
    },
    ["a line in the cash book without money"] = {
        ["accounts/init.lua Accounts:forfeit"] = "Record.post",
        ["business/bills.lua Bills.issue"] = "Record.post",
        ["business/bills.lua Bills.revoke"] = "Record.post",
        ["business/wages.lua Wages.promise"] = "Record.post",
        ["jobs/funds.lua changes.waive"] = "Record.post",
    },
    ["only counts money"] = {
        ["handover/account.lua Account.note"] = "{cash} entry.cash",
        ["economy/booking.lua sources"] = "notes[source]",
        ["treasury/book.lua copied"] = "copy[source]",
        ["treasury/book.lua add"] = "flows[source]",
        ["treasury/book.lua Book.decode"] = "flows[source]",
        ["treasury/ledger.lua change"] = "notes[source]",
        ["treasury/ledger.lua Ledger:circulation"] = "{cash}",
        ["treasury/service.lua add"] = "sums[source]",
        ["treasury/worth.lua Worth.read"] = "{cash} {cash}",
    },
    ["an amount on the table of a trade, which stays in the wallet until both agree"] = {
        ["trade/side.lua Side.new"] = "{cash}",
        ["trade/side.lua Side:pay"] = "self.cash",
        ["trade/side.lua Side:review"] = "self.cash",
        ["trade/inbox.lua actions.open"] = "{cash}",
        ["trade/inbox.lua actions.table"] = "{cash} {cash}",
    },
    ["a limit or the amount for a new figure"] = {
        ["economy/money.lua -"] = "{cash}",
        ["robbery/ledger.lua -"] = "{cash}",
        ["accounts/record.lua -"] = "{balance}",
    },
    ["what a client shows"] = {
        ["admin/inbox.lua -"] = "{cash}",
        ["labor/admin.lua Admin:send"] = "{cash}",
        ["police/inbox.lua Police.contents"] = "{cash}",
        ["treasury/inbox.lua kinds.now"] = "view.bank view.cash",
        ["treasury/inbox.lua kinds.city"] = "{balance}",
        ["treasury/inbox.lua -"] = "{balance}",
    },
    ["hunger and thirst"] = {["economy/needs.lua advance"] = "e[key]"},
    ["a counter with a cash machine"] = {["economy/places.lua -"] = "shop.bank"},
    ["a draft of a look, a dance or a text"] = {
        ["mend.lua -"] = "draft[key] draft[name]",
        ["settings/init.lua change"] = "draft[key]",
        ["dancing/control.lua record"] = "draft[#draft+1]",
        ["dancing/control.lua undo"] = "draft[#stage.draft]",
        ["editor/init.lua Editor:randomize"] = "draft[row[1]] draft[row[1]] draft[row[1]] draft[field]",
        ["character/swimwear.lua Swimwear.half"] = "worn[source]",
    },
    ["something that leans, slopes or keeps its balance"] = {
        ["character/animation/torso.lua Torso:balance"] = "self.bank self.bank",
        ["vehicles/suspension.lua road"] = "s.bank",
        ["vehicles/suspension/dynamics.lua stops"] = "s.bank",
        ["vehicles/suspension/dynamics.lua integrate"] = "s.bank",
        ["vehicles/tuning/setting.lua Setting.mix"] = "total.balance",
        ["island/roads.lua -"] = "].bank",
        ["tattoos/layers.lua Layers.layout"] = "l.balance",
    },
}

-- The words, strings and signs of a Lua text without its comments, each with its line. `said` has the content of strings.
local function tokens(text)
    local list, lines, said, at, line = {}, {}, {}, 1, 1
    local function count(from, to)
        for _ in text:sub(from, to):gmatch("\n") do line = line + 1 end
    end
    while true do
        local from = text:find("%S", at)
        if not from then return list, lines, said end
        count(at, from - 1)
        local comment = text:sub(from, from + 1) == "--"
        local open = comment and from + 2 or from
        local last, content = text:match("^[%a_][%w_]*()", from), nil
        local bars = not last and text:match("^%[(=*)%[", open)
        if bars then
            content, last = text:match("^%[=*%[(.-)%]" .. bars .. "%]()", open)
        elseif comment then
            last = text:find("\n", from, true) or #text + 1
        elseif text:find("^[\"']", from) then
            last = from + 1
            while text:sub(last, last) ~= text:sub(from, from) do last = last + (text:sub(last, last) == "\\" and 2 or 1) end
            content, last = text:sub(from + 1, last - 1), last + 1
        end
        last = last or text:match("^%d[%w%.]*()", from) or text:match("^[=~<>]=()", from) or text:match("^%.%.%.?()", from)
            or from + 1
        if not comment then
            list[#list + 1], lines[#list + 1], said[#list + 1] = content and '"' or text:sub(from, last - 1), line, content
        end
        count(from, last - 1)
        at = last
    end
end

-- What holds money, whoever it belongs to. A computed field counts if its table usually is an economy record or if its
-- name usually is that of a purse.
local money = {cash = true, bank = true, balance = true}
local purses = {payment = true, source = true, debit = true, credit = true, purse = true}
local records = {draft = true, economy = true, e = true, account = true}
local accounts = {Record = true, Account = true, Accounts = true}
local opens, closes = {["("] = true, ["["] = true, ["{"] = true}, {[")"] = true, ["]"] = true, ["}"] = true}
local blocks, keywords = {["function"] = true, ["if"] = true, ["do"] = true, ["repeat"] = true}, {}
for word in ([[and break do else elseif end false for function goto if in local nil not or repeat return then true until
               while]]):gmatch("%l+") do
    keywords[word] = true
end

-- The start of the brackets that end here.
local function opening(list, index)
    local depth = 0
    for i = index, 1, -1 do
        depth = depth + (closes[list[i]] and 1 or opens[list[i]] and -1 or 0)
        if depth == 0 then return i end
    end
end

-- The money that an assigned variable stands for, if any, and where the variable begins.
local function variable(list, said, last)
    local from, found = last, nil
    if list[last] == "]" then
        from = opening(list, last)
        local simple, name = last == from + 2, list[from - 1]
        local key, fixed = list[from + 1], said[from + 1] or tonumber(list[from + 1])
        if simple and fixed then found = money[fixed] and name .. "." .. fixed
        elseif records[name] or simple and purses[key] then
            found = name .. "[" .. table.concat(list, "", from + 1, last - 1) .. "]"
        end
    elseif money[list[last]] and list[last - 1] == "." then
        found = list[last - 2] .. "." .. list[last]
    end
    while from > 1 do
        local token, before = list[from], list[from - 1]
        local joined = token == "." or token == ":" or before == "." or before == ":"
        if not joined and token ~= "[" and token ~= "(" or keywords[before] then break end
        if closes[before] then from = opening(list, from - 1)
        elseif joined or before:find("^[%w_]") then from = from - 1
        else break end
    end
    return found, from
end

-- Everything in a text that changes money or could, as a list of {name, what, line} with the name of the function around.
-- `named` collects the sources that the text names.
local function scan(text, named)
    local list, lines, said = tokens(text)
    local stack, found = {{name = "-"}}, {}
    local function add(index, what)
        local level = #stack
        while not stack[level].name do level = level - 1 end
        found[#found + 1] = {name = stack[level].name, what = what, line = lines[index]}
    end
    -- The last argument of Flows.change has to be the plain name of a source.
    local function change(index)
        local close, depth = index, 0
        repeat
            close = close + 1
            depth = depth + (opens[list[close]] and 1 or closes[list[close]] and -1 or 0)
        until depth <= 0
        local source = list[index + 1] == "(" and list[close - 2] == "," and said[close - 1]
        if source and Flows[source] then named[source] = true else add(index, "Flows.change without a source") end
    end
    for i, token in ipairs(list) do
        local inside = stack[#stack].bracket == "{"
        local called = list[i - 1] == "." and list[i - 3] ~= "function" and list[i - 2]
        if blocks[token] then
            local stop = i + 1
            while token == "function" and list[stop] ~= "(" do stop = stop + 1 end
            stack[#stack + 1] = {name = stop > i + 1 and table.concat(list, "", i + 1, stop - 1) or nil}
        elseif token == "end" or token == "until" or closes[token] then stack[#stack] = nil
        elseif opens[token] then stack[#stack + 1] = {bracket = token}
        elseif token == "=" and inside then
            local key = said[i - 2] or list[i - 1]
            if (key == "cash" or key == "balance") and list[i + 1] ~= "true" then add(i, "{" .. key .. "}") end
        elseif token == "=" then
            local from, what = i + 1, nil
            repeat
                what, from = variable(list, said, from - 2)
                if what then add(i, what) end
            until list[from - 1] ~= ","
        elseif token == "post" and accounts[called] then add(i, called .. ".post")
        elseif token == "during" and called == "Flows" then
            if list[i + 2] == "{" then named[list[i + 3]] = true end
            add(i, "Flows.during")
        elseif token == "change" and called == "Flows" then change(i)
        elseif token == "rawset" then add(i, token) end
    end
    return found
end

-- The scan notices each of these, also behind other variables and inside of calls.
for text, expected in pairs({
    ["draft.cash = draft.cash + 5"] = "draft.cash",
    ["a, player.economy.bank = b, 7"] = "economy.bank",
    ["player.economy.bank, a = 7, b"] = "economy.bank",
    ["f() draft.bank, draft.cash = g(a, b), 1"] = "draft.cash draft.bank",
    ["draft['cash'] = 1"] = "draft.cash",
    ["e[payment] = e[payment] - price"] = "e[payment]",
    ["wallet[payment] = 0"] = "wallet[payment]",
    ["draft[free and 'cash' or 'bank'] = 0"] = "draft[freeand\"or\"]",
    ["drafts[peer].cash = 1"] = "].cash",
    ["run({act = function() if x then e.cash = 1 end end})"] = "e.cash",
    ["player.economy = {cash = 5, bank = 1}"] = "{cash}",
    ["merge(draft, {['cash'] = 5})"] = "{cash}",
    ["account.balance = 0"] = "account.balance",
    ["accounts:book(key, function(a) return Record.post(a, 5, by, 'x') end)"] = "Record.post",
    ["Flows.change(draft, 'cash', f(1, 2), source)"] = "Flows.change without a source",
    ["Flows.change(draft, 'cash', 5, 'lottery')"] = "Flows.change without a source",
    ["Flows.change(draft, 'cash', 5)"] = "Flows.change without a source",
    ["local change = Flows.change"] = "Flows.change without a source",
    ["Flows.during({shops = 5}, write)"] = "Flows.during",
    ["rawset(draft, 'cash', 5)"] = "rawset",
}) do
    local seen = {}
    for i, entry in ipairs(scan("local function give()\n" .. text .. "\nend", {})) do
        assert(entry.name == "give" and entry.line == 2, text)
        seen[i] = entry.what
    end
    assert(table.concat(seen, " ") == expected, text .. " was read as " .. table.concat(seen, " "))
end

-- And it leaves these alone.
for _, text in ipairs({
    "-- draft.cash = 5", "--[[ draft.cash = 5\n]] a = 1", "say('draft.cash = 5')", "say([[draft.cash = 5]])",
    "say('\\'e.cash = 5')",
    "local cash, bank = e.cash, e.bank", "if e.cash == 5 or e.bank <= 3 then f(e.cash, e.bank) end",
    "list = {e.cash, a = e.bank}", "x = e.cash y = e.bank", "place.stock.bank.seats = 3", "draft.online = 1",
    "Flows.change(draft, 'cash', -f(1, 2), 'shops')",
}) do
    local found = scan(text, {})
    assert(#found == 0, text .. " was read as " .. (found[1] and found[1].what or ""))
end

local function files(directory, visit)
    for _, name in ipairs(assert(os.files(directory), directory)) do
        if name:find("%.lua$") then visit(directory .. "/" .. name) end
    end
    for _, name in ipairs(storage.folders(directory)) do files(directory .. "/" .. name, visit) end
end

local function content(path)
    local file = assert(io.open(path, "rb"))
    local text = file:read("*a")
    file:close()
    return text
end

-- What the scan finds has to be exactly what is allowed.
local places, named, count = {}, {}, 0
local function collect(path)
    count = count + 1
    for _, entry in ipairs(scan(content(path), named)) do
        local key = path:gsub("^games/linden/", "") .. " " .. entry.name
        local place = places[key] or {what = {}, lines = {}}
        places[key], place.what[#place.what + 1] = place, entry.what
        place.lines[#place.lines + 1] = path .. ":" .. entry.line
    end
end
files("engine", collect)
files("games", collect)
assert(count > 1000, "The scan missed most of the source code")
local wrong = {}
for reason, entries in pairs(allowed) do
    for key, what in pairs(entries) do
        local place = places[key]
        if not place then wrong[#wrong + 1] = key .. " no longer needs its permission: " .. reason
        elseif table.concat(place.what, " ") == what then places[key] = nil end
    end
end
for key, place in pairs(places) do
    wrong[#wrong + 1] = ("%s changes %s at %s"):format(key, table.concat(place.what, " "), table.concat(place.lines, " "))
end
table.sort(wrong)
assert(#wrong == 0, "Money needs a source, see Flows.change:\n" .. table.concat(wrong, "\n"))

-- Four sources belong to the ledger itself. Nothing in the list is left over.
local ledger = content("games/linden/treasury/ledger.lua")
for source, text in pairs({opening = '"opening"', welcome = "notes.welcome", unknown = "notes.unknown", estate = "notes.estate"}) do
    named[source] = ledger:find(text, 1, true) ~= nil
end
for _, source in ipairs(Flows) do assert(named[source.id], source.id .. " is not used anywhere") end

-- From here on everything happens in the game. What the books, the city and the records say right now.
local used = {}
local function state(f)
    for _, player in pairs(f.sim.players) do assert(f.sim.profiles:save(player)) end
    local store = f.sim.profiles.store
    local book, sum = store:books(), store:circulation()
    assert(sum.cash + sum.bank + sum.till == Book.net(book.all), "The books differ from the money")
    local data = store:read(City.key)
    local account = data and assert(Accounts.decode(data)) or Accounts.new()
    local firms = 0
    for _, job in pairs(f.sim.world.jobs.list) do
        local firm = f.sim.service.companies:of(job)
        firms = firms + (firm and firm.balance or 0)
    end
    assert(account.balance + firms == sum.till)
    return {flows = Book.copy(book).all, account = account, last = Accounts.last(account), sum = Book.net(book.all)}
end

-- Do something and expect exactly these flows by source, and in the till of the city one line with this sum and purpose.
local function check(f, name, action, flows, till, purpose)
    local before = state(f)
    action()
    local after, sum = state(f), 0
    for _, source in ipairs(Flows) do
        local old, new = before.flows[source.id] or {0, 0}, after.flows[source.id] or {0, 0}
        local cents = flows[source.id] or 0
        assert(new[1] - old[1] == math.max(0, cents) and new[2] - old[2] == math.max(0, -cents),
            ("%s: %s came %d and went %d instead of %d"):format(name, source.id, new[1] - old[1], new[2] - old[2], cents))
        sum, used[source.id] = sum + cents, used[source.id] or cents ~= 0
    end
    assert(after.sum - before.sum == sum and not after.flows.unknown, name)
    assert(after.account.balance - before.account.balance == (till or 0), name .. " left something else in the till")
    assert(after.last - before.last == (till and 1 or 0), name .. " has the wrong number of lines in the cash book")
    local entry = after.account.entries[#after.account.entries]
    assert(not till or entry.cents == till and entry.purpose == purpose, name .. " has the wrong line in the cash book")
end

local s = Scene.new()
local f, sim, world = s.f, s.sim, s.sim.world
local ben, ida = s.ben, s.ida
local function trade(player, action) return player, ("econ %d %s"):format(player.economy.revision, action) end

-- Send a request twice, as after a lost answer. It only counts once.
local function request(name, player, message, flows, till, purpose)
    check(f, name, function()
        f:send(player, message)
        f:send(player, message)
    end, flows, till, purpose)
end

local function ask(player, action, flows, till, purpose)
    request(action, player, select(2, trade(player, action)), flows, till, purpose)
end

-- Somebody new gets the welcome once. Enough for the rest of the day comes from the admin menu.
check(f, "welcome", function() f:join(6, "Jule") end, {welcome = Money.cash + Money.bank})
for _, player in ipairs({ben, ida}) do
    check(f, "admin", function()
        s:change(player, function(e)
            Flows.change(e, "cash", 200000, "admin")
            Flows.change(e, "bank", 20000000, "admin")
        end)
    end, {admin = 20200000})
end

-- Shops, the bank and the pawnbroker.
f:visit(ben, "shop")
ask(ben, "buy water cash", {shops = -Goods.water.price})
ask(ben, "cart shop bank 3905 43210", {shops = -3905})
ask(ben, "cart shop bank 3904 43210", {})
local cash, bank = ben.economy.cash, ben.economy.bank
ask(ben, "deposit 700", {})
assert(ben.economy.cash == cash - 700 and ben.economy.bank == bank + 700)
ask(ben, "withdraw 900", {})
assert(ben.economy.cash == cash + 200 and ben.economy.bank == bank - 200)
f:visit(ben, "threetides")
ask(ben, "buy crowbar cash", {shops = -Goods.crowbar.price})
local bag = Kit.count(ben.economy.pocket, "crowbar") > 0 and ben.economy.pocket or Kit.worn(ben.economy, "back")
ask(ben, "pawn " .. Kit.at(bag, "crowbar"), {pawn = Pawn.price("crowbar")})

-- Money between two figures, in the hand and through the phone.
s:face(ida, ben)
f:send(ben, "offer 4")
f:send(ida, "agree " .. ben.number)
cash, bank = ida.economy.cash, ida.economy.bank
ask(ben, "give " .. ida.number .. " 700", {})
ask(ben, "wire " .. ida.number .. " 800", {})
assert(ida.economy.cash == cash + 700 and ida.economy.bank == bank + 800)

-- Clothes, the service station, a rented car and the locksmith.
local deals = {}
require("tests.faults.services")(deals, s, trade)
local function price(message) return tonumber(message:match(" (%d+) %l+$")) end
local player, message = deals.clothes()
request("clothes", player, message, {clothes = -tonumber(message:match("bank (%d+)"))})
for _, name in ipairs({"fuel", "repair", "breakdown"}) do
    for _, payment in ipairs({"bank", "cash"}) do
        player, message = deals[name]()
        assert(price(message) > 0)
        request(name, player, message:gsub("bank$", payment), {service = -price(message)})
        world.vehicles:leave(ben)
        ben.state.activity = nil
    end
end
player, message = deals.rent()
local rate = Tariff.rate(2)
request("rent", player, message, {rental = -rate.deposit - rate.daily})
ask(ben, "rent return " .. rate.deposit, {rental = rate.deposit})
local _, _, pick = deals.locksmith()
check(f, "locksmith", pick, {locksmith = -Locksmith.price})

-- The police takes the cash to the evidence room and gives it back.
s:put(ben, Scene.field.x, Scene.field.z + 24)
s:face(s.officer, ben)
ben.state.cuffs = 1
cash = ben.economy.cash
request("seize", s.officer, ("police seize %d cash"):format(ben.id), {evidence = -cash})
assert(ben.economy.cash == 0)
request("giveback", s.officer, "file giveback " .. s.police.exhibits.list[1].id, {evidence = cash})
assert(ben.economy.cash == cash)
s.police.bonds:cuff(ben)

-- A call from a booth takes the coins when somebody answers.
local booth, stood = require("games.linden.payphone.booths")[1], {x = ida.x, z = ida.z}
ida.x, ida.z = booth.x, booth.z + 1.1
request("dial", ida, "booth dial " .. ben.number, {})
request("answer", ben, "pick " .. ben.call.key, {phones = -require("games.linden.payphone.terms").price})
request("hang up", ida, "hang " .. ida.call.key, {})
ida.x, ida.z = stood.x, stood.z

-- A parcel for the police station, paid in cash.
local delivery = setmetatable({f = f}, Delivery)
delivery:board(ida)
check(f, "take", function() delivery:take(ida, "kcpd", "taken kcpd") end, {})
delivery:visit(ida, "kcpd")
request("deliver", ida, "errand deliver", {parcels = Terms.pay})

-- A new car from the dealer goes to a contact for money, and another one to the yard and back.
s:put(ben, Dealers.osttor.x, Dealers.osttor.z)
ask(ben, "car osttor 1 33 " .. Dealers.price(Dealers.osttor, 1), {dealer = -Dealers.price(Dealers.osttor, 1)})
local plate = assert(next(world.deeds.plates))
s:put(ida, ben.x + 0.8, ben.z)
check(f, "offer", function() f:send(ben, ("deal offer %s 120000 %s"):format(ida.number, plate)) end, {})
bank = ben.economy.bank
ask(ida, "deal " .. assert(ida.bid).id, {})
assert(world.deeds.plates[plate].owner == "Ida:0" and ben.economy.bank == bank + 120000)
local deed = world.deeds:issue("Ben:0", 2, Tuning.stock, Condition.new, "osttor")
local fee = Transfer.quote(Garages.osttor, Lots.civic)
ask(ben, ("haul civic %d %s"):format(fee, deed.plate), {}, fee, "Überführung " .. deed.plate)
deed = world.deeds:issue("Ben:0", 2, Tuning.stock, Condition.new, Impound.id)
world.deeds:impound(deed, "parken", false)
s:put(ben, Impound.x, Impound.z)
fee = Impound.reasons.parken.fee
ask(ben, ("redeem %d %s"):format(fee, deed.plate), {}, fee, "Abschlepphof " .. deed.plate)

-- A fine, and a fine that somebody cannot pay.
local tickets = sim.service.records.tickets
local ticket = tickets:issue(ben.number, {raub = 1}, 0, "Mira", s.chief.number)
ask(ben, "fine " .. ticket.id, {}, ticket.cents, City.fine:format(ticket.id))
assert(ticket.paid)
ticket = tickets:issue(s.officer.number, {raub = 1}, 0, "Mira", s.chief.number)
ticket.cents = s.officer.economy.bank + 1
ask(s.officer, "fine " .. ticket.id, {})

-- A flat for a month and another one on top.
Stock.all()
local function doorstep()
    for _, building in ipairs(Stock.all()) do
        for _, unit in ipairs(building.units) do
            for _, door in ipairs(Storeys.get(world.objects, building, unit.level).doors) do
                if door.unit == unit and door.closer then
                    local side = door.swing > 0 and -1 or 1
                    ben.state.floor = door.floor
                    s:put(ben, door.x + side * door.sin, door.z + side * door.cos)
                    if Access.flat(world, ben) == unit then return unit end
                end
            end
        end
    end
end
local unit = assert(doorstep())
ask(ben, ("home %d rent %s"):format(rent(unit), unit.id), {}, rent(unit), "Miete " .. unit.id)
ask(ben, ("home %d extend %s"):format(rent(unit), unit.id), {}, rent(unit), "Miete " .. unit.id)
-- Garages and containers pay into the same till.
for _, store in ipairs({Boxes[1].units[1], Containers[1].units[1]}) do
    ben.z, ben.state.floor = store.z, 0
    if store.nx then ben.x = store.x + store.nx else ben.x, ben.z = Boxes.point(store, 0, 1) end
    ask(ben, ("home %d rent %s"):format(rent(store), store.id), {}, rent(store), "Miete " .. store.id)
    ask(ben, ("home %d extend %s"):format(rent(store), store.id), {}, rent(store), "Miete " .. store.id)
end
ben.state.floor = 0

-- A business of players. Only the wholesaler makes money appear and disappear, and the city gets its share of each sale.
local author = {name = "Ada", account = "Ada"}
local firm = world.jobs:create("Kaffeekontor", 0, author)
local boss = world.jobs:saveRank(firm, nil, {title = "Chef", pay = 0, grade = 1,
    rights = Rights.read("duty,deposit,withdraw,transfer,stock,bill", 0)}, author)
assert(not sim.service.companies:book(firm, function(account) account.company, account.shops.cafe = true, true end))
sim.service.jobs:assign("Ben:0", boss, "Ben", author)
local function manage(name, message, ...)
    check(f, name, function() f:send(ben, ("jobs " .. message):format(firm.id)) end, ...)
    assert(f.inbox[ben.id].jobs.reply.done, name)
end
manage("deposit", "deposit %d 5000", {})
manage("order", "order %d coffee 3", {wholesale = -3 * Shops.wholesale("coffee")})
manage("return", "order %d coffee -1", {wholesale = Shops.wholesale("coffee")})
manage("pay out", "withdraw %d 100", {})
manage("reward", "reward %d 200\t" .. ben.number .. "\tFahrt", {})
manage("transfer", "transfer %d 300\t" .. ida.number .. "\tBlumen", {})
manage("bill", "bill %d 4999\t" .. ida.number .. "\tTorte", {})
assert(require("games.linden.duty").toggle(world, ben, "duty:" .. firm.id))
f:visit(ida, "cafe")
ask(ida, "cart cafe bank 630 020", {}, 63, "Abgabe auf einen Verkauf")
ask(ida, ("invoice %d %d bank"):format(firm.id, sim.service.companies:of(firm).bills[1].id), {}, 499, "Abgabe auf einen Verkauf")
assert(require("games.linden.duty").toggle(world, ben, "duty:" .. firm.id))

-- Ten seconds of work for a wage in cents. The next second is the pay day of this person only.
local chief = s.chief
local function payday(name, scene, player, wage, ...)
    check(scene, name, function()
        player.rank.pay = wage * Money.interval / 10
        scene:advance(wage > 0 and 10 or 0)
        player.rank.pay, player.economy.online = 0, Money.interval - 1
        scene:advance(1)
    end, ...)
end
bank = chief.economy.bank
payday("basic", f, chief, 0, {basic = Money.salary})
payday("salary", f, chief, 30000, {basic = Money.salary}, -30000, "Lohn")
assert(chief.economy.bank == bank + 2 * Money.salary + 30000)

-- A new figure keeps the money of the old one.
ida.resetGranted = true
cash, bank = ida.economy.cash, ida.economy.bank
check(f, "reset", function()
    assert(Characters.request(sim, ida, "reset 30 " .. Holdings.basic(ida.state.look) .. " Ida Ost") == "reset")
end, {})
assert(sim.players[ida.id] ~= ida and sim.players[ida.id].economy.cash == cash and sim.players[ida.id].economy.bank == bank)

-- The money of a dead figure goes once the next one of the account begins.
ida = sim.players[ida.id]
ida.economy.rest, ida.faint = 5, {lying = 0}
check(f, "death", function() assert(sim.service.fates:die(ida, "consent")) end, {})
sim.tick = sim.tick + 30
check(f, "next figure", function() assert(Characters.request(sim, ida, "depart") == "departed") end,
    {estate = -cash - bank, welcome = Money.cash + Money.bank})

-- The project lead: cash for the own figure, and money for the city or from it.
local admin, lead = AdminFixture()
local function till() return admin.sim.service.accounts:open(City.key) end
local function manage(name, message, flows, sum, purpose)
    check(admin, name, function()
        admin:admin(lead, message)
        admin:admin(lead, message)
    end, flows, sum, purpose)
end
check(admin, "cash", function()
    local grant = ("cash %d 4200"):format(lead.economy.revision)
    admin:admin(lead, grant, "paid")
    admin:admin(lead, grant, "changed")
end, {admin = 4200})
manage("grant", ("money grant %d 5000"):format(City.mark(till())), {grant = 5000}, 5000, "Zuschuss")
manage("withdrawal", ("money grant %d -2000"):format(City.mark(till())), {grant = -2000}, -2000, "Entnahme")
manage("overdraft", ("money grant %d -3001"):format(City.mark(till())), {})

-- The city has less than the minimum, so the rest of that comes into being. Then it has nothing, and then it pays the rest.
Scene.shift(lead, 5)
payday("minimum", admin, lead, 25000, {basic = Money.salary, minimum = Tax.minimum - 3000}, -3000, "Lohn")
payday("empty", admin, lead, 0, {basic = Money.salary, minimum = Tax.minimum})
manage("refill", ("money grant %d 90000"):format(City.mark(till())), {grant = 90000}, 90000, "Zuschuss")
payday("rest", admin, lead, 0, {basic = Money.salary}, -5000, "Lohn")

-- Only these two never came up: the count of an older server, see treasury.ledger, and what nobody can explain.
for _, source in ipairs(Flows) do
    assert(used[source.id] or source.id == "opening" or source.id == "unknown", source.id .. " was never booked")
end
s:close()
print(("PASS treasury.sources | %d files without hidden money, every way to pay booked once under its name"):format(count))
