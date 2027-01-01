local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Protocol = require("engine.protocol")
local Seats = require("games.linden.seats")
local Simulation = require("engine.simulation")
local memory = require("engine.profiles").temporary

-- Somebody on a street bench in The Breakers faces a way the network and the profile can express. Otherwise everybody who
-- sees them loses the connection and nothing about them is saved.
local function bench()
    local store = memory(4)
    local sim = Simulation.new(Game, store)
    local sitter, witness = assert(sim:join(1, "Anna")), assert(sim:join(2, "Ben"))
    sitter.created, sitter.characterName, sitter.characterAge = true, "Anna Test", 30
    sitter.x, sitter.z = 831.09, 12744.46
    witness.x, witness.z = 831, 12746
    for _, player in pairs(sim.players) do sim.interest:update(player) end
    assert(sim:action(sitter, "use") and sitter.state.sitting, "Nobody can sit in The Breakers")
    local view = Protocol.readSnapshot(Protocol.snapshot(sim, witness), Game)
    assert(view and view.players[1].state.sitting, "A seated person makes the snapshot unreadable")
    sitter.economy.cash = sitter.economy.cash + 700
    local cash, yaw = sitter.economy.cash, sitter.yaw
    sim:leave(1)
    sitter = assert(sim:join(1, "Anna"))
    assert(sitter.economy.cash == cash and sitter.state.sitting and sitter.yaw == yaw, "A seated person is not saved")
end

-- Every seat of both islands on every floor, whatever way its furniture was turned.
local function everywhere()
    local world, count = Simulation.new(Game).world, 0
    local player = Game.spawn(1, "Anna")
    for floor = 0, 6 do
        local grid = Levels.view(world, floor).grid
        for _, area in ipairs({{-90, -90, 90, 90}, {-12, 229, 46, 292}}) do
            for i = area[1], area[3] do
                for j = area[2], area[4] do
                    for _, seat in ipairs(grid:get(i, j).seats or {}) do
                        Seats.sit(player, seat)
                        count = count + 1
                        assert(math.abs(player.yaw) <= math.pi, ("Seat at %.1f / %.1f on floor %d"):format(seat.x, seat.z, floor))
                    end
                end
                grid.cache = {}
            end
        end
    end
    assert(count > 5000)
end

bench()
everywhere()
