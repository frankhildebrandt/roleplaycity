assert(not arg[1] and not net and not os.getenv("RPC_PROFILES") and not os.getenv("RPC_ROSTER"),
    "Bitte mit python3 examples/klint/spielabend.py starten.")
package.path = "./?.lua;./?/init.lua"
clock = {now = os.clock, unix = os.time}

local Fixture = require("tests.economy.fixture")
local Cart = require("games.linden.economy.cart")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Route = require("examples.klint.route")
local f = Fixture.new()
local guests = {}

local function choose(prompt, options)
    while true do
        io.write(prompt, "  > ")
        io.flush()
        local answer = io.read()
        if not answer or answer == "q" then
            print("Probe beendet.")
            os.exit(0)
        end
        if options[answer] then return options[answer] end
        print("Bitte eine der angezeigten Ziffern wählen oder q zum Beenden.")
    end
end

local function order(p, site)
    local stock = Places[site].stock
    local menu, options = {}, {["0"] = "skip"}
    for i, id in ipairs(stock) do
        local item = Goods[id]
        menu[i] = ("[%d] %s (%s)"):format(i, item.name, Money.format(item.price))
        options[tostring(i)] = id
    end
    print(table.concat(menu, "   ") .. "   [0] Nichts")
    return choose(p.name .. " · Barzahlung", options)
end

-- Only order at the actual counter. Finish the snack and water before the next stop.
local function counter(p, site)
    f:action(p, "view", "ready")
    assert(f.inbox[p.id].economy.here == site)
    local id = site == "aftercut" and "water" or order(p, site)
    if id == "skip" then return end
    local before = p.economy
    local e = f:action(p, Cart.order(site, {[id] = 1}, "cash"), "bought")
    assert(e.cash == before.cash - Goods[id].price and e.pocket[id] == (before.pocket[id] or 0) + 1)
    assert(f.store:read(p.name) == f.sim.game.profile.encode(p))
    print(p.name .. " · " .. Goods[id].name .. " · übrig " .. Money.format(e.cash))
    if site == "cafe" or site == "aftercut" then f:action(p, "use pocket " .. id, "used") end
end

local function club(id, line)
    for i = 2, 1, -1 do
        local guest = guests[i]
        if line then
            guest:leave("aftercut")
            guest:change(line)
        else
            guest:aftercut()
        end
        guest:bar(id)
    end
    assert(guests[1].player.seatObject ~= guests[2].player.seatObject)
    print(Places[id].name .. " · Zwei Plätze an der Theke")
    for _, guest in ipairs(guests) do counter(guest.player, id) end
    for _, guest in ipairs(guests) do guest:dance(id) end
    for _ = 1, 130 do f.sim:step() end
    assert(guests[1].player.dance and guests[2].player.dance)
    print("Jule und Finn tanzen zusammen.")
end

print("Klint · Offline-Probe für zwei am selben Terminal · q beendet die Probe")
for i, name in ipairs({"Jule", "Finn"}) do
    assert(not f.store:read(name))
    local p = f:join(i, name)
    assert(p.created and not p.restored and f.sim.game.location(f.sim.world, p) == "Lindenkai")
    guests[i] = Route.new(f.sim, p)
    print(p.characterName .. " · Lindenkai · " .. Money.format(p.economy.cash))
end
for _, guest in ipairs(guests) do guest:cafe() end
assert(guests[1].player.seatObject ~= guests[2].player.seatObject)
print("Café Linde · Am selben Tisch. Was möchtet ihr vor der Fähre essen oder trinken?")
for _ = 1, 10 do f.sim:step() end
for i = 2, 1, -1 do
    guests[i]:cafeCounter()
    counter(guests[i].player, "cafe")
    guests[i]:ferry()
end
print("Südhafen · Mit der Fähre nach Mist Wharf")
if not Places.aftercut then
    print("Dieser Stand enthält die Clubs noch nicht. Die Probe endet in Mist Wharf.")
    return
end
print("05 → Ravenmere Park · Im Aftercut gibt es für beide ein Mineralwasser.")
club("aftercut")
print("05 → Klint Central · An welchem Steig geht es weiter?")
local line = choose("[2] 02 Crown Point → Velvet Finch   [3] 03 Slate Row → Ruby Rooms", {["2"] = 2, ["3"] = 3})
local id = line == 2 and "velvetfinch" or "rubyrooms"
club(id, line)
for _, guest in ipairs(guests) do guest:leave(id) end
print("Feierabend · Beide sind wieder vor der Tür.")
