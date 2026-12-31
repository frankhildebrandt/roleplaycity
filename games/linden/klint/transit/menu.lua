local Routes = require("games.linden.klint.transit.routes")
local Panel = require("games.linden.ui.panel")
local Menu = {}
Menu.__index = Menu
local gold,paper,ink = 0xffc16a,0xf2eee3,0x11232a
local keyboard = {open="N",close="Esc",line="Links/rechts",ride="Enter"}
local controller = {open="Kreuz rechts",close="B",line="Kreuz links/rechts",ride="A"}

-- Only the HUD needs the input device. It can change while the menu stays open.
local function hints()
    return require("games.linden.gamepad").used() and controller or keyboard
end

function Menu.prompt(view,fonts)
    local p = Routes.near(view.me)
    if not p then return end
    local device = hints()
    if device==controller and (view.me.state.weapon or view.me.state.aim) then return end
    local text = device.open.."   ·   Bus ab "..p.name
    if p.kind=="bay" then text=text.."   /   Bay "..p.platform end
    if p.kind=="island" then text=text.."   /   0"..p.platform.."  "..Routes.lines[p.platform].name end
    local w,h = window.size()
    local width = math.min(w-24,fonts.bold:width(text,15,0)+36)
    local height,bottom = 38,h-16
    overlay.rect((w-width)/2,bottom-height,width,height,10,0xee11232a)
    Panel.label(fonts.bold,text,w/2,bottom-height/2,15,gold,width-16,"center")
end

-- Keep the direction implicit in the ordered stops. Both directions use the same platform.
function Menu:select(index)
    self.index = (index-1)%#self.stop.lines+1
    self.n = self.stop.lines[self.index]
    self.options = Routes.lines[self.n].path
    for i,id in ipairs(self.options) do
        if id == self.stop.id then
            self.row = i == #self.options and i-1 or i+1
            return
        end
    end
end

function Menu.open(hud,p)
    local menu = setmetatable({hud=hud,stop=p},Menu)
    menu:select(1)
    return menu
end

function Menu:ride()
    local id = self.options[self.row]
    if id == self.stop.id then return end
    self.hud:dismiss()
    self.hud.dispatch("bus:"..self.n..":"..id)
end

function Menu:control(view)
    if Routes.near(view.me) ~= self.stop then return self.hud:dismiss() end
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte(keyboard.open)) then return self.hud:dismiss() end
    if input.pressed(key.left) then self:select(self.index-1) end
    if input.pressed(key.right) then self:select(self.index+1) end
    local step = input.pressed(key.up) and -1 or input.pressed(key.down) and 1
    if step then
        repeat self.row = (self.row-1+step)%#self.options+1 until self.options[self.row] ~= self.stop.id
    end
    if input.pressed(key.enter) then return self:ride() end
    if input.clicked(0) then
        for _,button in ipairs(self.buttons or {}) do
            if Panel.hit(button,input.position()) then
                if button.index then return self:select(button.index) end
                if not button.row then return self.hud:dismiss() end
                self.row = button.row
                return self:ride()
            end
        end
    end
end

function Menu:draw()
    local w,h = window.size()
    local keys = hints()
    local width = math.min(w-28,438)
    local row = math.min(47,(h-188)/#self.options)
    local x,y = (w-width)/2,(h-154-#self.options*row)/2
    local font = self.hud.fonts.bold
    local function label(text,u,v,size,color,limit,align)
        Panel.label(font,text,x+u,y+v,size,color,limit,align)
    end
    overlay.rect(x,y,width,154+#self.options*row,13,0xfa10212a)
    label("KLINT TRANSIT",20,23,13,gold,width-96)
    label(self.stop.name,20,51,24,paper,width-96)
    label(keys.close,width-19,25,14,paper,60,"right")
    self.buttons = {{x=x+width-64,y=y,w=64,h=49}}
    local tab = (width-40)/#self.stop.lines
    for i,n in ipairs(self.stop.lines) do
        local u = 20+(i-1)*tab
        local active = i == self.index
        local text = #self.stop.lines < 3 and "0"..n.."   "..Routes.lines[n].name or "0"..n
        self.buttons[#self.buttons+1] = {x=x+u,y=y+76,w=tab-4,h=32,index=i}
        overlay.rect(x+u,y+76,tab-4,32,5,active and gold or 0x304550)
        label(text,u+tab/2-2,92,15,active and ink or paper,tab-12,"center")
    end
    for i,id in ipairs(self.options) do
        local v = 116+(i-1)*row
        local button = {x=x+16,y=y+v,w=width-32,h=row-2,row=i}
        local here = id == self.stop.id
        if not here then
            self.buttons[#self.buttons+1] = button
            if Panel.hit(button,input.position()) or i==self.row then overlay.rect(button.x,button.y,button.w,button.h,5,0x304550) end
        end
        local color = here and gold or paper
        local mid = v+row/2
        if i<#self.options then overlay.line(x+33,y+mid,x+33,y+mid+row,2,0x879a9c) end
        overlay.circle(x+33,y+mid,5,color)
        label(Routes.stops[id].name,53,mid,16,color,width-153)
        if here or i == self.row then label(here and "Hier" or "Fahren",width-29,mid,13,color,69,"right") end
    end
    local text = keys.line.."  Linie    Hoch/runter  Ziel    "..keys.ride.."  Fahren"
    label(text,width/2,135+#self.options*row,13,0xb7c9ce,width-32,"center")
end

return Menu
