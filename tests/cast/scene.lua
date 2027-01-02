local Base = require("tests.gamemaster.scene")
local Game = require("games.linden")
local Holdings = require("tests.holdings")
-- The scene of the game masters with somebody from the team, whose figures the tests change.
local Scene = setmetatable({}, {__index = Base})
Scene.__index = Scene

function Scene.new(store, database)
    local self = setmetatable(Base.new(store, database), Scene)
    self.server.characters = Game.characters
    self.server.host = {send = function() end}
    self:grant(1, {team = true})
    return self
end

function Scene:wait(seconds)
    Base.wait(self, seconds)
    self.sim.service.cast:update()
end

-- Send a request about figures and return the status of the answer, or nothing if the figure changed.
function Scene:figure(request)
    self.sim.tick, self.f.sent = self.sim.tick + 61, {}
    self.server:receive(1, 0, "app figure " .. request)
    for _, entry in ipairs(self.f.sent) do
        local note = entry[1] == 1 and entry[2]:match("^figure note (%l+)$")
        if note then return note end
    end
end

-- Start one more figure and register it like the first one of every player.
function Scene:create(name, age)
    local previous = self:player(1)
    assert(self:figure("new") == nil and self:player(1) ~= previous and not self:player(1).created)
    return self:register(name, age)
end

function Scene:register(name, age)
    self.sim.tick = self.sim.tick + 61
    local look = Holdings.basic(self:player(2).state.look)
    self.server:receive(1, 0, ("start %d %s %s"):format(age, look, name))
    local player = self:player(1)
    assert(player.created and player.characterName == name and player.characterAge == age, name)
    self:wait(1)
    return player
end

-- The list the client shows, as "Name", "Name*" for the main figure and "[Name]" for the present one.
function Scene:figures()
    local list = {}
    for _, figure in ipairs(self:inbox(1).cast.figures) do
        list[#list + 1] = (figure.here and "[%s]" or "%s"):format(figure.name .. (figure.main and "*" or ""))
    end
    return table.concat(list, " ")
end

return Scene
