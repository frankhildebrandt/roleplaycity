local Catalog = require("games.linden.tattoos.catalog")
local Ink = require("games.linden.tattoos.codec")
local UI = require("games.linden.ui.panel")
local label, rect, circle = UI.label, overlay.rect, overlay.circle
local dark, paper, soft, tile, border = 0x10232b, 0xfff9eb, 0xaac6c8, 0x1e363e, 0x395158
local Gallery = {}

local function swatch(self, id, dye, x, y, size)
    local sheet = Catalog.groups[Catalog.pages[id]].sheet
    if sheet then
        local book = sheet.name
        self[book] = self[book] or overlay.Tiles.new("assets/characters/ink/"..book.."-swatches.png",
                                                    32, math.ceil(10*sheet.count/32))
        local at = (dye-1)*sheet.count + id-sheet.offset
        return self[book]:draw(at,x,y,size,size,0xffffff)
    end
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

Gallery.swatch = swatch

local function sample(self, area, id, selected, accent, caption)
    local fill = selected and accent or UI.hit(area,input.position()) and paper or 0xe9e5d9
    rect(area.x,area.y,area.w,area.h,7,fill)
    local size = math.min(area.w, area.h-(caption or 0))*0.9
    swatch(self,id,self.design.dye,area.cx-size/2,area.cy-(caption or 0)/2-size/2,size)
end

function Gallery.browser(self, l, fonts, accent)
    local text = l.small and 11 or 14
    for i, area in ipairs(l.groups) do
        local group = Catalog.groups[i]
        local mark = self.catalogue == i
        local id = Catalog.pages[self.design.motif] == i and self.design.motif or group.ids[1]
        local space = math.min(area.h*0.39,text+6)
        sample(self,area,id,mark,accent,space)
        label(fonts.bold,group.name,area.cx,area.y+area.h-space/2-1,text,dark,area.w-7,"center")
    end
    label(fonts.bold,"Rundum · "..#Catalog.bands.." Bänder",l.x,598*l.scale,text+2,accent,l.size)
    for i, area in ipairs(l.bands) do
        local id = Catalog.bands[i]
        sample(self,area,id,self.design.wrap and self.design.motif == id,accent)
    end
    UI.button(fonts.bold,l.close,"Zurück zum Entwurf",false,l.small)
end

function Gallery.palette(self, l, fonts, accent)
    local design = self.design
    local group = Catalog.groups[self.page]
    local dye, tiny = design.dye, l.small and 12 or 15
    local mx, my = input.position()
    local name = Catalog.names[design.motif]
    for i, area in ipairs(l.tiles) do
        local id = group.ids[i]
        local selected = design.motif == id
        if UI.hit(area,mx,my) then name = Catalog.names[id] end
        sample(self,area,id,selected,accent)
        if selected then circle(area.x+8,area.y+8,3,dark) end
    end
    label(fonts.bold,name,l.x,l.dye.cy,tiny,soft,l.size*0.6)
    label(fonts.bold, Ink.colors[dye] or (dye == 9 and "Mehrfarbig" or "Schwarzweiß"), l.x+l.size, l.dye.cy, tiny, paper, l.size*0.4, "right")
    Gallery.colors(self,l)
end

function Gallery.colors(self, l)
    local design = self.design
    local mx, my = input.position()
    for i, area in ipairs(l.colors) do
        local radius = math.min(area.h,area.w)*0.41
        local hot = UI.hit(area,mx,my)
        circle(area.cx, area.cy, radius+2.5, design.dye == i and paper or hot and soft or border)
        circle(area.cx, area.cy, radius, Ink.dyes[i] or (i == 9 and 0xe83963 or 0x101010))
        if i >= 9 then
            circle(area.cx+radius*0.32, area.cy, radius*0.61, i == 9 and 0x229ac6 or paper)
            if i == 9 then circle(area.cx-radius*0.24,area.cy+radius*0.42,radius*0.4,0xffce44) end
        end
    end
end

return Gallery
