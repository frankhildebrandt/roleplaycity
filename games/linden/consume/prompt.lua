local Gamepad = require("games.linden.gamepad")
local Goods = require("games.linden.economy.goods")
local Aid = require("games.linden.aid.prompt")
local kinds = require("games.linden.consume.kinds")

-- Run on between the full seconds of the server.
local function elapsed(inbox, state, now)
    local meal = inbox.meal
    if not meal or meal.id ~= state.consume or math.abs(now - meal.from - state.consumeAge - 0.5) > 1.6 then
        meal = {id = state.consume, from = now - state.consumeAge}
        inbox.meal = meal
    end
    return now - meal.from
end

-- What somebody eats, drinks or smokes, how far they are and how to break off. "above" lifts the box over something else.
return function(view, fonts, above)
    local state, inbox = view.me and view.me.state, view.inbox
    if not state or not inbox or inbox.paused then return end
    if not state.consume then inbox.meal = nil return end
    local meal = kinds(state.consume)
    local text = ("Du %s %s          %s   ·   Abbrechen"):format(meal.kind.verb, Goods[state.consume].name:match("^[^·]*[^· ]"),
                                                               Gamepad.used() and "R3" or "X")
    return Aid.box(fonts, text, 0xf3f2eb, math.min(1, elapsed(inbox, state, clock.now()) / meal.seconds), above)
end
