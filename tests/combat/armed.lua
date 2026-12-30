local Figure = require("tests.animation_figure")
local Weapons = require("games.linden.combat.weapons")
local flat = {height = function() return 0 end}
local rate = 120

local function distance(a, b)
    return math.sqrt((a[1] - b[1])^2 + (a[2] - b[2])^2 + (a[3] - b[3])^2)
end

-- Middle of the closed hand in the axes of the figure.
local function palm(figure, side)
    return {figure:near("middle_01_" .. side)}
end

local function settle(body, state)
    return Figure.new(body, state, flat):run(1, rate)
end

-- Run an attack on the server's rounded countdown and visit every frame.
local function attack(figure, weapon, visit)
    local state, length = figure.player.state, weapon.strike[1]
    state.activity = 6
    for i = 0, math.floor(length * rate) do
        state.remaining = math.ceil((length - i / rate) * 50) / 50
        if state.remaining <= 0 then break end
        figure:step(1 / rate)
        visit(i / rate)
    end
    state.activity, state.remaining = nil, nil
    for i = 1, rate do
        figure:step(1 / rate)
        visit(length + i / rate)
    end
end

for body = 1, 2 do
    local plain = settle(body, {})
    for index, weapon in ipairs(Weapons) do
        -- A lowered weapon leaves the arms to the gait.
        local figure = settle(body, {weapon = index})
        assert(distance(palm(figure, "r"), palm(plain, "r")) < 0.03, weapon.id .. " moves a hanging arm")
        assert(distance(palm(figure, "l"), palm(plain, "l")) < 0.001)

        -- Both hands hold a club and a pistol, and all of them are up when raised.
        local raised = settle(body, {weapon = index, aim = 0})
        local gap = distance(palm(raised, "l"), palm(raised, "r"))
        assert(weapon.id == "knife" or gap < 0.17, weapon.id .. " hands are " .. gap .. " apart")
        assert(palm(raised, "r")[2] > 1.05, weapon.id .. " stays low")

        -- Hands move without a jerk, reach forward at the impact and come back to the start.
        local before, furthest, at = palm(figure, "r"), 0, 0
        attack(figure, weapon, function(t)
            local hand = palm(figure, "r")
            assert(distance(hand, before) * rate < 12, weapon.id .. " jerks at " .. t)
            if hand[3] > furthest then furthest, at = hand[3], t end
            before = hand
            local low = math.min((figure:contact(1)), (figure:contact(2)))
            assert(low > -0.004, "Foot through the ground")
        end)
        if weapon.reach then
            assert(furthest > 0.34 and math.abs(at - weapon.strike[2]) < 0.12,
                   ("%s reaches %.2f m at %.2f s"):format(weapon.id, furthest, at))
        end
        assert(distance(palm(figure, "r"), palm(plain, "r")) < 0.05, weapon.id .. " does not come to rest")
    end

    -- The pistol follows the slope of the aim.
    local level = palm(settle(body, {weapon = 4, aim = 0}), "r")
    local up, down = palm(settle(body, {weapon = 4, aim = 0.5}), "r"), palm(settle(body, {weapon = 4, aim = -0.6}), "r")
    assert(up[2] > level[2] + 0.12 and down[2] < level[2] - 0.12)
end
