local Menu = require("games.linden.admin.menu")
local Service = require("games.linden.admin.service")
local Overlay = require("games.linden.admin.overlay")
local Admin = {}
Admin.__index = Admin

-- A private, in-process menu. No gateway session or network transport exists in this laboratory.
function Admin.new(ui)
    local self = setmetatable({ui=ui, fonts=ui.fonts}, Admin)
    ui.sim.soloLab, ui.me.created = true, true
    ui.me.teamRoles, ui.me.admin = {team=true, leadership=true}, {}
    self:send("admin view")
    return self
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
    return {me=ui.me, camera=ui.camera, world=ui.world, inbox=ui.session.inbox}
end

function Admin:control()
    if self.menu then
        if self.menu:control(self:view()) then self.menu=nil end
        return true
    end
    if window.focused() and input.pressed(string.byte("I")) then
        self.menu = require("games.linden.labor.inventory").new(self.ui)
        return true
    end
    if window.focused() and input.pressed(key.f5) then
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
