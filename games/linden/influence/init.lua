local Catalog = require("games.linden.influence.catalog")
local Influence = {rise = 10, fall = 20, change = 4}
local min, max = math.min, math.max

-- The server withdraws the visible effect early enough for it to fade before the last second of the intoxication.
function Influence.visible(e)
    local kind = e.effect and Catalog[e.effect]
    return kind and e.remaining > Influence.fall and kind.index or nil
end

-- Fade the replicated effect in and out on the client. "influence" is nil for an actor nobody has seen yet, who
-- appears in the middle of the effect, and false for a sober one.
function Influence.advance(actor, time)
    local index, now = actor.state.influence, actor.influence
    if not now then
        if not index then actor.influence = false return end
        now = {kind = Catalog[index], amount = now == nil and 1 or 0, time = time}
        actor.influence = now
    end
    local step = max(0, time - now.time)
    now.time = time
    if now.kind.index == index then
        now.amount = min(1, now.amount + step / (now.kind.rise or Influence.rise))
    else
        local next = index and Catalog[index]
        now.amount = now.amount - step / (next and (next.change or Influence.change) or Influence.fall)
        if now.amount <= 0 then
            if not index then actor.influence = false return end
            now.kind, now.amount = next, 0
        end
    end
    now.weight = now.amount^2 * (3 - 2 * now.amount)
end

-- A slow, irregular swing between -1 and 1. Its two parts do not line up again within an effect.
function Influence.swing(beat)
    return 0.62 * math.sin(beat) + 0.38 * math.sin(1.618 * beat + 1.3)
end

return Influence
