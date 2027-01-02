-- The register keeps the former owner of a slipped weapon until somebody takes it over knowingly.
local Bags = require("games.linden.economy.bags")
local Firearms = require("games.linden.police.firearms")
local Kit = require("tests.luggage")
local Scene = require("tests.handover.scene")
local s = Scene.new()
local ben, ida, arms = s.ben, s.ida, s.police.firearms

local entries = {}
s.sim.service.witness = function(entry) entries[#entries + 1] = entry end

local function slip(player, peer, bag, id)
    player.nextSlip, player.state.activity = nil, nil
    s.sim.service:receive(player, ("slip %d %s 0 %s"):format(peer.id, Kit.at(bag, id), id))
    assert(s.f.sent[#s.f.sent][2] == "slip done Pistole", s.f.sent[#s.f.sent][2])
    arms:follow(ben)
    arms:follow(ida)
end

local function registered(entry, owner, holder, state)
    assert(entry.owner == owner.number and entry.state == (state or Firearms.held) and #arms.list == 1)
    assert(#arms:of(holder.number) == (state and 0 or 1) and #arms:owned(owner.number) == (state and 0 or 1))
end

s:put(ben, ida.x, ida.z + 1)
s:stock(ida, {})
s:stock(ben, {pistol = 1})
arms:follow(ben)
local entry = arms.list[1]
slip(ben, ida, ben.economy.pocket, "pistol")
registered(entry, ben, ida)
assert(#entries == 1 and entries[1].items[1].serial == entry.serial)
assert(#arms:of(ben.number) == 0 and #arms:owned(ida.number) == 0)

-- A shot by the unknowing person leads to the former owner.
s.police:shot(ida, require("games.linden.combat.weapons").pistol)
assert(s.police.traces.list[#s.police.traces.list].mark == entry.serial)

-- Moving it between the own bags or onto the ground changes nothing about that.
s:change(ida, function(e)
    Kit.pack(e, {})
    Bags.stow(Kit.worn(e, "back"), table.remove(e.pocket.slots, 1) or Bags.article("pistol"))
    e.pocket = Kit.fill("pocket", {})
end)
arms:follow(ida)
registered(entry, ben, ida)
local draft = require("games.linden.economy.record").copy(ida.economy)
local laid, entries = Kit.worn(draft, "back"), arms:entries(ida, draft)
arms:hand(ida, entries, laid)
assert(entry.state == Firearms.laid and entry.owner == ben.number and entry.bag == laid.key)
arms:hand(ida, {[1] = entry})
registered(entry, ida, ida)

-- Back to its owner it is an ordinary weapon again, and a trade or a seizure closes the matter.
slip(ida, ben, Kit.worn(ida.economy, "back"), "pistol")
registered(entry, ida, ben)
slip(ben, ida, ben.economy.pocket, "pistol")
registered(entry, ida, ida)
assert(entry.bag == "")
slip(ida, ben, ida.economy.pocket, "pistol")
arms:mark({serial = entry.serial}, Firearms.seized)
s:stock(ben, {})
arms:follow(ben)
registered(entry, ida, ben, Firearms.seized)

-- A weapon slipped to somebody else outlives its former owner who starts over, with its number.
arms:pass({serial = entry.serial}, ida)
arms:slip({serial = entry.serial}, ben)
arms:purge(ida.number)
registered(entry, ben, ben)

-- Whoever starts over takes nothing with them that was only slipped to them.
arms:pass({serial = entry.serial}, ida)
arms:slip({serial = entry.serial}, ben)
arms:purge(ben.number)
registered(entry, ida, ben, Firearms.gone)
s:close()
