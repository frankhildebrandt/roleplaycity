local Catalog = require("games.linden.editor.catalog")
local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Picker = require("games.linden.editor.wardrobe_picker")

-- Captured with Stillwasser, Mond und Sterne and Fächer before the three catalogues grew.
local previous = "d002077VVVVVVOOOOOJZ300000000-00000000000000000G00G3000000000000ma0-30000000000000000000000000000000000000AW_G0-D"
local saved = Look.decode(previous)
assert(saved.shoeCut == 148 and saved.belt == 21 and saved.armwear == 17 and Look.encode(saved) == previous)
local record = Holdings.initial(previous)
assert(Holdings.valid(record))

-- Open or covered fingers are a way of wearing the same pair.
local open = Look.decode(previous)
open.armwear, open.armEnd = 32, 2
local bought = Holdings.add(record, open)
Dressing.set(open, "armwear", 32)
assert(open.armEnd == 2)
local worn = Look.decode(previous)
Dressing.set(worn, "armwear", 32)
assert(worn.armEnd == 3 and Holdings.accept(bought, saved, worn))

local function browse(code, section, brand)
    local rows = Catalog.rows(5, section)
    local picker = Picker.new(Look.decode(code), rows[1], rows.view)
    picker:arrange("brands")
    for i, group in ipairs(picker.groups) do
        if group.brand == brand or group.name == brand then
            local shops = brand == "Seifenlot" or brand == "Flohgold"
            assert(group.name == (shops and "Betriebe" or brand == "Abendmode" and brand or "Viertel"))
            picker:filter(i)
            return picker
        end
    end
end

-- Trial, undo and redo must leave the player untouched until the server accepts the outfit.
local function fitting(p, section, brand, field, first, count)
    local code, cash, bank = p.state.look, p.economy.cash, p.economy.bank
    local picker = assert(browse(code, section, brand))
    assert(#picker.ids == count)
    local sim = {tick = p.nextEdit or 0, profiles = {}}
    for i = 1, count do
        local cut, owned = first + i - 1, p.closet
        assert(not Holdings.has(owned, field, cut))
        local before = picker.draft[field]
        picker:choose(i)
        local trial = Look.encode(picker.draft)
        assert(picker.draft[field] == cut and picker:chosen() == picker.ids[i])
        if field == "armwear" and cut >= 23 then assert(picker.draft.armEnd == 3) end
        picker.history:step(picker, true)
        assert(picker.draft[field] == before)
        picker.history:step(picker, false)
        assert(Look.encode(picker.draft) == trial and p.state.look == code)
        assert(not Game.characters.equip(p, trial))
        owned = Holdings.add(owned, picker.draft)
        p.closet = owned
        sim.profiles.save = function() return false end
        assert(Game.characters.request(sim, p, "ch:" .. trial) == "error")
        assert(p.state.look == code and p.closet == owned)
        sim.tick = p.nextEdit
        sim.profiles.save = function(_, player) return Game.profile.encode(player) end
        assert(Game.characters.request(sim, p, "ch:" .. trial) == "saved")
        sim.tick = p.nextEdit
        assert(p.economy.cash == cash and p.economy.bank == bank)
        assert(Holdings.has(p.closet, field, cut))
        assert(Game.characters.equip(p, code) and Game.characters.equip(p, trial))
        assert(Game.characters.equip(p, code))
    end
end

return function(world)
    for body = 1, 2 do
        local p = Game.spawn(1, "Local")
        saved.body = body
        p.created, p.characterName, p.characterAge = true, "Mika", 31
        p.state.look, p.closet = Look.encode(saved), record
        if body == 2 then p.economy.cash, p.economy.bank = 0, 0 end
        fitting(p, 4, "Klinkertritt", "shoeCut", 149, 6)
        fitting(p, 25, "Sielschloss", "belt", 22, 5)
        fitting(p, 26, "Stichlot", "armwear", 18, 5)
        fitting(p, 26, "Abendmode", "armwear", 23, 9)
        fitting(p, 25, "Flohgold", "belt", 27, 2)
        fitting(p, 26, "Seifenlot", "armwear", 32, 1)
        local look = Look.decode(p.state.look)
        look.shoeCut, look.belt = 154, 26
        for _, cut in ipairs({22, 31, 32}) do
            if cut == 32 then look.belt = 28 end
            Dressing.set(look, "armwear", cut)
            assert(Game.characters.equip(p, Look.encode(look)))
            local nextPlayer = Game.spawn(2, "Local")
            assert(Game.profile.restore(world, nextPlayer, {}, assert(Game.profile.encode(p)), Game.radius))
            assert(Holdings.same(nextPlayer.closet, p.closet) and nextPlayer.state.look == p.state.look)
            assert(Game.characters.equip(nextPlayer, Look.encode(saved)))
        end
    end
    print("PASS quarter, gala and shops | both rigs, 28 fittings, rollback and profile restore")
end
