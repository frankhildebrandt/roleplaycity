local Inventory = require("games.linden.economy.ui")
local Ground = require("games.linden.ground")
local Service = require("games.linden.economy.service")
local Menu = {}
Menu.__index = Menu

-- Route the normal inventory through a private, in-memory exchange without a game account.
function Menu.new(ui)
    assert(ui.sim.soloLab and not ui.sim.profiles)
    local self = setmetatable({
        fonts = ui.fonts, me = ui.me, sim = ui.sim, inbox = ui.sim.game.inbox.new(),
        profile = {name = ui.me.name}, ground = ui.sim.ground or Ground.new(),
        world = ui.sim.world, id = ui.me.id, players = {[ui.me.id] = ui.me},
    }, Menu)
    ui.sim.ground, ui.me.spotted = self.ground, nil
    ui.sim.world.belongings = self.inbox.ground
    self.send = function(_, message) self.inbox:receive(message) end
    self.inventory = Inventory.new(self)
    self.inventory:sync(self)
    return self
end

function Menu:action(data)
    Service.receive(self, self.me, assert(data:match("^app econ (.+)$")))
end

function Menu:cancel()
    self.inventory = nil
end

function Menu:control()
    self.inventory:control()
    if not self.inventory then return true end
    self.inventory:sync(self)
end

function Menu:draw()
    self.inventory:draw()
end

return Menu
