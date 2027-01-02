local Fields = require("games.linden.creations.fields")
local Game = require("games.linden")
local Scene = require("tests.gamemaster.scene")
local Shelf = require("tests.creations.shelf")
local reset = require("tests.creations.reset")
-- The right of a game master neither creates nor issues articles. During a guest role not even the right of the project
-- leadership does.
reset()
local shelf = Shelf.new()
local s = Scene.new(nil, shelf)
local register = s.sim.service.creations.register
local form = Fields.write({name = "Werbetasse", text = "", grams = 300, w = 1, h = 1, stack = false, sign = "can", color = "blue",
                           state = "open", note = ""})

local function admin(action, status)
    Game.admin.sync(s.server, s:player(1))
    s.f:admin(s:player(1), action, status)
end

-- Ask on every way a client could try. Nothing changes, and there is no answer.
local function refused()
    Game.admin.sync(s.server, s:player(1))
    local item, jobs = register.byIndex[2048], #shelf.jobs
    local revision, issued = item.revision, item.issued
    for _, request in ipairs({"goods new " .. form, "goods edit 2048 1 " .. form, "goods retire 2048 1", "goods restore 2048 1",
        "goods list 1 0 ", "goods log 1 0 0", ("item %d neuaaa"):format(s:player(1).economy.revision)}) do
        for _, way in ipairs({"", "admin ", "direct ", "direct run "}) do
            s:ask(1, way .. request)
            assert(#s:heard(1, "^admin") == 0 and #s:heard(1, "^creations") == 0, way .. request)
        end
    end
    assert(#register.list == 1 and item.revision == revision and item.issued == issued and #shelf.jobs == jobs)
    assert(not s:player(1).admin)
end

s:grant(1, {gamemaster = true, leadership = true})
admin("goods new " .. form, "created")

-- Somebody hidden with both rights still reads the list, but takes no piece.
s:direct("run hide", "started")
s:ask(1, "admin goods list 1 0 ")
assert(#s:heard(1, "^creations list") == 1)
admin(("item %d neuaaa"):format(s:player(1).economy.revision), "busy")
s:direct("stop hide", "ended")

s:grant(1, {gamemaster = true})
assert(s:inbox(1).direction)
refused()
s:grant(1, {gamemaster = true, leadership = true})
s:direct("run role 30 " .. s:player(2).state.look .. " Jonte Ahlers", "started")
refused()
s:direct("stop role", "ended")
admin(("item %d neuaaa"):format(s:player(1).economy.revision), "added")
assert(register.byIndex[2048].issued == 1)
reset()
