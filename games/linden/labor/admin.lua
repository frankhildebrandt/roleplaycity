local Menu = require("games.linden.admin.menu")
local Service = require("games.linden.admin.service")
local Overlay = require("games.linden.admin.overlay")
local Counter = require("games.linden.labor.counter")
local Admin = {}
Admin.__index = Admin

-- A private, in-process menu. No gateway session or network transport exists in this laboratory.
function Admin.new(ui)
    local self = setmetatable({ui=ui, fonts=ui.fonts}, Admin)
    assert(not ui.sim.profiles)
    ui.session.inbox = ui.sim.game.inbox.new()
    if ui.me.rental then ui.session.inbox.rental = ui.me.rental.id end
    ui.sim.soloLab, ui.me.soloLab, ui.me.created = true, true, true
    ui.me.teamRoles, ui.me.admin = {team=true, leadership=true}, {}
    self:send("admin view")
    self:employ()
    return self
end

-- The figure of the laboratory leads the police, so it may lock the doors there.
function Admin:employ()
    local ui = self.ui
    ui.me.rank = ui.sim.world.jobs.ranks[5]
    local desk = {world=ui.sim.world, send=function(_,message) ui.session.inbox:receive(message) end}
    require("games.linden.jobs.service").tell(desk,ui.me)
end

function Admin:send(data)
    local ui = self.ui
    local p = ui.me
    local status = Service.execute(ui.sim,p,assert(data:match("^admin (.+)$")))
    ui.session.inbox.admin = {
        status=status, mode=p.flight and p.flight.mode or "off", debug=p.admin.debug,
        immortal=p.admin.immortal, cash=p.economy.cash, revision=p.economy.revision, version="Labor",
    }
end

function Admin:view()
    local ui = self.ui
    return {me=ui.me, players=ui.sim.players, camera=ui.camera, world=ui.world, inbox=ui.session.inbox,
        scene=ui.scene}
end

function Admin:bus(stop)
    local hud = {
        fonts = self.fonts,
        dismiss = function() self.menu = nil end,
        dispatch = function(action) self.ui.sim:action(self.ui.me, action) end,
    }
    self.menu = require("games.linden.klint.transit.menu").open(hud, stop)
end

-- Both the service counter and Conway use the normal economy protocol, in memory.
function Admin:cashier()
    local ui = self.ui
    local inbox = ui.session.inbox
    local exchange = {sim=ui.sim,send=function(_,message) inbox:receive(message) end}
    return {
        fonts=self.fonts,
        dismiss=function() self.menu=nil end,
        launch=function() self.menu=require("games.linden.labor.travel").new(ui) end,
        send=function(_,data)
            require("games.linden.economy.service").receive(exchange,ui.me,assert(data:match("^econ (.+)$")))
        end,
    }
end

function Admin:map()
    self.menu = require("games.linden.labor.travel").new(self.ui)
end

function Admin:control()
    if self.menu then
        if self.menu:control(self:view()) then self.menu=nil end
        return true
    end
    if not window.focused() then return end
    if input.pressed(string.byte("E")) and require("games.linden.klint.kcpd.lift").inside(self.ui.me) then
        local hud = self:cashier()
        hud.dispatch = function(action) self.ui.sim:action(self.ui.me,action) end
        self.menu = require("games.linden.klint.kcpd.menu").open(hud,self.ui.me)
        return true
    end
    local station = require("games.linden.klint.rental.locations").pressed(self.ui.me)
    if station then
        self.menu = require("games.linden.klint.rental.menu").open(self:cashier(),self:view(),station)
        return true
    end
    local car = self.ui.world.vehicles.list[self.ui.me.state.car]
    if car and car.speed==0 and car.driver==self.ui.me.id and input.pressed(string.byte("E")) then
        self.menu = require("games.linden.vehicles.counter").open(self:cashier(),self.ui.session.inbox,car)
        return true
    end
    if input.pressed(string.byte("M")) then
        self:map()
        return true
    end
    if input.pressed(string.byte("N")) then
        local stop = require("games.linden.klint.transit.routes").near(self.ui.me)
        if stop then self:bus(stop) return true end
    end
    if input.pressed(key.tab) or input.pressed(string.byte("E")) and Counter.at(self.ui) == "pockets" then
        self.menu = require("games.linden.labor.inventory").new(self.ui)
        return true
    end
    if input.pressed(key.f5) then
        self.menu = Menu.new(self,self:view())
        return true
    end
end

function Admin:draw()
    if self.menu then
        self.menu:draw(self:view())
    elseif self.ui.me.admin.debug then
        Overlay(self,self:view(),self.ui.time)
    end
end

return Admin
