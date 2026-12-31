local Queue = require("engine.bake.queue")
-- Bakes the static world into files while somebody plays. It runs as a process of its own and gives way to the game.
local Bake = {}
local patience, budget = 3, 3 * 1024^3

-- The generators only load when something is missing. No bundle if the sources behind it cannot be written down.
local function builder(plan, bakery)
    local sources = require("engine.bake.sources").list
    local build = require(plan.builder)
    local known = #sources
    collectgarbage("setpause", 120)
    collectgarbage("setstepmul", 400)
    if not bakery:describe(sources) then return end
    return function(block)
        local bundle = build(plan.square(block))
        if #sources > known then
            if not bakery:describe(sources) then return end
            known = #sources
        end
        return bundle
    end
end

-- Another game may be baking here already. Take over when it ends.
local function occupy(directory, plan)
    repeat
        local bakery = WorldCache.bakery(directory, plan.index, plan.count, budget)
        if bakery then return bakery end
        clock.sleep(2000)
    until WorldCache.abandoned()
end

-- Without room, a square whose label is known would only be built in vain. The others may still match their files.
local function needed(bakery, name, block, full)
    return not bakery:fresh(name, block) and not (full and bakery:knows(block))
end

-- Bake until all is done, the player has left, or not even labels and sources can be written any more. The next start of the
-- game goes on from there. Begin once there is a place.
function Bake.run(directory, plan, focus, report)
    if not focus() then return true end
    local bakery = occupy(directory, plan)
    if not bakery then return true end
    local outcomes, queue, failures, refusals, build = WorldCache.outcome, Queue.new(plan), 0, 0, nil
    if not bakery:informed() then
        build = builder(plan, bakery)
        if not build then return false end
    end
    while failures < patience do
        local x, z = focus()
        local block = x and queue:take(x, z)
        if not block then
            if x then bakery:settle() end
            break
        end
        local name = plan.name(block)
        if needed(bakery, name, block, refusals >= patience) then
            build = build or builder(plan, bakery)
            local bundle = build and build(block)
            if not bundle then return false end
            local outcome = bakery:finish(name, block, bundle)
            failures = outcome == outcomes.failed and failures + 1 or 0
            if outcome == outcomes.refused then refusals = refusals + 1 elseif outcome == outcomes.written then refusals = 0 end
            if report then report(block, outcome) end
        end
    end
    return failures + refusals == 0
end

return Bake
