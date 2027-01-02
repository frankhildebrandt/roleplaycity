local Fields = require("games.linden.creations.fields")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Scene = require("tests.cast.scene")
local Shelf = require("tests.creations.shelf")
local reset = require("tests.creations.reset")
-- The articles of the project leadership belong to the connection: every figure of an account and every guest role knows
-- them from the first moment, and the log names the account behind the figure.
reset()
local s = Scene.new(nil, Shelf.new())
local roles = {team = true, gamemaster = true, leadership = true}

local function admin(action, status)
    Game.admin.sync(s.server, s:player(1))
    s.f:admin(s:player(1), action, status)
end
local function form(name)
    return Fields.write({name = name, text = "", grams = 300, w = 1, h = 1, stack = false, sign = "can", color = "blue",
                         state = "open", note = ""})
end
local function issue() admin(("item %d neuaaa"):format(s:player(1).economy.revision), "added") end

-- The new inbox of the client knows the article before it hears about anything a bag could hold.
local function known(count)
    local told
    for _, entry in ipairs(s.f.sent) do
        if entry[1] == 1 then
            if entry[2]:find("^goods\n") then told = true end
            assert(told or not entry[2]:find("^econ "), entry[2])
        end
    end
    local created = s:inbox(1).created
    assert(told and #created == 1 and created[1].good == Goods.neuaaa and Goods.neuaaa.name == "Werbetasse")
    assert(Kit.count(s:player(1).economy.pocket, "neuaaa") == count)
end

s:grant(1, roles)
admin("goods new " .. form("Werbetasse"), "created")
s:player(1).economy.pocket.slots = {}
issue()
assert(s:figure("new") == nil)
known(0)
local second = s:register("Mila Sand", 41)
assert(#s:inbox(1).created == 1 and Goods.neuaaa.name == "Werbetasse")
issue()
issue()
assert(s:figure("play 1") == nil)
known(1)
assert(s:figure("play 2") == nil)
known(2)

-- Whatever the second figure did stands under the account, like in every other log.
local log = s.sim.service.creations.register.log.list
assert(#log == 4)
for i, entry in ipairs(log) do
    assert(entry.account == "Test" and entry.author == (i < 3 and "Test West" or second.characterName), i)
end

-- A change during a guest role reaches the own figure as well.
s:direct(("run role 52 %s Jonte Ahlers"):format(Holdings.basic(s:player(2).state.look)), "started")
known(0)
s:grant(3, {leadership = true})
Game.admin.sync(s.server, s:player(3))
s.f:admin(s:player(3), "goods edit 2048 1 " .. form("Hafentasse"), "edited")
assert(s:inbox(1).created[1].good.name == "Hafentasse")
s:direct("stop role", "ended")
assert(s:inbox(1).created[1].good.name == "Hafentasse" and Kit.count(s:player(1).economy.pocket, "neuaaa") == 2)
reset()
