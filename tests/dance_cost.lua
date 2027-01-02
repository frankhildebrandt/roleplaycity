-- check3d tanz-kosten [rounds]. What thirty people cost who dance within sight of each other, against the same thirty
-- standing. The kinds take turns, so that other work on the computer meets all of them alike.
local Options = require("games.linden.settings.options")
local Presets = require("games.linden.settings.presets")
local Scenes = require("tests.render_scenes")
local Styles = require("games.linden.character.animation.dances")
local film = require("tests.film")
local people, first = 30, 50

local function median(values)
    table.sort(values)
    local middle = #values / 2
    return (values[math.ceil(middle)] + values[math.floor(middle) + 1]) / 2
end

-- The dances before the first ID of the show dances, and those after it.
local function collect()
    local older, newer = {}, {}
    for _, style in ipairs(Styles) do
        for _, dance in ipairs(style) do
            local list = dance.id < first and older or newer
            if not dance.pole then list[#list + 1] = dance end
        end
    end
    return {older = older, newer = newer}
end

local function pose(p, dances, time)
    local dance = dances and dances[p.id * 3 % #dances + 1]
    p.state.emote, p.state.wave = dance and dance.id, dance and 2 - 2 * (time / dance.period % 1) or 0
end

return function(view, game)
    Scenes.resize(1600, 1000)
    Scenes.start(view, game)
    local values, rounds = Options.read(), tonumber(arg[3] or 6)
    Presets.apply(values, 4)
    view.scene:configure(film(values))
    for _, item in ipairs(Scenes.list) do
        if item.name == "kai-mittag" then
            Scenes.enter(view, game, setmetatable({guests = people, crowd = true}, {__index = item}))
        end
    end
    Scenes.settle(view)
    window.limit(0)
    local lists, samples, time = collect(), {}, 0
    local order = {"standing", "older", "newer", "newer", "older", "standing"}
    for round = 1, rounds do
        for _, kind in ipairs(order) do
            local frames, figures = {}, {}
            for i = 1, 100 do
                time = time + 1 / 60
                for id, p in pairs(view.session.players) do
                    if id > 1 then pose(p, lists[kind], time) end
                end
                local start = clock.now()
                view.actors:update(view.session.players, 1 / 60)
                view:render(time)
                assert(window.syncGPU())
                if i > 40 then frames[#frames + 1] = (clock.now() - start) * 1000 end
            end
            samples[kind] = samples[kind] or {}
            if round > 1 then table.insert(samples[kind], median(frames)) end
        end
    end
    for _, kind in ipairs({"standing", "older", "newer"}) do
        print(("Client, 30 %-9s %7.2f ms je Bild"):format(kind, median(samples[kind])))
    end
    print("PASS tanz-kosten")
end
