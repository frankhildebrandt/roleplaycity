local Camera = require("games.linden.tattoos.camera")
local Layout = require("games.linden.tattoos.layout")
local Rack = require("games.linden.tattoos.rack")
local Layer = require("games.linden.tattoos.layer")
local Catalog = require("games.linden.tattoos.catalog")
local Gallery = require("games.linden.tattoos.gallery")
local Gizmo = require("games.linden.tattoos.gizmo")
local Layers = require("games.linden.tattoos.layers")
local UI = require("games.linden.ui.panel")
local label, rect, circle = UI.label, overlay.rect, overlay.circle
local dark, paper, soft, tile, border = 0x10232b, 0xfff9eb, 0xaac6c8, 0x1e363e, 0x395158
local fields = {"Größe", "Motiv drehen", "Figur drehen", "Blick neigen", "Tintenstärke"}

local function arrows(area, color, size)
    for _, sign in ipairs({-1, 1}) do
        local x = area.cx + sign*(area.w*0.5-size*2.9)
        overlay.line(x, area.cy-size, x+sign*size, area.cy, 2, color)
        overlay.line(x, area.cy+size, x+sign*size, area.cy, 2, color)
    end
end

local function box(r, color, radius)
    rect(r.x,r.y,r.w,r.h,radius,color)
end

