-- The server dies at every step of a sale. After the next start the money, the owner and the keys agree, whichever side
-- had already reached the disk. `connect` opens another connection to the same tables for every run of the server.
local Fixture = require("tests.economy.fixture")
local Condition = require("games.linden.replication.condition")
local Profiles = require("engine.profiles")
local Tuning = require("games.linden.vehicles.tuning")
local cents = 1000

return function(connect)
    local directory = os.tmpname()
    os.remove(directory)
    assert(os.ensureDirectory(directory))
    local slips, pair = directory .. "/car-sales.txt", directory .. "/profile-pair.txn"
    local database, f, anna, ben, deeds

    local function start()
        database = connect()
        f = Fixture.new(Profiles.new(directory), database)
        deeds = f.sim.world.deeds
        anna, ben = f:join(1, "Anna"), f:join(2, "Ben")
        if not anna.phone.contacts[ben.phone.number] then
            f:send(anna, "offer 2")
            f:send(ben, "agree " .. anna.phone.number)
        end
        ben.x, ben.z = anna.x + 0.6, anna.z
    end

    local function content(path)
        local file = io.open(path, "rb")
        if not file then return end
        local data = file:read("*a")
        file:close()
        return data
    end

    start()
    local plate = deeds:issue("Anna:0", 2, Tuning.stock, Condition.new, "osttor").plate
    deeds:grant(deeds.plates[plate], "Zoe:0")
    local total = anna.economy.bank + ben.economy.bank

    -- Who owns the car, and who is next.
    local function sides()
        local owner = deeds.plates[plate].owner
        if owner == "Anna:0" then return anna, ben end
        assert(owner == "Ben:0", owner)
        return ben, anna
    end

    local function offer(seller, buyer)
        f:send(seller, ("deal offer %s %d %s"):format(buyer.phone.number, cents, plate))
        assert(buyer.bid, "No offer")
    end

    local function accept(buyer, expected) f:action(buyer, "deal " .. f.inbox[buyer.id].cars.bid.id, expected) end

    -- Sell the car once while `breaks` decides which files still arrive, then start again. `sold` tells what has to be true.
    local function crash(name, breaks, sold)
        local seller, buyer = sides()
        local from, to, sales = seller.name, buyer.name, #deeds.history:of(plate)
        local money = {[from] = seller.economy.bank, [to] = buyer.economy.bank}
        database:flush(5)
        offer(seller, buyer)
        local replace, remove = os.replace, os.remove
        breaks(replace, remove, to)
        local stderr = io.stderr
        io.stderr = {write = function() end}
        pcall(accept, buyer, "paid")
        os.replace, os.remove, io.stderr = replace, remove, stderr
        start()
        seller, buyer = f.sim.players[seller.id], f.sim.players[buyer.id]
        local deed, moved = deeds.plates[plate], sold and cents or 0
        assert(anna.economy.bank + ben.economy.bank == total, name .. ": money is lost")
        assert(seller.economy.bank == money[from] + moved and buyer.economy.bank == money[to] - moved, name .. ": wrong money")
        assert(deed.owner == (sold and to or from) .. ":0", name .. ": wrong owner " .. deed.owner)
        assert(#deeds.history:of(plate) == sales + (sold and 1 or 0), name .. ": wrong history")
        if sold then assert(not next(deed.keys), name .. ": an old key still fits") end
        -- Both sides also agree after the database got the rest, and once more without any slip.
        for _ = 1, 2 do
            assert(database:flush(5))
            f.sim.service.slips:update()
            assert(not content(slips), name .. ": the slip stays")
            start()
            assert(deeds.plates[plate].owner == deed.owner and #deeds.history:of(plate) == sales + (sold and 1 or 0), name)
        end
    end

    local function killed(target)
        return function(replace, _, buyer)
            os.replace = function(from, to)
                if to == (target == "buyer" and f.store:path(buyer) or target) then error("KILLED", 0) end
                return replace(from, to)
            end
        end
    end

    -- Let a slip reach the disk, but never leave it again. Another path fails right away.
    local function stuck(replace, remove, broken)
        local written = false
        os.remove = function(path) return path ~= slips and remove(path) end
        os.replace = function(from, to)
            if to == broken or to == slips and written then return false end
            written = written or to == slips
            return replace(from, to)
        end
    end

    crash("before the slip", killed(slips), false)
    assert(deeds.plates[plate].keys["Zoe:0"], "A sale that failed must not end a key")
    crash("before the payment", killed(pair), false)
    crash("before the profile of the buyer", killed("buyer"), true)
    crash("before the journal is gone", function(_, remove)
        os.remove = function(path) return path ~= pair and remove(path) end
    end, true)
    -- `start` drops the connection, so a change that was not flushed never reaches the database.
    crash("before the database", function() end, true)
    crash("before the slip is gone", function(replace, remove)
        local queue = database.write
        database.write = function(...)
            local job = queue(...)
            database:flush(5)
            return job
        end
        stuck(replace, remove)
    end, true)

    -- A key that the new owner lent before the crash survives the slip.
    local seller, buyer = sides()
    offer(seller, buyer)
    accept(buyer, "paid")
    local slip = assert(content(slips))
    deeds:grant(deeds.plates[plate], "Zoe:0")
    assert(database:flush(5))
    f.sim.service.slips:update()
    assert(not content(slips))
    local file = assert(io.open(slips, "wb"))
    file:write(slip)
    file:close()
    start()
    assert(deeds.plates[plate].keys["Zoe:0"] and deeds.plates[plate].owner == buyer.name .. ":0" and not content(slips))

    -- Without room for a slip nobody pays. A slip whose sale failed never counts later, also if it could not be removed.
    seller, buyer = sides()
    local stderr, replace, remove = io.stderr, os.replace, os.remove
    offer(seller, buyer)
    os.replace = function(from, to) return to ~= slips and replace(from, to) end
    accept(buyer, "error")
    assert(buyer.bid and deeds.plates[plate].owner == seller.name .. ":0" and #f.sim.service.slips.list == 0)
    io.stderr = {write = function() end}
    stuck(replace, remove, pair)
    accept(buyer, "error")
    os.replace, os.remove, io.stderr = replace, remove, stderr
    assert(content(slips), "The slip is stuck")
    f.sim.service.slips:update()
    assert(not content(slips) and deeds.plates[plate].owner == seller.name .. ":0")
    f:send(seller, "deal cancel")

    -- While the database still has to hear about a sale, the car waits for the next one.
    offer(seller, buyer)
    accept(buyer, "paid")
    f:send(buyer, ("deal offer %s %d %s"):format(seller.phone.number, cents, plate))
    assert(not seller.bid and f.inbox[buyer.id].cars.reply.reason == f.inbox[buyer.id].cars.reasons.wait)
    assert(database:flush(5))
    f.sim.service.slips:update()

    -- One readable profile tells what happened. Without any the server does not open, and the slip stays for the next start.
    seller, buyer = sides()
    offer(seller, buyer)
    accept(buyer, "paid")
    slip = assert(content(slips))
    local read = Profiles.read
    local function blind(names)
        Profiles.read = function(self, name)
            if names[name] then return nil, "cannot open profile" end
            return read(self, name)
        end
        local started, message = pcall(Fixture.new, Profiles.new(directory), connect())
        Profiles.read = read
        return started, message
    end
    local started, message = blind({Anna = true, Ben = true})
    assert(not started and message:find("car%-sales.txt") and content(slips) == slip)
    for name in pairs({Anna = true, Ben = true}) do
        assert(blind({[name] = true}))
        assert(content(slips) == slip, "The sale is paid, but the database has not heard of it")
    end
    start()
    assert(deeds.plates[plate].owner == buyer.name .. ":0" and anna.economy.bank + ben.economy.bank == total)

    assert(database:flush(5))
    f.sim.service.slips:update()
    for _, name in ipairs({"Anna", "Ben"}) do os.remove(f.store:path(name)) end
    os.remove(directory)
end
