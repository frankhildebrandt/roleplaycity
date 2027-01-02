local Lift = require("games.linden.klint.kcpd.lift")
local Handle = require("games.linden.handle")
local Panel = require("games.linden.ui.panel")
local Menu = {}
Menu.__index = Menu

local hints = {}

function hints.computer() return "F    ·    Dienstcomputer" end

-- The lock of a flat is part of its contract and not of the picture.
function hints.lock(world,door,inbox)
    local locked = world.open[door.lockId]
    if door.unit then locked = inbox.homes.city[door.unit.id]=="locked" end
    return locked and "F    ·    Aufschließen" or "F    ·    Abschließen"
end

function hints.speaker(world,desk)
    return "F    ·    Mithören "..(world.open[desk.listen.id] and "aus" or "an")
        .."          Umschalt+F    ·    Sprechen "..(world.open[desk.talk.id] and "aus" or "an")
end

function Menu.prompt(view,fonts)
    local deed,thing = Handle.at(view)
    local text = hints[deed] and hints[deed](view.world,thing,view.inbox) or Lift.inside(view.me) and "E    ·    Etage wählen"
    if not text then return end
    local w,h = window.size()
    local width = math.max(250,fonts.bold:width(text,16,0)+36)
    overlay.rect((w-width)/2,h-68,width,38,10,0xf0132735)
    Panel.label(fonts.bold,text,w/2,h-49,16,0xffdc92,width-24,"center")
    return true
end

function Menu.open(hud,p)
    local m = setmetatable({hud=hud,lift=Lift.at(p) or Lift,level=p.state.floor or 0,row=1,buttons={}},Menu)
    for i,n in ipairs(m.lift.order) do if n==m.level then m.row=i break end end
    return m
end

function Menu:control(view)
    if Lift.at(view.me)~=self.lift or input.pressed(key.escape) then return self.hud:dismiss() end
    if not window.focused() then return end
    local delta = input.pressed(key.up) and -1 or input.pressed(key.down) and 1
    if delta then self.row = (self.row-1+delta)%#self.lift.order+1 end
    local choose = input.pressed(key.enter)
    if input.clicked(0) then
        for i,b in ipairs(self.buttons) do
            if Panel.hit(b,input.position()) then self.row,choose=i,true end
        end
    end
    if choose then
        self.hud:dismiss()
        self.hud.dispatch("lift:"..self.lift.order[self.row])
    end
end

function Menu:draw()
    local w,h = window.size()
    local height = 85+45*#self.lift.order
    local x,y,font = w/2-178,(h-height)/2,self.hud.fonts.bold
    overlay.rect(x,y,356,height,11,0xf1112230)
    Panel.label(font,self.lift.name or "KCPD    /    ELEVATOR",x+20,y+26,16,0xecc285,306)
    for i,n in ipairs(self.lift.order) do
        local v = y+48+(i-1)*45
        self.buttons[i] = {x=x+12,y=v,w=332,h=41}
        overlay.rect(x+12,v,332,41,5,i==self.row and 0xff36566a or 0xff192f40)
        Panel.label(font,self.lift.names[n],x+26,v+20,16,self.level==n and 0xffce79 or 0xf3f2eb,306)
    end
    Panel.label(font,"↑ ↓   Auswahl     Enter   Fahren     Esc   Zurück",x+20,y+height-21,13,0xc0ccd0,318)
end

return Menu