local function controls(self, l, fonts, accent, design)
    local text = l.small and 13 or 16
    local view = self.editor.preview
    local yaw = (view.player.yaw+math.pi)%(2*math.pi)-math.pi
    local values = {design.size.." mm", design.angle.."°", ("%.0f°"):format(math.deg(yaw)),
                    ("%.0f°"):format(math.deg(view.pitch)), (design.strength or 100).." %"}
    local stops = {(design.size-12)/(Layer.maximum(design.motif)-12), design.angle/359, yaw/(2*math.pi)+0.5, view.pitch/(2*Camera.tilt)+0.5,
                   ((design.strength or 100)-5)/95}
    for i, r in ipairs(l.controls) do
        box(r, UI.hit(r,input.position()) and border or tile, 8)
        local name = i == 2 and design.wrap and "Position" or fields[i]
        local at = r.cy-r.h*0.1
        label(fonts.body,name,r.x+10,at,text-1,soft,(r.w-24)*0.58)
        label(fonts.bold,values[i],r.x+r.w-10,at,text,paper,(r.w-24)*0.42,"right")
        local y = r.y+r.h-12*l.scale
        rect(r.x+10,y,r.w-20,2,1,border)
        circle(r.x+10+(r.w-20)*stops[i],y,4*l.scale,accent)
    end
    if l.wrap then
        local r = l.wrap
        box(r,design.wrap and accent or UI.hit(r,input.position()) and border or tile,8)
        label(fonts.bold,design.wrap and "Rundum  ·  An" or "Rundum  ·  Aus",r.cx,r.cy,text,
              design.wrap and dark or paper,r.w-14,"center")
    end
    local set = self:placed()
    local tools = {{"L", "Ebenen "..#self.stencils, self.listing and dark or accent}, {"N", "Weitere", design.face and accent or soft},
                   {"Entf", "Löschen", (design.face or #self.stencils > 1) and 0xffb394 or soft}, {"Z", "Zurück", #self.history > 0 and accent or soft}}
    for i, r in ipairs(l.tools) do
        local hotkey, name, color = unpack(tools[i])
        box(r,i == 1 and self.listing and accent or UI.hit(r,input.position()) and border or tile,7)
        label(fonts.bold,l.small and name or hotkey.."  "..name,r.cx,r.cy,text-1,color,r.w-10,"center")
    end
    label(fonts.body,"Dauerhaft · Nur in der Klinik vollständig entfernbar",l.x,l.note,text-2,soft,l.size)
    UI.button(fonts.bold,l.back,"Abbrechen",false,l.small)
    box(l.next,accent,9)
    label(fonts.bold,set > 1 and set.." Motive stechen" or "Jetzt stechen",l.next.cx,l.next.cy,text+1,dark,l.next.w-16,"center")
end

return function(self, l)
    local fonts, design = self.editor.fonts, self.design
    local accent = self.id == 1 and 0x91e2c6 or 0xffbc9b
    local text = l.small and 13 or 16
    local grip = Gizmo.draw(self,fonts,accent,label)
    rect(l.stage,0,l.w-l.stage,l.h,0,0x0d1d24)
    if self.catalogue then
        label(fonts.serif,"Tattoo-Stile",l.x,l.title,text+13,paper,l.size*0.61)
        label(fonts.bold,#Catalog.names.." Motive",l.x+l.size,l.title,text,accent,l.size*0.36,"right")
        return Gallery.browser(self,l,fonts,accent)
    end
    label(fonts.serif,self.name,l.x,l.title,text+15,paper,l.size*0.68)
    label(fonts.bold,self.count .. " gestochen",l.x+l.size,l.title,text,accent,l.size*0.28,"right")
    if self.clinic then
        local function line(y, value, size, color)
            label(fonts.bold,value,l.x,l.h*y,size,color or paper,l.size)
        end
        line(0.26,"Tattooentfernung",text+9,accent)
        line(0.38,"Alle Motive dieser Figur werden entfernt.",text)
        line(0.44,"Das lässt sich nicht rückgängig machen.",text)
        if self.confirm then line(0.64,"Wirklich alle Tattoos entfernen?",text+2,0xffb394) end
        UI.button(fonts.bold,l.back,"Abbrechen",false,l.small)
        local title = self.count == 0 and "Schließen" or self.confirm and "Ja, alle entfernen" or "Entfernung prüfen"
        UI.button(fonts.bold,self.confirm and l.confirm or l.next,title,true,l.small)
        return
    end
    for i, r in ipairs(l.tabs) do
        box(r, self.group == i and accent or tile,6)
        label(fonts.bold,Layout.tabs[i],r.cx,r.cy,text-2,self.group == i and dark or soft,r.w-7,"center")
    end
    box(l.region,tile,8)
    arrows(l.region,accent,5)
    label(fonts.bold,self.editor.preview.region.name,l.region.cx,l.region.cy,text+3,paper,l.size-68,"center")
    if self.listing then
        Layers.draw(self,l,fonts,accent)
    else
        box(l.page,tile,7)
        arrows(l.page,accent,4)
        local title = Catalog.groups[self.page].name.."   "..self.page.."/"..#Catalog.groups
        label(fonts.bold,title,l.page.cx,l.page.cy,text-1,paper,l.page.w-38,"center")
        box(l.browse,UI.hit(l.browse,input.position()) and border or tile,7)
        label(fonts.bold,"F   Alle Stile",l.browse.cx,l.browse.cy,text-1,accent,l.browse.w-10,"center")
        Gallery.palette(self,l,fonts,accent)
    end
    controls(self,l,fonts,accent,design)
    box(l.outfit,0xe4122931,8)
    local mode = self.outfit and "V   Studioansicht" or "V   Mit Kleidung"
    label(fonts.bold,mode,l.outfit.cx,l.outfit.cy,text-1,accent,l.outfit.w-10,"center")
    local tip = Rack.draw(self,l,fonts,accent)
    local hint = tip or grip or self.covered and "Unter dem Stoff platziert · V zeigt die Stelle"
        or design.face and "Shift + Klick setzt weitere · WASD schiebt · R dreht"
        or "Klick setzt Motiv · Ziehen verschiebt Ansicht"
    local hintWidth = math.min(l.stage-12,400)
    local y = l.zoom.y-32*l.scale
    rect((l.stage-hintWidth)/2,y-24*l.scale,hintWidth,48*l.scale,7,0xe4122931)
    label(fonts.bold,hint,l.stage/2,y-10*l.scale,text-1,paper,hintWidth-12,"center")
    label(fonts.body,"Rechts oder Shift + Ziehen dreht · Scrollen zoomt",l.stage/2,y+10*l.scale,text-2,soft,hintWidth-12,"center")
    box(l.zoom,0xe4122931,12)
    label(fonts.bold,Camera.close(self.editor.preview) and "Ganze Figur" or "Nahansicht",l.zoom.cx,l.zoom.cy,text-1,paper,l.zoom.w-12,"center")
end
