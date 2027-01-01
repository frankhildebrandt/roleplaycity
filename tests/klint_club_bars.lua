if not ... then
    package.path = "./?.lua;./?/init.lua;" .. package.path
    clock = clock or {now = os.clock, unix = os.time}
end
local Kit = require("tests.luggage")
local Cart = require("games.linden.economy.cart")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Market = require("games.linden.economy.ui.market")
local Pace = require("tests.pace")
local Places = require("games.linden.economy.places")
local Plan = require("games.linden.klint.plan")
local Record = require("games.linden.economy.record")
local Shell = require("games.linden.klint.clubs.shell")
local Sites = require("games.linden.klint.clubs.sites")

-- Approach each stool from the aisle. Leave the centre behind each bar free for the bartender. Ruby Rooms has staff doors.
local routes = {
    rubyrooms = {
        drink = "spirit", unavailable = "coffee", stock = "beer spirit water",
        stools = {{-2.2,-1.94}, {-2.2,-3.2}, {-2.2,-4.46}},
        bar = {{-2.2,-5.5}, {-2.2,-6.1}, {-5.5,-6.1,"use"}, {-5.5,-3.9}, {-5.5,-2.6}},
        decks = {{1.6,-5.5}, {1.6,-3.42,"use"}, {3.45,-3.42}, {3.45,-4.55}, {5.4,-4.55}}, edge = {{-2.2,-5.5}},
        aisle = 2, entrance = {{0,-1.5}, {-0.92,-1.9}, {-0.92,-3.42}, {1.6,-3.42}, {1.6,-5.5}, {-2.2,-5.5}},
        service = {{1.85,-13.5}, {3.6,-13.5}, {3.6,-24.4}, {0,-24.4}},
    },
    aftercut = {
        drink = "beer", unavailable = "spirit", stock = "water beer",
        stools = {{-2.72,-3}, {-2.72,-4.2}, {-2.72,-5.4}, {-2.72,-6.6}},
        bar = {{-5.46,-1.2}, {-5.46,-3.96}}, decks = {{5.95,-5}, {5.95,-10}}, edge = {{-3.1,-1.75}},
    },
    velvetfinch = {
        drink = "coffee", unavailable = "beer", stock = "coffee spirit water",
        stools = {{-2.67,-12.88}, {-4.05,-12.88}, {-5.43,-12.88}},
        bar = {{-3.21,-15.71}}, decks = {{5.6,-11.5}, {5.6,-9}}, edge = {{-1.78,-13.85}},
    },
}

