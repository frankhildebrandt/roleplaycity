local Panel = require("games.linden.ui.panel")
local Tariff = require("games.linden.klint.rental.tariff")
local Money = require("games.linden.economy.money")
local models = require("games.linden.vehicles.catalog")
local Locations = require("games.linden.klint.rental.locations")
local ink,slate,gold,paper,soft,mint = 0x142127,0x293a40,0xffbb66,0xfff8eb,0xb5c6c8,0x88e2c4

return function(self)
    local w,h = window.size()
    local scale = math.min(1.18,(w-32)/412,(h-40)/448)
    local x,y = w-412*scale-16,(h-448*scale)/2
    local fonts = self.hud.fonts
    local function text(value,row,size,color,right,width)
        Panel.label(size>=18 and fonts.bold or fonts.body,value,right and 390 or 22,row,size,
            color or paper,width or 368,right and "right" or "left")
    end
    self.buttons = {}
    local function button(id,value,left,top,width,selected)
        local box = Panel.rect(x+left*scale,y+top*scale,width*scale,38*scale)
        self.buttons[id] = box
        overlay.rect(left,top,width,38,7,selected and gold or Panel.hit(box,input.position()) and 0x40545b or slate)
        Panel.label(fonts.bold,value,left+width/2,top+19,15,selected and ink or paper,width-12,"center")
    end
    local function line(row,title,amount,accent)
        text(title,row,16,soft,false,218)
        text(Money.format(amount),row,18,accent,true,148)
    end
    overlay.push(x,y,scale)
    overlay.rect(0,0,412,448,14,ink)
    overlay.rect(22,22,6,16,2,gold)
    Panel.label(fonts.bold,"CONWAY",37,30,16,gold,148)
    text(self.station==Locations.desk and "Avery Cole   /   Ironhook Field" or self.station.name,30,14,soft,true,225)
    overlay.rect(22,57,368,1,0,slate)
    local rate = Tariff.rate(self.kind)
    local action = "Schließen"
    if self.bay then
        text("Bay 0"..self.bay.."   ·   Schlüssel bereit",91,25)
        text(models[self.kind].name,134,22,gold)
        text("Neben dem Schalter einsteigen mit E.",169,16)
        text("F an der Säule   ·   Tanken und Laden inklusive",197,15,mint)
        text("Rückgabe an allen Conway-Stationen",251,18)
        text("Im goldenen Feld parken, aussteigen und am",279,15,soft)
        text("Automaten mit F oder bei Avery mit E abschließen.",301,15,soft)
    elseif self.selecting then
        text("Mietwagen wählen",91,26)
        for i=2,4 do button(i,models[i].category,22+125*(i-2),119,118,self.kind==i) end
        text(models[self.kind].name,187,19)
        text(self.kind==3 and "Ladekarte inklusive" or "Tankkarte inklusive",187,15,mint,true,160)
        line(224,"Kaution",rate.deposit)
        line(253,"Je angefangene 24 Stunden",rate.daily)
        line(282,"Pro Kilometer bei Rückgabe",rate.km)
        overlay.rect(22,305,368,1,0,slate)
        line(329,"Jetzt vom Konto",rate.deposit+rate.daily,gold)
        action = "Mieten"
    elseif self.bill then
        local bill = self.bill
        text(self.done and "Rückgabe bestätigt" or "Mietvertrag",91,25)
        text(models[self.kind].name,130,19,gold)
        line(169,bill.days.." × Tagesmiete",bill.days*rate.daily)
        line(198,("%.3f km"):format(self.meters/1000):gsub("%.",","),bill.mileage)
        line(227,"Mietpreis gesamt",bill.total)
        line(256,"Kaution und erster Tag",rate.deposit+rate.daily)
        overlay.rect(22,277,368,1,0,slate)
        line(299,bill.credit<0 and "Nachzahlung" or "Erstattung",math.abs(bill.credit),mint)
        if not self.done then action = self.resume and "Erneut abholen" or "Zurückgeben" end
        if self.resume~=nil and not self.done then
            button("toggle",self.resume and "Zur Rückgabe wechseln" or "Zur Abholung wechseln",22,321,368,false)
        end
    elseif not self.waiting then
        text("Kein aktiver Mietvertrag",91,24)
        text("Fahrzeuge gibt es bei Avery am Ironhook Field.",135,16,soft)
    end
    local hint = self.selecting and "Pfeiltasten für Klasse   ·   Mietzeit läuft auch offline" or
        self.account and "Kontostand   ·   "..Money.format(self.account.bank) or ""
    text(self.waiting and "Verbinde mit Schalter" or self.note or hint,374,14,self.note and gold or soft)
    button("close","Esc   Zurück",22,391,122)
    button("ok","Enter   "..action,153,391,237,true)
    overlay.pop()
end
