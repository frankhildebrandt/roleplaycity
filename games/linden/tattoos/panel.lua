local Camera = require("games.linden.tattoos.camera")
local Layout = require("games.linden.tattoos.layout")
local Rack = require("games.linden.tattoos.rack")
local Ink = require("games.linden.tattoos.codec")
local UI = require("games.linden.ui.panel")
local label, rect, circle = UI.label, overlay.rect, overlay.circle
local dark, paper, soft, tile, border = 0x10232b, 0xfff9eb, 0xaac6c8, 0x1e363e, 0x395158
local fields = {"Größe", "Motiv drehen", "Figur drehen", "Blick neigen"}
local extra = require("games.linden.tattoos.nocturne")
local editions = {"Seefahrt", "Hafen", "Botanik", "Natur", "Punk", "Gothic", "Realismus", "Blackout"}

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

local function swatch(self, id, dye, x, y, size)
    if id <= 32 and dye ~= 9 then
        self.classic = self.classic or overlay.Tiles.new("assets/characters/ink/flash.png",8,4)
        return self.classic:draw(id,x,y,size,size,Ink.dyes[dye] or 0x101010)
    end
    self.tiles = self.tiles or overlay.Tiles.new("assets/characters/ink/swatches.png",16,32)
    local mode = id <= 32 and 11 or dye
    local offset = mode <= 8 and (mode-1)*64 or (mode-9)*64+8
    local index = (id-1)%32
    self.tiles:draw(offset+math.floor(index/8)*16+index%8+1,x,y,size,size,0xffffff)
end

local function gallery(self, l, fonts, accent, design)
    local dye = design.dye
    local mx, my = input.position()
    local tiny = l.small and 12 or 15
    local r = l.page
    local name = Ink.motifs[design.motif] or extra[design.motif-32]
    label(fonts.bold, name, r.x+28, r.cy, tiny+1, paper, r.w*0.5-28)
    label(fonts.body, editions[self.page] .. "    " .. self.page .. " / 8", r.x+r.w-28, r.cy, tiny, soft, r.w*0.5-28, "right")
    arrows(r, accent, 4)
    for i, area in ipairs(l.tiles) do
        local id = (self.page-1)*8+i
        local selected = design and design.motif == id
        local hot = UI.hit(area, mx, my)
        local size = math.min(area.w, area.h)*0.89
        local x, y = area.cx-size/2, area.cy-size/2
        box(area, selected and accent or hot and paper or 0xe9e5d9, 8)
        swatch(self,id,dye,x,y,size)
        if selected then circle(area.x+9, area.y+9, 3.5, dark) end
    end
    label(fonts.bold, "Tintenfarbe", l.x, l.dye.cy, tiny, soft, l.size/2)
    label(fonts.bold, Ink.colors[dye] or (dye == 9 and "Mehrfarbig" or "Schwarzweiß"), l.x+l.size, l.dye.cy, tiny, paper, l.size/2, "right")
    for i, area in ipairs(l.colors) do
        local radius = math.min(area.h,area.w)*0.41
        local hot = UI.hit(area,mx,my)
        circle(area.cx, area.cy, radius+2.5, design and design.dye == i and paper or hot and soft or border)
        circle(area.cx, area.cy, radius, Ink.dyes[i] or (i == 9 and 0xe83963 or 0x101010))
        if i >= 9 then
            circle(area.cx+radius*0.32, area.cy, radius*0.61, i == 9 and 0x229ac6 or paper)
            if i == 9 then circle(area.cx-radius*0.24,area.cy+radius*0.42,radius*0.4,0xffce44) end
        end
    end
end

local function controls(self, l, fonts, accent, design)
    local text = l.small and 13 or 16
    local view = self.editor.preview
    local yaw = (view.player.yaw+math.pi)%(2*math.pi)-math.pi
    local values = {design.size.." mm", design.angle.."°", ("%.0f°"):format(math.deg(yaw)),
                    ("%.0f°"):format(math.deg(view.pitch))}
    local stops = {(design.size-12)/338, design.angle/359, yaw/(2*math.pi)+0.5, view.pitch/(2*Camera.tilt)+0.5}
    for i, r in ipairs(l.controls) do
        box(r, UI.hit(r,input.position()) and border or tile, 8)
        label(fonts.body, fields[i], r.cx, r.cy-r.h*0.25, text-1, soft, r.w-42, "center")
        label(fonts.bold, values[i] or "–", r.cx, r.cy+r.h*0.06, text+2, paper, r.w-42, "center")
        local y = r.y+r.h-8*l.scale
        rect(r.x+10,y,r.w-20,2,1,border)
        circle(r.x+10+(r.w-20)*stops[i],y,4*l.scale,accent)
    end
    local r = l.remove
    label(fonts.bold,"Entwurf verwerfen", r.x+r.w/4,r.cy,text,design and 0xffb394 or soft,r.w/2-12,"center")
    label(fonts.bold,"Z   Rückgängig", r.cx+r.w/4,r.cy,text, #self.history>0 and accent or soft,r.w/2-12,"center")
    rect(r.cx,r.y+4,1,r.h-8,0,border)
    rect(r.x,r.y+r.h+3,r.w,1,0,border)
    label(fonts.body,"Dauerhaft · Nur in der Klinik vollständig entfernbar",l.x,l.note,text-2,soft,l.size)
    UI.button(fonts.bold,l.back,"Abbrechen",false,l.small)
    box(l.next,accent,9)
    label(fonts.bold,"Jetzt stechen",l.next.cx,l.next.cy,text+1,dark,l.next.w-16,"center")
end

return function(self, l)
    local fonts, design = self.editor.fonts, self.design
    local accent = self.id == 1 and 0x91e2c6 or 0xffbc9b
    local text = l.small and 13 or 16
    rect(l.stage,0,l.w-l.stage,l.h,0,0x0d1d24)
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
    gallery(self,l,fonts,accent,design)
    controls(self,l,fonts,accent,design)
    box(l.outfit,0xe4122931,8)
    local mode = self.outfit and "V   Studioansicht" or "V   Mit Kleidung"
    label(fonts.bold,mode,l.outfit.cx,l.outfit.cy,text-1,accent,l.outfit.w-10,"center")
    local tip = Rack.draw(self,l,fonts,accent)
    local hint = tip or self.covered and "Unter dem Stoff platziert · V zeigt die Stelle"
        or "Klick setzt Motiv · Ziehen verschiebt Ansicht"
    local hintWidth = math.min(l.stage-12,400)
    local y = l.zoom.y-32*l.scale
    rect((l.stage-hintWidth)/2,y-24*l.scale,hintWidth,48*l.scale,7,0xe4122931)
    label(fonts.bold,hint,l.stage/2,y-10*l.scale,text-1,paper,hintWidth-12,"center")
    label(fonts.body,"Rechts oder Shift + Ziehen dreht · Scrollen zoomt",l.stage/2,y+10*l.scale,text-2,soft,hintWidth-12,"center")
    box(l.zoom,0xe4122931,12)
    label(fonts.bold,Camera.close(self.editor.preview) and "Ganze Figur" or "Nahansicht",l.zoom.cx,l.zoom.cy,text-1,paper,l.zoom.w-12,"center")
end
