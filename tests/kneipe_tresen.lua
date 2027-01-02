-- Run with LuaJIT to check every deployed Kuttermond tray and bottle dresser.
if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Objects = require("engine.world.objects")
local Club = require("games.linden.klint.saltlight.site")
local Long = require("games.linden.klint.saltlight.counter")
local world = require("engine.world").new(Game.layout)
local counters, taps, shelves, stock = {}, {}, {}, {}
local groups = {
    kneipe_tresen = counters, kneipe_tresen_kurz = counters, kneipe_zapfanlage = taps, kneipe_regal = shelves,
    kneipe_kaigold = stock, kneipe_roter_priel = stock, kneipe_sanddorn = stock, kneipe_wasserglas = stock,
    shop_wasser = stock,
}
for _, item in ipairs(world.objects.all) do
    local group = groups[item.shape.id]
    if group then group[#group+1] = item end
end

local function relative(base, point)
    local dx, dz = point.x - base.x, point.z - base.z
    return dx*base.c - dz*base.s, dz*base.c + dx*base.s
end

-- The beach club draws one long counter of its own. Its tray runs along the shore like the counter.
local function onLong(b)
    local u, v = Club.locate(b.x, b.z)
    return math.abs(b.y - Club.levels.deck - Long.top) < 1e-5 and math.abs(u - Long.u) + b.d/2 <= Long.half
        and v - b.w/2 >= Long.v1 and v + b.w/2 <= Long.v2
end

-- A tray may straddle a joint. The long edges lose 6 mm to the roundover.
local function tray(tap)
    local b = Objects.volume(tap, tap.shape.bounds)
    local spans = {}
    for _, board in ipairs(counters) do
        local x, z = relative(board, b)
        if math.abs(b.y - board.y - 1.056) < 1e-5 and math.cos(tap.yaw - board.yaw) > .99999
           and z - b.d/2 >= -.444 and z + b.d/2 <= .084 then
            local w = board.shape.bounds.w / 2
            spans[#spans+1] = {-w-x, w-x}
        end
    end
    table.sort(spans, function(a, b) return a[1] < b[1] end)
    local edge = -b.w/2
    for _, span in ipairs(spans) do
        if span[1] <= edge + 1e-5 then edge = math.max(edge, span[2]) end
    end
    local place = Game.location(world, {x = tap.x, z = tap.z, state = {floor = 0}})
    assert((edge >= b.w/2 or onLong(b)) and #tap.shape.colliders == 0, place .. " has an unsupported or solid tray")
    for _, shelf in ipairs(shelves) do
        local x, z = relative(shelf, tap)
        if x*x + z*z < 4.5^2 then assert(z > 0, place .. " has a reversed dresser") end
    end
    return place
end

-- Use the round bottles' diameter even when the labels are turned towards a guest.
local function contents(shelf)
    local count = 0
    for _, drink in ipairs(stock) do
        local x, z = relative(shelf, drink)
        if math.abs(x) < .8 and math.abs(z) < .271 then
            local b = Objects.volume(drink, drink.shape.bounds)
            local radius = math.max(b.w, b.d) / 2
            local height = b.y - shelf.y
            local level = math.floor((height - .98) / .48 + .5)
            local top = .98 + .48*level
            local id = drink.shape.id
            assert(level >= 0 and level <= 3 and math.abs(height - top) < 1e-5, id)
            local side = (level == 0 or level == 3) and .686 or .709
            assert(math.abs(x) + radius < side and z - radius > -.151, id)
            assert(z + radius < (level == 0 and .267 or .106), id)
            assert(height + b.h < (level == 3 and 2.676 or top + .42), id)
            count = count + 1
        end
    end
    return count
end

local places, bottles = {}, 0
for _, tap in ipairs(taps) do places[#places+1] = tray(tap) end
for _, shelf in ipairs(shelves) do bottles = bottles + contents(shelf) end
assert(#taps > 0 and bottles > 0)
print(("Kuttermond · %d trays, %d dressers, %d drinks · %s"):format(
    #taps, #shelves, bottles, table.concat(places, ", ")))
