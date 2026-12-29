local Locations = require("games.linden.klint.rental.locations")
local Panel = require("games.linden.ui.panel")
local Tariff = require("games.linden.klint.rental.tariff")
local Menu = {}
Menu.__index = Menu
local bays = {first=1,second=2,third=3}
local notes = {
    error="Speichern fehlgeschlagen. Keine Buchung.",
    busy="Bitte kurz warten und erneut öffnen.", changed="Betrag geändert. Bitte nochmals prüfen.",
    funds="Kontoguthaben reicht nicht aus.", limit="Auf dem Konto fehlt Platz für die Erstattung.",
    far="Bitte näher an den Schalter gehen.", park="Bitte in der markierten Bucht parken und aussteigen.",
    full="Alle drei Stellplätze sind belegt.", sold="Diese Fahrzeugklasse ist gerade ausgebucht.",
    active="Du hast schon einen Mietvertrag.", invalid="Angebot nicht mehr verfügbar.",
}

function Menu.open(hud,view,station)
    local self = setmetatable({hud=hud, station=station, kind=2, inbox=view.inbox},Menu)
    self:send("econ conway")
    return self
end

function Menu:send(message)
    self.inbox.economy,self.waiting = nil,true
    self.hud:send(message)
    self:sync()
end

function Menu:sync()
    local reply = self.inbox.economy
    if not self.waiting or not reply then return end
    self.waiting,self.note = false,notes[reply.status]
    if not reply.state then return end
    self.account = reply.state
    self.bay = bays[reply.status]
    if self.bay then
        self.inbox.pickup = self.bay
    elseif reply.status=="returned" then
        self.inbox.pickup,self.done = nil,true
    end
    local lease = self.account.lease
    if lease then
        self.kind = lease.kind
        self.meters = lease.meters
        self.bill = Tariff.bill(lease,self.inbox.rentalTime)
    end
    self.selecting = not lease and not self.done and self.station==Locations.desk
    if lease and not self.inbox.rental and self.station==Locations.desk then
        self.resume = true
    else
        self.resume = nil
    end
end

function Menu:confirm()
    if self.waiting then return end
    if self.bay or self.done or not self.account or not (self.selecting or self.bill) then
        return self.hud:dismiss()
    end
    local rate = Tariff.rate(self.kind)
    local action = self.selecting and self.kind.." "..(rate.deposit+rate.daily)
        or self.resume and "resume" or "return "..self.bill.credit
    self:send("econ "..self.account.revision.." rent "..action)
end

function Menu:control(view)
    if Locations.terminal(view.me)~=self.station then return self.hud:dismiss() end
    self:sync()
    if not window.focused() then return end
    if input.pressed(key.escape) or Locations.pressed(view.me) then return self.hud:dismiss() end
    if self.waiting then return end
    local delta = (input.pressed(key.left) or input.pressed(key.up)) and -1
        or (input.pressed(key.right) or input.pressed(key.down)) and 1
    if delta then
        if self.selecting then self.kind,self.note = 2+(self.kind-2+delta)%3,nil
        elseif self.resume~=nil then self.resume=not self.resume end
    end
    if input.pressed(key.enter) then return self:confirm() end
    if input.clicked(0) then
        for id,box in pairs(self.buttons or {}) do
            if Panel.hit(box,input.position()) then
                if id=="ok" then return self:confirm() end
                if id=="close" then return self.hud:dismiss() end
                if id=="toggle" then self.resume=not self.resume return end
                self.kind,self.note = id,nil
            end
        end
    end
end

Menu.draw = require("games.linden.klint.rental.receipt")
return Menu
