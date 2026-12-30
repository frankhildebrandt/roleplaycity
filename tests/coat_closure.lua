local Characters = require("games.linden.character.service")
local Closure = require("games.linden.editor.coat_closure")
local Coat = require("games.linden.character.coat_motion")
local Dressing = require("games.linden.editor.dressing")
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Ownership = require("games.linden.character.ownership")

local fixed = {[60] = true, [62] = true, [64] = true, [69] = true, [70] = true, [74] = true,
              [85] = true, [90] = true, [101] = true, [105] = true, [111] = true, [112] = true, [116] = true,
              [128] = true, [139] = true}

for cut, pattern in pairs(require("games.linden.character.klint_coats")) do
    fixed[cut] = not pattern.fastening
end

local function owner(look, id)
    local player = Game.spawn(id or 1, "Test")
    player.created, player.state.look = true, Look.encode(look)
    Characters.join(player)
    return player
end

-- Toggle only the last field, including on an unexpanded classic outfit.
local function fitting(slot, cut)
    local look = Look.neutral()
    look[slot] = cut
    local actor = owner(look)
    local code, owned = actor.state.look, actor.wardrobe
    assert(Closure.choice(look) == 2 and Ownership.has(owned, "coatClosure", 2))
    Dressing.set(look, "coatClosure", 2)
    assert(Closure.choice(look) == 1 and Characters.equip(actor, Look.encode(look)))
    local saved = Look.decode(actor.state.look)
    assert(saved.coatClosure == 2 and actor.wardrobe == owned)
    Dressing.set(saved, "coatClosure", 1)
    assert(Look.encode(saved) == code and Characters.equip(actor, code))
end

for cut = 54, Look.limits.coat do
    local look = Look.neutral()
    look.coat = cut
    if fixed[cut] then
        local actor = owner(look)
        assert(not Closure.label(look))
        Closure.toggle({draft = look})
        look.coatClosure = 2
        assert(not Characters.equip(actor, Look.encode(look)))
    else
        fitting("coat", cut)
    end
end
for cut = 2, 4 do fitting("jacket", cut) end
for cut = 2, 3 do fitting("outfit", cut) end

-- A free switch cannot grant another cut, close a hidden layer or alter another player.
local look = Look.neutral()
look.coat, look.outfit, look.top = 54, 8, 23
local actor, other = owner(look), owner(look, 2)
local before = actor.state.look
local sim = {tick = 10, players = {actor, other}}
local function request(change)
    sim.tick = sim.tick + 10
    return Characters.request(sim, actor, "ch:" .. Look.encode(change))
end
look.coatClosure, look.coat = 2, 79
assert(request(look) == "denied" and actor.state.look == before)
look.coat = 54
local wardrobe = actor.wardrobe
actor.wardrobe = Ownership.initial(Look.encode(Look.neutral()))
assert(request(look) == "denied" and actor.state.look == before)
actor.wardrobe = wardrobe
actor.state.duty = 1
assert(request(look) == "denied")
actor.state.duty = nil
for _, field in ipairs({"costume", "swim"}) do
    look[field] = 2
    actor.wardrobe = Ownership.add(actor.wardrobe, look)
    assert(not Outfit.fastening(look) and request(look) == "denied")
    look[field] = 1
end
look.coat = 1
assert(request(look) == "denied")
look.coat = 54
local owned = actor.wardrobe
sim.profiles = {save = function() return false end}
assert(request(look) == "error" and actor.state.look == before and actor.wardrobe == owned)
sim.profiles = nil
assert(request(look) == "saved" and other.state.look == before and actor.state.look == Look.encode(look))
Dressing.set(look, "coatColor", 3)
Dressing.set(look, "top", 20)
assert(look.coatClosure == 2)
Dressing.set(look, "costume", 2)
assert(look.coatClosure == 1 and not Closure.choice(look))

-- Observe the replicated choice during a step and reverse while the front is moving.
local function transition(body, cut)
    local worn = Look.neutral()
    worn.coat, worn.body = cut, body
    local batch, parts = {}, {coat = 7, underCoat = {5}}
    function batch:fasten(index, amount, top, bottom)
        if index == 5 then
            assert(self.amount == -amount and self.top == top and self.bottom == bottom)
            self.inner = amount
            return
        end
        assert(index == 7 and amount >= 0 and amount <= 1)
        self.amount, self.top, self.bottom = amount, top, bottom
    end
    local arm = {upper = 0.29, lower = 0.24, shoulder = {0.19, 1.45, -0.02}, reach = function(_, goal) return goal end}
    local motion = {arms = {keys = {arm = arm}}, belly = 0}
    local coat = Coat.new(parts, worn, nil, 0)
    coat:update(batch, motion, 0, {})
    worn.coatClosure = 2
    coat = Coat.new(parts, worn, coat, 1)
    coat:update(batch, motion, 1.45, {})
    local progress, grip = coat.amount, coat.reach
    assert(progress > 0 and progress < 1 and grip == 1 and motion.arms.fastening == coat)
    assert(batch.inner == -progress)
    assert((batch.bottom < 0) == (coat.pattern.zip == true))
    assert((batch.top < 0) == (coat.pattern.diagonal == true))
    worn.coatClosure = 1
    coat = Coat.new(parts, worn, coat, 1.45)
    coat:update(batch, motion, 1.45, {})
    assert(coat.amount == progress and coat.reach == grip)
    coat:update(batch, motion, 1.52, {carry = 1})
    assert(coat.amount < progress and not motion.arms.fastening)
    coat:update(batch, motion, 3, {})
    assert(coat.done and batch.amount == 0 and batch.top == 0 and batch.bottom == 0)
    worn.coatClosure = 2
    coat = Coat.new(parts, worn, nil, 3)
    coat:update(batch, motion, 3, {})
    assert(coat.done and batch.amount == 1 and not motion.arms.fastening)
end

for body = 1, 2 do
    for _, cut in ipairs({54, 67, 79, 104, 106, 107, 108, 109, 110, 113, 114, 115, 117, 118, 119}) do
        transition(body, cut)
    end
    for cut = 120, 145 do
        if not fixed[cut] then transition(body, cut) end
    end
end
