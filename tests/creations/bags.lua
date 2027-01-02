-- No piece of a created article ever makes a profile, a cupboard or a bag unreadable, whatever is known about it.
local Actions = require("games.linden.economy.actions")
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.economy.codec")
local Extras = require("games.linden.creations.extras")
local Fields = require("games.linden.creations.fields")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Space = require("games.linden.economy.space")
local reset = require("tests.creations.reset")
reset()

local function define(index, parts)
    local item = {index = index, name = "Werbetasse", text = "Aus Ton", grams = 300, w = 1, h = 1, stack = false, sign = "box",
                  color = "red", retired = false}
    for key, value in pairs(parts or {}) do item[key] = value end
    return Fields.apply(item)
end

local function copy(e)
    local code = assert(Record.encode(e))
    local again = assert(Record.decode(code), "The profile is locked")
    assert(Record.encode(again) == code, "The profile changed on the way through")
    return again
end

-- Known pieces everywhere on a person, in a nested bag and on the quick bar.
local good = define(2048, {w = 2, h = 2, stack = true})
local e = Record.new()
Bags.stow(e.pocket, Bags.article("neuaaa", 3))
local pack = Kit.pack(e, {apple = 2})
local pouch = Bags.new("shopping")
Bags.stow(pouch, Bags.article("neuaaa", 8))
Bags.stow(pack, pouch)
Kit.wear(e, "left", Bags.article("neuaaa", 1))
e.locker = Bags.new("locker")
Bags.stow(e.locker, Bags.article("neuaaa", 1))
e.quick[1] = "neuaaa"
assert(not Carried.fault(e))
local code = Record.encode(copy(e))
assert(Carried.count(e, "neuaaa") == 12 and Bags.weight(pouch) == 40 + 8 * 300)

-- The same profile on a server that has never heard of the article. It goes back unchanged.
reset()
local stranger = copy(assert(Record.decode(code)))
assert(Record.encode(stranger) == code and Carried.count(stranger, "neuaaa") == 12 and stranger.quick[1] == "neuaaa")
assert(Goods.neuaaa ~= good and Goods.neuaaa.name == "Unbekannter Gegenstand")
local shelf = Bags.new("locker")
shelf.id, shelf.key = "cupboard", "fach"
shelf.slots[1], shelf.slots[2] = Bags.article("neuaaa", 8), Bags.article("neudat", 1)
local text = Codec.encode(shelf)
assert(Codec.encode(assert(Codec.decode(text))) == text)

-- Nobody knew the size, so a thing lies where the article sticks out to. Once the size is back, the profile still opens,
-- every thing keeps its corner and both can be moved apart, but nothing new may be put in the way.
stranger.pocket.slots = {[1] = Bags.article("neuaaa", 8), [2] = Bags.article("apple"), [32] = Bags.article("neuaaa", 1)}
stranger = copy(stranger)
define(2048, {w = 2, h = 2, grams = 30000})
assert(Carried.fault(stranger) == "full")
stranger = copy(stranger)
local map, crowded = Space.map(stranger.pocket)
assert(crowded and map[1] == 1 and map[2] == 2 and map[9] == 1 and map[10] == 1 and map[32] == 32)
local function act(data, expected)
    local draft = copy(stranger)
    local status = Actions.apply(draft, "-", data)
    assert(status == expected, data .. " returned " .. status)
    if status == "moved" then stranger = copy(draft) end
end
act("drop pocket 2 pocket 9", "full")
act("drop pocket 2 pocket 5", "moved")
act("drop pocket 32 pocket 21", "moved")
assert(Space.map(stranger.pocket)[2] == 1 and not select(2, Space.map(stranger.pocket)))
define(2048, {w = 2, h = 2, grams = 100, stack = true})
assert(not Carried.fault(stranger))
-- From here on the usual rules hold again.
act("drop pocket 5 pocket 2", "full")

-- A piece that has grown hides nothing: two things of the fixed list never share a field below it.
define(2048)
local hidden = Record.new()
hidden.pocket.slots = {[4] = Bags.article("apple"), [5] = Bags.article("neuaaa"), [6] = Bags.article("bat"), [13] = Bags.article("apple"),
                       [20] = Bags.article("bread")}
