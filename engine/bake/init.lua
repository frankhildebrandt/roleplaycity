local Queue = require("engine.bake.queue")
-- Bakes the static world into files while somebody plays. It runs as a process of its own and gives way to the game.
local Bake = {}
local patience = 3

-- The generators only load when something is missing. From then on every new geometry takes notes.
local function builder(plan, bakery)
    WorldCache.note(true)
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

-- Bake until all is done, the player has left, or nothing can be written any more.
function Bake.run(directory, plan, focus, report)
    local bakery = WorldCache.bakery(directory, plan.index, plan.count)
    if not bakery then return false end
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
