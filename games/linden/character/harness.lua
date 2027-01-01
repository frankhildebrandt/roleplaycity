-- Thornbuckle cuts harnesses, waist corsets and laced pieces that are worn over other clothes.
local Backstage = require("games.linden.character.backstage")
local Fabrics = require("games.linden.character.fabrics")
local Harness = {}
local bodies, rigs = {"male", "female"}, {}
-- Each series of ten cuts has a library of its own.
local series = {"leather", "gothic", "club"}
local outlines = setmetatable({}, {__mode = "v"})

Harness.cuts = require("games.linden.character.harness_cuts")
Harness.names = {"Ohne Harness"}
for cut, row in pairs(Harness.cuts) do Harness.names[cut] = row[1] end
Harness.finishes = {"Leder", "Lack", "Latex", "Wildleder"}

-- Start both the shop and the tailor from the exact same design. Cut 1 removes the whole layer.
function Harness.design(cut)
    local item = Harness.cuts[cut]
    return {harness = cut, harnessColor = item and item.color or 1, harnessMetal = item and item.metal or 1,
            harnessFinish = item and item.finish or 1}
end

-- Surface 18 keeps the numbers from 301 for these four finishes.
local first = 300

function Harness.worn(look)
    return (look.harness or 1) > 1 and Harness.names[look.harness] ~= nil
        and not look.studio and not look.duty and not Harness.bare(look)
end

local function library(look)
    local pack = series[math.floor((look.harness - 2) / 10) + 1] .. "-" .. bodies[look.body]
    rigs[pack] = rigs[pack] or Backstage.open("assets/characters/harness-" .. pack .. ".glb")
    return rigs[pack]
end

-- Measure the harness on the bare figure. Loose clothes are gathered below it.
function Harness.outline(look, targets)
    local key = table.concat({look.body, look.build, look.fitness, targets.fitKey, look.harness}, ":")
    local outline = outlines[key] or library(look):part("harness" .. look.harness, targets, {})
    outlines[key] = outline
    return outline
end

-- Harnesses belong over clothes. Without any upper garment the figure wears none.
function Harness.bare(look)
    return look.outfit == 8 and (look.top or 1) == 1 and (look.vest or 1) == 1 and (look.dress or 1) == 1
        and (look.costume or 1) == 1 and (look.swim or 1) == 1 and (look.swimTop or 1) == 1
        and ((look.bra or 1) == 1 or look.bra == 17)
end

-- Lay the straps on everything worn so far. A closed coat hides them, an open one presses the knots flat.
function Harness.fit(look, add, parts, targets, upper, layer)
    if upper == "coat" then return end
    local below = {layer}
    targets.strapBed = StrapBed.new(look.body, layer ~= nil)
    for i = 2, #parts do
        targets.strapBed:add(parts[i].mesh)
        below[#below + 1] = parts[i].key
    end
    local color = Fabrics.palette[look.harnessColor] or Fabrics.palette[1]
    local part = add("harness" .. look.harness, Fabrics.texture, 18, color, table.concat(below, "|"), library(look))
    part.accent = Fabrics.palette[look.harnessMetal] or Fabrics.palette[2]
    part.variant = first + (look.harnessFinish or 1)
    targets.strapBed = nil
end

return Harness