hidden = copy(hidden)
define(2048, {w = 2, h = 2})
hidden = copy(hidden)
assert(Carried.fault(hidden) == "full")
assert(Actions.apply(copy(hidden), "-", "drop pocket 20 pocket 13") == "full")
assert(Actions.apply(hidden, "-", "drop pocket 5 pocket 23") == "moved")
copy(hidden)
-- Whatever can be saved can be read again, in any order of the things.
math.randomseed(171)
local ids, saved = {"apple", "bread", "bat", "crowbar", "neuaaa", "neuaab"}, 0
define(2049, {w = 3, h = 1, grams = 1})
for _ = 1, 4000 do
    local slots = {}
    for _ = 1, math.random(2, 7) do slots[math.random(32)] = Bags.article(ids[math.random(#ids)]) end
    hidden.pocket.slots = slots
    local saves = Record.encode(hidden)
    if saves then saved = saved + 1 assert(Record.decode(saves), "The profile is locked") end
end
assert(saved > 500)
-- A bag from the ground goes into an empty hand, also with a stack of something unknown inside.
reset()
local lifter, sack = Record.new(), Bags.new("shopping")
sack.slots[1] = Bags.article("neuaaa", 3)
assert(require("games.linden.economy.moves").lift(lifter, sack, lifter.worn, 3) == "lifted")
copy(lifter)

-- What is wrong in one container excuses nothing in another one, and nobody can use it to carry more.
define(2048, {w = 1, h = 1, grams = 9000})
local loaded = Record.new()
loaded.locker = Bags.new("locker")
loaded.locker.slots = {[1] = Bags.article("neuaaa"), [2] = Bags.article("neuaab", 3), [3] = Bags.article("apple")}
local fine = Record.new()
fine.locker = Bags.new("locker")
fine.locker.slots = {[1] = Bags.article("neuaaa"), [3] = Bags.article("apple")}
for _, person in ipairs({fine, loaded}) do
    person = copy(person)
    assert((Carried.fault(person) == "full") == (person.locker.slots[2] ~= nil))
    assert(Actions.apply(copy(person), "motel", "drop locker 1 pocket 4") == "heavy")
    assert(Actions.apply(copy(person), "motel", "drop locker 3 pocket 4") == "moved")
end
-- The locker itself stays usable, and the unknown stack can be taken apart.
assert(Actions.apply(copy(loaded), "motel", "drop locker 2 locker 9") == "moved")
assert(Actions.apply(copy(loaded), "motel", "drop locker 2 pocket 0 one") == "moved")
-- Without such articles only the result of a move is checked.
local checks, check = 0, Bags.fault
Bags.fault = function(...) checks = checks + 1 return check(...) end
local plain = Record.new()
plain.pocket.slots = {[1] = Bags.article("apple")}
Kit.pack(plain, {bread = 1})
assert(Actions.apply(plain, "-", "drop pocket 1 pocket 2") == "moved" and checks == 3, checks)
Bags.fault = check
reset()

-- The fixed list stays as strict as before, also beside a created article.
local strict = Record.new()
strict.pocket.slots = {[1] = Bags.article("bread"), [2] = Bags.article("apple"), [20] = Bags.article("neuaaa")}
assert(not Record.encode(strict))
strict.pocket.slots = {[8] = Bags.article("bread"), [20] = Bags.article("neuaaa")}
assert(not Record.encode(strict))
strict.pocket.slots = {[1] = Bags.article("apple", 2), [20] = Bags.article("neuaaa")}
assert(not Record.encode(strict))
strict.pocket.slots = {[20] = Bags.article("neuaaa", 9)}
assert(not Record.encode(strict))
strict.pocket.slots = {[33] = Bags.article("neuaaa")}
assert(not Record.encode(strict))
strict.pocket.slots = {}
for slot = 1, 15, 2 do strict.pocket.slots[slot] = Bags.article("apple") end
for _, slot in ipairs({17, 18, 19, 20, 21}) do strict.pocket.slots[slot] = Bags.article("crowbar") end
assert(not Record.encode(strict), "Heavy things need more than a created article as an excuse")
-- A bag and a stack larger than allowed in the saved text stay broken as well.
assert(not Codec.fill("pocket", "01W09") and not Codec.decode("W0(a,)") and Codec.decode("W08"))

-- Articles of the leadership do nothing and bring no money, until the code gives them something to do.
reset()
define(2049, {name = "Keks", grams = 20})
e = Record.new()
e.pocket.slots, e.hunger = {[1] = Bags.article("neuaab")}, 3000
local function use(data, status, left)
    local draft = copy(e)
    assert(Actions.apply(draft, "threetides", data) == status, data)
    assert(Carried.count(draft, "neuaab") == left, data)
    return draft
end
use("use pocket 1", "inert", 1)
use("risk pocket 1", "inert", 1)
use("pawn pocket 1", "invalid", 1)
use("buy neuaab cash", "unavailable", 1)
e = use("bind 1 neuaab", "bound", 1)
use("quick 1", "inert", 1)
reset()
Extras.neuaab = {food = 20, name = "Haferkeks"}
define(2049, {name = "Keks", grams = 20})
assert(Goods.neuaab.name == "Haferkeks" and Goods.neuaab.meal)
assert(use("use pocket 1", "used", 0).hunger == 1800)
-- The code alone is enough, even before the database has said anything.
reset()
assert(Goods.neuaab.food == 20 and Goods[2049].meal and not Goods.neuaac.food)
Extras.neuaab = nil
reset()
