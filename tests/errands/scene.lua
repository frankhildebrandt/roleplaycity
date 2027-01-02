-- People at the board and at the recipients, for all tests about deliveries.
local Board = require("games.linden.errands.board")
local Fixture = require("tests.economy.fixture")
local Goals = require("games.linden.errands.goals")
local Parcels = require("games.linden.errands.parcels")
local Scene = {}
Scene.__index = Scene

function Scene.new(store)
    return setmetatable({f = Fixture.new(store)}, Scene)
end

function Scene:put(p, x, z)
    p.x, p.z, p.state.floor = x, z, 0
    self.f.sim.interest:update(p)
    self.f.sim.world.occupants:update(p)
end

function Scene:board(p) self:put(p, Board.x, Board.z + 1.2) end

-- Find a free spot in front of the recipient where the parcel can be handed over. "side" moves it along a desk.
function Scene:visit(p, id, side)
    local goal, world = assert(Goals[id], id), self.f.sim.world
    for _, d in ipairs({{0, -1.2}, {0, 1.2}, {0, 1.6}, {1.5, 0}, {-1.5, 0}, {1.5, 1}, {-1.5, -1}, {0, 2.2}}) do
        self:put(p, goal.x + d[1] + (side or 0), goal.z + d[2])
        if not world:blocked(p.x, p.z, 0.32) and Goals.at(world, p, {goal}) then return end
    end
    error("No way to " .. id)
end

-- Send a request and return the first answer about the deliveries after it.
function Scene:ask(p, request, expected)
    local from = #self.f.sent
    self.f:send(p, "errand " .. request)
    local said = {}
    for i = from + 1, #self.f.sent do
        local entry = self.f.sent[i]
        if entry[1] == p.id and entry[2]:sub(1, 7) == "errand " then said[#said + 1] = entry[2]:sub(8) end
    end
    local text = table.concat(said, " | ")
    assert(text:find(expected, 1, true), request .. " returned " .. text .. " instead of " .. expected)
end

-- Hang a recipient on the board, have a look at it and take the parcel.
function Scene:take(p, id, expected)
    local errands = self.f.sim.service.errands
    local served = errands.served
    errands.served = {}
    for _, goal in ipairs(Goals) do errands.served[goal.id] = goal.id == id and 0 or 1 end
    self:ask(p, "look", "offers")
    errands.served = served
    self:ask(p, "take " .. id, expected)
end

-- Let the service look after everything once, or move the clock on first.
function Scene:pass(seconds)
    local sim = self.f.sim
    sim.tick = math.ceil((sim.tick + (seconds or 0) * 60 + 1) / 30) * 30
    sim.service:update()
end

function Scene.count(e)
    local count = 0
    Parcels.each(e, function() count = count + 1 end, true)
    return count
end

-- All parcels in the world, on people and on the ground.
function Scene:total()
    local count = 0
    for _, p in pairs(self.f.sim.players) do count = count + Scene.count(p.economy) end
    for _, cell in pairs(self.f.sim.service.ground.cells) do
        for _, entry in pairs(cell) do
            if entry.bag.id == Parcels.id then count = count + 1 end
            count = count + Parcels.take(require("games.linden.economy.bags").copy(entry.bag), function() return true end)
        end
    end
    return count
end

return Scene
