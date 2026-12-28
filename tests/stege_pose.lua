local Game = require("games.linden")
local Figure = require("tests.animation_figure")
local Plan = require("games.linden.walkways.plan")
local world = require("engine.world").new(Game.layout)
local abs, min, max = math.abs, math.min, math.max
local sides = {"l", "r"}
local reach = Plan.anchor - Plan.ladder

-- Read the finished skeleton. One hand and one boot remain on the ladder throughout each change of grip.
local function contacts(site, body, size)
    local f = Figure.new(body, {climb = site.id, grip = 1, lift = 0}, nil, size)
    f.player.x, f.player.z = Plan.point(site, 0, Plan.anchor)
    f.player.yaw = site.yaw
    local last = {}
    local function sample(index)
        local step = index / 40
        local y = step*Plan.pitch
        f.player.lift, f.player.state.lift = y, y
        f:apply(1/90)
        assert(f.motion.leap.height == 0 and f.motion.eyeY > 1.15)
        for i, side in ipairs(sides) do
            local x, hand, front = f:near("middle_01_" .. side)
            local _, ball, foot = f:near("ball_" .. side, 0)
            local _, _, knee = f:near("calf_" .. side)
            hand, ball = hand + y, ball + y
            local swing = math.floor(step)%2 == i-1
            if swing or step%1 <= 0.48 then
                assert(abs(front-reach) < 0.016)
                if hand > site.height + 0.14 then
                    assert(abs(abs(x)-Plan.grip+0.031) < 0.015 and hand < site.height+1.11)
                else
                    local rung = math.floor((hand-0.031)/Plan.pitch+0.5)
                    assert(rung > 0 and rung <= site.rungs and abs(hand-rung*Plan.pitch-0.031) < 0.014)
                end
            end
            if not swing or step%1 >= 0.54 then
                local rung = math.floor((ball-0.022)/Plan.pitch+0.5)
                assert(rung > 0 and rung <= site.rungs and abs(ball-rung*Plan.pitch-0.022) < 0.002)
                assert(abs(foot-reach) < 0.002)
            end
            assert(knee < reach-0.09, "Knee passed through a rung")
            if last[i] then
                assert(max(abs(hand-last[i].hand), abs(ball-last[i].ball)) < 0.05, "Limb jumped at a reversal")
            end
            last[i] = {hand = hand, ball = ball}
        end
    end
    for i = 0, site.rungs*40 do sample(i) end
    for i = site.rungs*40, 0, -1 do sample(i) end
end

-- Sweep the actual shoes across the raised threshold. One shoe must support the transfer.
local function crossing(site, body, size)
    local p = Game.spawn(1, "Nora")
    p.x, p.z = Plan.point(site, 0, -0.88)
    p.yaw, p.state.floor = site.yaw, Plan.level
    local f = Figure.new(body, p.state, nil, size)
    f.player = p
    assert(Game.action(world, p, {p}, "use"))
    local steps = 0
    for _ = 1, 150 do
        Game.step(world, p, nil, 1/60)
        p.lift = p.state.lift
        f:apply(1/60)
        local low, across = 1, 0
        for _, side in ipairs(sides) do
            local sole = f:sole(side)
            local heel = (sole[1][3] - site.z)*site.facing
            local toe = (sole[3][3] - site.z)*site.facing
            local clearance = min(sole[1][2], sole[2][2], sole[3][2]) - site.height
            low = min(low, clearance)
            if heel >= -0.07 and toe <= 0 then
                assert(clearance > 0.086, ("Foot struck the sill at %.3f"):format(clearance))
                across = across + 1
            end
        end
        assert(low < 0.026 and low > -0.012 and across <= 1, "Lost support on the upper landing")
        steps = steps + across
        if not p.transfer then break end
    end
    assert(p.state.grip == 1 and steps > 4)
end

for _, site in ipairs(Plan.sites) do
    for body = 1, 2 do
        for size = 1, 9 do
            contacts(site, body, size)
            crossing(site, body, size)
        end
    end
end