local function guide(site, route)
    local place = assert(Places[site.id])
    assert(place.name == site.name and table.concat(place.stock, " ") == route.stock)
    local rows = {}
    function rows:add(name) self[#self+1] = name end
    Market.guide(rows, site.id)
    assert(rows[1] == "Unterhaltung · " .. site.name)
    for i, id in ipairs(place.stock) do assert(rows[i+1] == Goods[id].name and Goods[id].price > 0) end
end

local function visit(site, route)
    local f = Fixture.new()
    local p, inbox = f:join(1, "Nora")
    local sim, world = f.sim, f.sim.world
    local o, till = site.origin, Places[site.id]
    local water = Cart.order(site.id, {water = 1}, "cash")
    local function walk(x, z)
        local tx, tz = o.x+x, o.z+z
        for _ = 1, Pace.ticks(tx-p.x, tz-p.z, true) do
            local dx, dz = tx-p.x, tz-p.z
            local d = math.sqrt(dx*dx+dz*dz)
            if d < 0.055 then return sim:input(p, nil) end
            sim:input(p, {x = dx/d, z = dz/d, run = true})
            sim:step()
        end
        error(("%s blocked at %.2f / %.2f towards %g / %g"):format(site.name, p.x-o.x, p.z-o.z, x, z))
    end
    local aisle = route.aisle or 0
    local function follow(path)
        for _, point in ipairs(path) do
            walk(point[1], point[2])
            if point[3] then
                assert(sim:action(p, point[3]), site.name .. " staff door")
                for _ = 1, 60 do sim:step() end
            end
        end
    end
    local function reject(order, status)
        local before, stored = Record.encode(p.economy), f.store:read(p.name)
        f:action(p, order, status)
        assert(before == Record.encode(p.economy) and stored == f.store:read(p.name))
    end
    local function away()
        reject(water, "far")
        assert(inbox.economy.here == "-", site.name)
    end
    local function buy(id, payment)
        local old = p.economy
        local order = Cart.order(site.id, {[id] = 1}, payment)
        local e = f:action(p, order, "bought")
        assert(inbox.economy.here == site.id and Record.encode(e) == Record.encode(p.economy))
        assert(f.store:read(p.name) == Game.profile.encode(p))
        assert(e.revision == old.revision+1 and Kit.count(e.pocket, id) == Kit.count(old.pocket, id)+1)
        assert(e[payment] == old[payment]-Goods[id].price)
        assert(e.cash+e.bank == old.cash+old.bank-Goods[id].price)
    end

    p.x, p.z = Plan.stops[1].x, Plan.stops[1].z
    assert(sim:action(p, "travel:" .. site.id))
    local entrance = assert(world:nearDoor({x=o.x, z=o.z, state={}}, Game.reach))
    assert(p.z > o.z and entrance.id == o.door and world:blocked(entrance.x, entrance.z, Game.radius))
    away()
    walk(0, -1.1)
    assert(world.open[o.door] and Game.location(world, p) == site.name)
    assert(not world:blocked(entrance.x, entrance.z, Game.radius))
    local dx, dz = 1, 0
    if site.id == "velvetfinch" then dx, dz = 0, 1 end
    local x, z = till.x-o.x, till.z-o.z
    if route.entrance then
        follow(route.entrance)
        away()
        walk(-2.2, z)
    else
        walk(0, z+dz*2.5)
        walk(x+dx*2.5, z+dz*2.5)
        away()
        walk(x+dx*2.3, z+dz*2.3)
    end
    assert(Places.at(world, p) == site.id and world:blocked(till.x, till.z, Game.radius))
    p.state.floor = 1
    away()
    p.state.floor = 0

    -- Isolate visibility at a valid distance, even though the permanent walls are farther away.
    local walls = world.grid:at(p.x, p.z).solids
    walls[#walls+1] = {x = (p.x+till.x)/2, z = (p.z+till.z)/2, w = 0.2, d = 0.2, h = 3}
    away()
    walls[#walls] = nil
    local cash = p.economy.cash
    p.economy.cash = Goods.water.price-1
    reject(water, "funds")
    p.economy.cash = cash
    reject("buy " .. route.unavailable .. " bank", "unavailable")
    reject(water:gsub(" %d+ ", " 0 "), "price")
    reject(Cart.order("kneipe", {water = 1}, "cash"), "far")
    buy("water", "cash")
    local before = p.economy.pocket
    p.economy.pocket = Kit.fill("pocket", {water = 15})
    reject(water, "full")
    p.economy.pocket = before
    f:action(p, "use " .. Kit.at(p.economy.pocket, "water"), "used")
    assert(Kit.count(p.economy.pocket, "water") == 1 and p.economy.thirst == 0)

    local seen = {}
    for i, spot in ipairs(route.stools) do
        walk(unpack(spot))
        assert(Places.at(world, p) == site.id, site.name .. " standing " .. i)
        local action, seat = Game.interaction(world, p, sim.players)
        assert(action == "sit" and seat.object.shape.id == "kneipe_barhocker" and not seen[seat])
        seen[seat] = true
        assert(sim:action(p, "use") and p.state.sitting)
        f:action(p, "view", "ready")
        assert(inbox.economy.here == site.id, site.name .. " seated " .. i)
        if i == 1 then buy(route.drink, "bank") end
        assert(sim:action(p, "use") and not p.state.sitting)
    end
    if route.entrance then walk(-2.2, -5.5) end
    walk(aisle, route.entrance and -5.5 or route.stools[#route.stools][2])
    away()

    for _, path in ipairs({route.bar, route.decks, route.edge}) do
        walk(aisle, path[1][2])
        follow(path)
        if path == route.bar then assert((p.x-till.x)^2+(p.z-till.z)^2 < 2.4^2) end
        away()
        for i = #path-1, 1, -1 do walk(path[i][1], path[i][2]) end
        walk(aisle, path[1][2])
    end
    if route.service then follow(route.service) end
    local wc = -1.84-Shell.seam(site)
    walk(0, wc)
    walk(0.67, wc)
    local action, door = Game.interaction(world, p, sim.players)
    assert(action == "open" and door.object.shape.id == site.id.."_wctuer" and sim:action(p, "use"))
    for _ = 1, 60 do sim:step() end
    walk(2.2, wc)
    assert(sim:action(p, "use") and not world.open[door.id])
    for _ = 1, 60 do sim:step() end
    walk(4.1, wc-0.91)
    away()
    walk(2.72, wc-1.3)
    assert(sim:action(p, "use") and p.state.sitting and p.seatObject.shape.id == "polizei_wc")
    away()
    assert(sim:action(p, "use") and not p.state.sitting)
end

assert(#Sites == 3)
for _, site in ipairs(Sites) do
    guide(site, routes[site.id])
    visit(site, routes[site.id])
end
print("Klint · 3 club counters, 10 bar stools and server-checked drink orders")
