-- Created articles, their pieces in every place and the log through restarts, and a database that has lost some of them.
-- `connect` opens the same database for every run, `lose` removes the articles from a number on and returns the way back.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Fields = require("games.linden.creations.fields")
local Fixture = require("tests.admin.fixture")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local reset = require("tests.creations.reset")

local function form(parts)
    local item = {name = "'; DROP TABLE phones; --", text = "Mit \"Möwe\" \\ $1", grams = 300, w = 2, h = 2, stack = false,
                  sign = "can", color = "blue", state = "open", note = "O'Hara"}
    for key, value in pairs(parts or {}) do item[key] = value end
    return Fields.write(item)
end

return function(connect, lose)
    local store, database, f, p, inbox, service
    local function start()
        reset()
        database = connect()
        f, p, inbox = Fixture(store, database)
        store, service = f.store, f.sim.service
    end
    local function stop()
        for id in pairs(f.sim.players) do f.sim:leave(id) end
        assert(database:flush(5) and database:waiting() == 0)
    end
    local function issue(id, status)
        database:flush(5)
        f:admin(p, ("item %d %s"):format(p.economy.revision, id), status or "added")
    end
    local function cupboard() return service.tenancy.cupboards:of("Test", "cinder-yard/nw1", "container1") end
    local function counted()
        local bag
        service.ground:around(p.x, p.z, 5, function(_, entry) bag = entry.bag end)
        return Carried.count(p.economy, "neuaaa"), Kit.count(cupboard().bag, "neuaaa"), Kit.count(bag, "neuaab")
    end

    -- Two articles: in a pocket, in a container for rent and in a bag on the ground.
    start()
    f:admin(p, "goods new " .. form(), "created")
    f:admin(p, "goods new " .. form({name = "Flugblatt", text = "", grams = 5, w = 1, h = 1, stack = true, sign = "paper", note = ""}), "created")
    p.economy.pocket.slots = {}
    issue("neuaaa")
    local draft, entry = Record.copy(p.economy), cupboard()
    local bag = Bags.copy(entry.bag)
    assert(not Bags.stow(bag, Bags.article("neuaaa")) and not service.tenancy.cupboards:book(p, draft, entry, bag))
    Kit.pack(p.economy, {})
    for _ = 1, 3 do issue("neuaab") end
    f:action(p, "drop " .. Kit.at(p.economy.pocket, "neuaab") .. " worn 3", "moved")
    f:action(p, "drop worn 3 worn 1", "moved")
    f:action(p, "lay worn 1", "laid")
    f:admin(p, "goods edit 2048 1 " .. form({name = "Hafentasse", state = "planned"}), "edited")
    f:admin(p, "goods retire 2049 1", "withdrawn")
    f:action(p, "bind 2 neuaaa", "bound")
    local saved = Record.encode(p.economy)
    stop()

    -- Everything is back before the first profile opens.
    start()
    local function intact()
        local on, home, ground = counted()
        assert(on == 1 and home == 1 and ground == 3)
        assert(Record.encode(p.economy):match("B.*") == saved:match("B.*") and p.economy.quick[2] == "neuaaa")
    end
    intact()
    local item, other = service.creations.register.byIndex[2048], service.creations.register.byIndex[2049]
    assert(item.name == "Hafentasse" and item.text == "Mit \"Möwe\" \\ $1" and item.note == "O'Hara" and item.state == "planned")
    assert(item.grams == 300 and item.w == 2 and not item.stack and item.issued == 1 and item.revision == 2 and not item.retired)
    assert(other.retired and other.stack and other.issued == 3 and item.author == "Test West" and item.account == "Test")
    assert(math.abs(item.at - clock.unix()) < 120 and Goods.neuaaa.name == "Hafentasse" and inbox.created[2].good == Goods.neuaaa)
    issue("neuaab", "retired")
    f:admin(p, "goods edit 2048 2 " .. form({w = 3}), "fixed")
    f:admin(p, "goods log 1 0 0")
    local deeds = {}
    for i, row in ipairs(inbox.creations.log.rows) do deeds[i] = row.deed end
    assert(table.concat(deeds, " ") == "retired changed issued issued issued issued created created", table.concat(deeds, " "))
    f:admin(p, "goods new " .. form({name = "Dritte"}), "created")
    assert(service.creations.register.list[3].index == 2050 and service.creations.register.log.serial == 9)
    issue("neuaac")
    saved = Record.encode(p.economy)
    stop()

    -- A database that knows nothing of them any more. Everybody gets in, and nothing disappears or changes.
    local restore = lose(database, 2048)
    start()
    intact()
    assert(Goods.neuaaa.name == "Unbekannter Gegenstand" and not inbox.created and Carried.count(p.economy, "neuaac") == 1)
    issue("neuaaa", "invalid")
    f:action(p, "buy neuaaa cash", "far")
    -- The log still knows the lost ones, so a new article does not turn their pieces into its own.
    f:admin(p, "goods new " .. form({name = "Vierte"}), "created")
    assert(service.creations.register.list[1].index == 2051 and Goods.neuaac.name == "Unbekannter Gegenstand")
    -- In the meantime something else gets into the way of the lost size.
    local slot = tonumber(Kit.at(p.economy.pocket, "neuaaa"):match("%d+$"))
    assert(not p.economy.pocket.slots[slot + 1])
    p.economy.pocket.slots[slot + 1] = Bags.article("apple")
    saved = Record.encode(p.economy)
    stop()
    restore()
    start()
    intact()
    assert(Carried.fault(p.economy) == "full" and Goods.neuaaa.name == "Hafentasse")
    f:action(p, ("drop pocket %d worn 4"):format(slot + 1), "moved")
    f:action(p, "drop worn 4 pocket 0", "moved")
    assert(not Carried.fault(p.economy) and Kit.count(p.economy.pocket, "apple") == 1)
    stop()
    reset()
end
