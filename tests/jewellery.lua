local bit = require("bit")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Characters = require("games.linden.character.service")
local Preview = require("games.linden.editor.preview")
local choose = require("tests.jewellery_trial")

-- Captured with the four-choice catalogue, including the adjacent hat, socks, mask and earrings.
local classic = "C002070VVVVVVOOOOOJ00lRbiSR00"
local packed = "C0t2070VVVVVVOOOOOJ00lRbiSR00x-000000000000000000000000c100000000ma00000000000000000000000000000000000000uV0000000000000004"
local inventory = "8101010181110101090c0909030509050303050901030901030509"
assert(Ownership.initial(classic) == inventory and Ownership.valid(inventory))
local slots = {"neck", "wristL", "wristR", "ringL1", "ringL2", "ringL3", "ringL4", "ringL5",
               "ringR1", "ringR2", "ringR3", "ringR4", "ringR5"}
local old = {4, 3, 4, 2, 3, 4, 1, 2, 4, 1, 2, 3, 4}
for _, code in ipairs({classic, packed}) do
    local look = Look.decode(code)
    assert(Look.encode(look) == code and look.hat == 4 and look.socks == 3)
    assert(look.mask == 2 and look.earL == 3 and look.earR == 2)
    for i, key in ipairs(slots) do assert(look[key] == old[i] and Ownership.has(inventory, key, old[i])) end
end

-- Toggle every high bit in turn across all neighbouring groups.
local function roundTrip(base, offset)
    local look = Look.decode(base)
    for flags = 0, 8191 do
        for i, key in ipairs(slots) do look[key] = old[i] + offset + 4 * bit.band(bit.rshift(flags, i-1), 1) end
        local code = Look.encode(look)
        local copy = Look.decode(code)
        assert(#code <= (offset == 0 and 127 or 136) and code:sub(1, 29) == base:sub(1, 29))
        assert(Look.encode(copy) == code and copy.mask == look.mask and copy.socks == look.socks)
        for _, key in ipairs(slots) do assert(copy[key] == look[key], key) end
        assert(copy.coatClosure == look.coatClosure and copy.shoeCut == look.shoeCut)
    end
end
for _, base in ipairs({classic, packed}) do
    roundTrip(base, 0)
    roundTrip(base, 4)
    roundTrip(base, 8)
end

-- Try on the actual shop rows and verify the inventory for each side and finger separately.
local shop = require("games.linden.island.atlas").targets.wind.origin
local yaw = math.rad(shop.yaw)
local function trial(key, cut)
    local draft = Look.decode(classic)
    assert(not choose(draft, key, cut, inventory))
    local picker = assert(choose(draft, key, cut))
    local preview = setmetatable({view = picker.catalogue.view, zoom = 1}, Preview)
    local tried = Look.decode(preview:selection(picker.draft))
    assert(tried[key] == cut and Look.encode(draft) == classic)
    local code = Look.encode(picker.draft)
    local player = {state = {look = classic}, created = true, wardrobe = inventory, x = 0, z = 0,
                    economy = {cash = 46, bank = 130}}
    assert(not Characters.equip(player, code))
    player.x, player.z = shop.x - math.sin(yaw)*3, shop.z - math.cos(yaw)*3
    assert(Characters.equip(player, code))
    local bought = player.wardrobe
    assert(Ownership.valid(bought) and player.economy.cash == 46 and player.economy.bank == 130)
    if key == "eyewear" then picker:arrange("cuts") end
    local group = picker.groups[picker.group]
    if key == "eyewear" then
        local clear = cut == 34 or cut == 35 or cut == 38 or cut == 39 or cut == 42 or cut == 43
            or cut >= 46 and cut <= 48
        assert(group.name:find(clear and "^Klar·" or "^Sonne·"))
    else
        if cut <= 8 then
            assert(#bought == #inventory and group.brand == "Molenbruch")
        else
            assert(#bought > #inventory and bought:sub(1, #inventory) == inventory)
            assert(#group.ids == 4)
            if cut <= 12 then
                assert(group.name == "Revierwechsel" and group.brand == "Lotfaden")
            elseif cut <= 16 then
                assert(group.name == "Herren" and group.brand == "Salzgold")
            else
                assert(key == "neck" and group.name == "Streetwear")
            end
        end
        for i, other in ipairs(slots) do
            assert(Ownership.has(bought, other, old[i]))
            assert(Ownership.has(bought, other, cut) == (key == other))
            assert(picker.draft[other] == (key == other and cut or old[i]))
        end
    end
    player.x, player.z = 0, 0
    assert(Characters.equip(player, classic) and Characters.equip(player, code))
    local profile = assert(Characters.parse(Characters.packet(player, "saved")))
    assert(profile.code == code and profile.owned == bought)
    local closet = assert(choose(draft, key, cut, bought))
    closet:reset()
    assert(closet.draft[key] == 1 and tried[key] == cut)
end

for _, key in ipairs(slots) do
    assert(Look.limits[key] == (key == "neck" and 20 or 16), key)
    for cut = 5, Look.limits[key] do trial(key, cut) end
end
for cut = 34, 51 do trial("eyewear", cut) end
print("PASS jewellery | legacy codes and inventory, 49152 round trips, 178 separate shop trials and grants")
