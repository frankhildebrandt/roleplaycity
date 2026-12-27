local Layout = require("games.linden.tattoos.layout")
local Ink = require("games.linden.tattoos.codec")
local UI = require("games.linden.ui.panel")
local label, rect, circle = UI.label, overlay.rect, overlay.circle
local dark, paper, soft, tile, border = 0x10232b, 0xfff9eb, 0xaac6c8, 0x1e363e, 0x395158
local fields = {"Größe", "Drehung", "Horizontal", "Vertikal"}
local editions = {"Seefahrt", "Hafen", "Botanik", "Natur"}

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

local function gallery(self, l, fonts, accent, design)
    if not self.tiles then self.tiles = overlay.Tiles.new("assets/characters/ink/flash.png",8,4) end
    local mx, my = input.position()
    local tiny = l.small and 12 or 15
    local r = l.page
    local name = design and Ink.motifs[design.motif] or "Motiv wählen"
    label(fonts.bold, name, r.x+28, r.cy, tiny+1, paper, r.w*0.5-28)
    label(fonts.body, editions[self.page] .. "    " .. self.page .. " / 4", r.x+r.w-28, r.cy, tiny, soft, r.w*0.5-28, "right")
    arrows(r, accent, 4)
    for i, area in ipairs(l.tiles) do
        local id = (self.page-1)*8+i
        local selected = design and design.motif == id
        local hot = UI.hit(area, mx, my)
        local size = math.min(area.w, area.h)*0.89
        local x, y = area.cx-size/2, area.cy-size/2
        box(area, selected and accent or hot and paper or 0xe9e5d9, 8)
        self.tiles:draw(id, x, y, size, size, selected and Ink.dyes[design.dye] or dark)
        if selected then circle(area.x+9, area.y+9, 3.5, dark) end
    end
    label(fonts.bold, "Tintenfarbe", l.x, l.dye.cy, tiny, soft, l.size/2)
    label(fonts.bold, design and Ink.colors[design.dye] or "–", l.x+l.size, l.dye.cy, tiny, paper, l.size/2, "right")
    for i, area in ipairs(l.colors) do
        local radius = math.min(area.h,area.w)*0.41
        local hot = UI.hit(area,mx,my)
        circle(area.cx, area.cy, radius+2.5, design and design.dye == i and paper or hot and soft or border)
        circle(area.cx, area.cy, radius, Ink.dyes[i])
    end
end

local function controls(self, l, fonts, accent, design)
    local text = l.small and 13 or 16
    local values = {}
    if design then
        local pct = (design.size-5)*12.5+100
        values = {tostring(pct):gsub("%.",",").." %", (design.angle*15).."°",
                  ("%+d"):format(design.x-8), ("%+d"):format(design.y-8)}
    end
    for i, r in ipairs(l.controls) do
        box(r, UI.hit(r,input.position()) and border or tile, 8)
        label(fonts.body, fields[i], r.cx, r.cy-r.h*0.18, text-1, soft, r.w-42, "center")
        label(fonts.bold, values[i] or "–", r.cx, r.cy+r.h*0.16, text+2, paper, r.w-42, "center")
        arrows(r, design and accent or soft, l.small and 4 or 5)
    end
    local r = l.remove
    label(fonts.bold,"Motiv entfernen", r.x+r.w/4,r.cy,text,design and 0xffb394 or soft,r.w/2-12,"center")
    label(fonts.bold,"Z   Rückgängig", r.cx+r.w/4,r.cy,text, #self.history>0 and accent or soft,r.w/2-12,"center")
    rect(r.cx,r.y+4,1,r.h-8,0,border)
    rect(r.x,r.y+r.h+3,r.w,1,0,border)
    label(fonts.body,"Q / E   Körperstelle      ·      Pfeile   Motiv und Größe",l.x,l.note,text-2,soft,l.size)
    UI.button(fonts.bold,l.back,"Abbrechen",false,l.small)
    box(l.next,accent,9)
    label(fonts.bold,"Speichern",l.next.cx,l.next.cy,text+1,dark,l.next.w-16,"center")
end

return function(self, l)
    local fonts, design = self.editor.fonts, self.designs[self.region]
    local accent = self.id == 1 and 0x91e2c6 or 0xffbc9b
    local count, text = 0, l.small and 13 or 16
    for _ in pairs(self.designs) do count = count+1 end
    rect(l.stage,0,l.w-l.stage,l.h,0,0x0d1d24)
    label(fonts.serif,self.name,l.x,l.title,text+15,paper,l.size*0.68)
    label(fonts.bold,count .. " / 48",l.x+l.size,l.title,text,accent,l.size*0.28,"right")
    for i, r in ipairs(l.tabs) do
        box(r, self.group == i and accent or tile,6)
        label(fonts.bold,Layout.tabs[i],r.cx,r.cy,text-2,self.group == i and dark or soft,r.w-7,"center")
    end
    box(l.region,tile,8)
    arrows(l.region,accent,5)
    label(fonts.bold,Ink.regions[self.region].name,l.region.cx,l.region.cy,text+3,paper,l.size-68,"center")
    gallery(self,l,fonts,accent,design)
    controls(self,l,fonts,accent,design)
    box(l.outfit,0xe4122931,8)
    label(fonts.bold,self.outfit and "V   Studioansicht" or "V   Eigene Kleidung",l.outfit.cx,l.outfit.cy,text-1,accent,l.outfit.w-10,"center")
    box(l.zoom,0xe4122931,12)
    label(fonts.bold,self.editor.preview.zoom > 0.5 and "Ganze Figur" or "Nahansicht",l.zoom.cx,l.zoom.cy,text-1,paper,l.zoom.w-12,"center")
end
