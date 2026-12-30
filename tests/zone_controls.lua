local Dressing = require("games.linden.editor.dressing")
local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Rows = require("games.linden.editor.zone_rows")
local Slots = require("games.linden.editor.slots")

-- Every zone keeps its own dye and material, and the whole drawing survives saving.
local look = Look.neutral()
look.coat, look.coatColor, look.coatPrint = 49, 14, 17
local section = Slots.entry("coat").section
assert(table.concat(Rows.zones(look, section), " ") == "main trim accent metal")
local function ids(zone)
    local list = {}
    for i, row in ipairs(Rows.of(look, section, zone)) do list[i] = row[1] end
    return table.concat(list, " ")
end
assert(ids("main") == "coat coatColor coat.main.cloth coat.main.print")
assert(ids("metal") == "coat coat.metal.color coat.metal.cloth")
assert(Dressing.value(look, "coat.trim.color") == 1 and Dressing.value(look, "coat.trim.cloth") == 1)
Dressing.set(look, "coat.trim.color", 10)
Dressing.set(look, "coat.metal.cloth", 21)
local saved = Look.decode(Look.encode(look))
assert(Dressing.value(saved, "coat.trim.color") == 10 and Dressing.value(saved, "coat.metal.cloth") == 21)

-- Resetting every choice returns to the untouched cut, another cut drops them all.
Dressing.set(saved, "coat.trim.color", 1)
Dressing.set(saved, "coat.metal.cloth", 1)
assert(saved.coatFinish == nil)
Dressing.set(look, "coat", 19)
assert(look.coatFinish == nil)

-- Denim used to be a pattern. It reads as a material, and a print can now lie on top of it.
look.coatPrint = 74
assert(Dressing.value(look, "coat.main.cloth") == 12 and Dressing.value(look, "coat.main.print") == 1)
Dressing.set(look, "coat.main.print", 7)
assert(look.coatPrint == 7 and Finish.decode(look.coatFinish).main.cloth == 12)
Dressing.set(look, "coat.main.cloth", 1)
assert(look.coatFinish == nil and look.coatPrint == 7)

-- Each list offers only what suits the zone.
for _, row in ipairs(Rows.of(look, section, "metal")) do
    if row.allows then assert(row.allows(21) and not row.allows(7)) end
end
for _, row in ipairs(Rows.of(look, section, "main")) do
    if row.allows then assert(row.allows(2) and not row.allows(row[4][74] and 74 or 21)) end
end
look = Look.neutral()
look.coat, look.jacket, look.stockings = 1, 1, 9
assert(#Rows.zones(look, section) == 0 and #Rows.of(look, section, "main") == 1)
assert(#Rows.zones(look, Slots.entry("stockingLength").section) == 0)
