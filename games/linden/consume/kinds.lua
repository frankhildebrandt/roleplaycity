-- How people use things up. Each kind is one movement and "times" tells how often an article repeats it, so a larger
-- portion takes longer. All four parts of a movement are in seconds: "rise" to the mouth, "stay" there, "sink" and "rest"
-- until the next one. "both" takes two hands. "verb" completes the line on the screen.
local Kinds = {
    bottle = {rise = 0.7, stay = 1.3, sink = 0.6, rest = 0.4, verb = "trinkst", times = {water = 4, beer = 4, spirit = 3}},
    cup = {rise = 0.6, stay = 0.9, sink = 0.5, rest = 0.5, verb = "trinkst", times = {coffee = 3}},
    straw = {rise = 0.5, stay = 1.5, sink = 0.5, rest = 0.5, verb = "trinkst", times = {cola = 3}},
    snack = {rise = 0.5, stay = 0.5, sink = 0.5, rest = 1.0, verb = "isst",
             times = {apple = 4, pastry = 4, bread = 4, burger = 5}},
    plate = {rise = 0.6, stay = 0.5, sink = 0.6, rest = 0.8, both = true, verb = "isst",
             times = {fries = 5, stew = 6, moewenrot = 6, deichgruen = 6, sturmflut = 7, leuchtfeuer = 7}},
    smoke = {rise = 0.9, stay = 1.6, sink = 0.9, rest = 2.6, verb = "rauchst", times = {haze = 8}},
    salve = {rise = 0.5, stay = 3.5, sink = 0.5, rest = 0.5, verb = "benutzt", times = {salve = 1}},
    patch = {rise = 0.7, stay = 1.8, sink = 0.5, rest = 0.5, verb = "benutzt", times = {tiefblau = 1}},
    drops = {rise = 0.8, stay = 2.0, sink = 0.6, rest = 0.6, verb = "nimmst", times = {seeruh = 1}},
    -- Everything without an entry of its own is swallowed like a tablet.
    pill = {rise = 0.6, stay = 0.7, sink = 0.6, rest = 1.1, verb = "nimmst",
            times = {spark = 1, tide = 1, tablets = 1, antibiotic = 1, windstille = 1}},
}
for _, pack in ipairs(require("games.linden.economy.cigarettes")) do Kinds.smoke.times[pack.id] = 10 end

local meals = {}
for name, kind in pairs(Kinds) do
    kind.name, kind.cycle = name, kind.rise + kind.stay + kind.sink + kind.rest
    for id, times in pairs(kind.times) do meals[id] = {kind = kind, times = times, seconds = times * kind.cycle} end
end

-- The kind of an article, its repetitions and the seconds they take together.
return function(id)
    if not meals[id] then meals[id] = {kind = Kinds.pill, times = 1, seconds = Kinds.pill.cycle} end
    return meals[id]
end
