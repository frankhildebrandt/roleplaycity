local Queue = require("engine.bake.queue")
-- Bakes the static world into files while somebody plays. It runs as a process of its own and gives way to the game.
local Bake = {}
local patience, budget = 3, 3 * 1024^3

-- The generators only load when something is missing.
local function builder(plan, bakery)
    local sources = require("engine.bake.sources").list
    local build = require(plan.builder)
    local known = #sources
    collectgarbage("setpause", 120)
    collectgarbage("setstepmul", 400)
    if not bakery:informed() then assert(bakery:begin(sources), "Cannot write the index of the baked world") end
    return function(block)
        local bundle = build(plan.square(block))
        if #sources > known then
            assert(bakery:describe(sources))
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

-- Bake until all is done, the player has left, or nothing can be written any more. Begin once there is a place.
function Bake.run(directory, plan, focus, report)
    if not focus() then return true end
    local bakery = occupy(directory, plan)
    if not bakery then return true end
    local queue, failures, build = Queue.new(plan), 0, nil
    if not bakery:informed() then build = builder(plan, bakery) end
    while failures < patience do
        local x, z = focus()
        local block = x and queue:take(x, z)
        if not block then break end
        local name = plan.name(block)
        if not bakery:fresh(name, block) then
            build = build or builder(plan, bakery)
            local outcome = bakery:finish(name, block, build(block))
            failures = outcome == WorldCache.outcome.failed and failures + 1 or 0
            if report then report(block, outcome) end
        end
    end
    return failures == 0
end

return Bake
