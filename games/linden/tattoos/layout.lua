local Layout = {tabs = {"Kopf", "Rumpf", "Arme", "Hände", "Beine", "Füße"}, starts = {1, 11, 25, 33, 37, 45}}
local Camera = require("games.linden.tattoos.camera")
local Rack = require("games.linden.tattoos.rack")
local function rect(x, y, w, h)
    return {x = x, y = y, w = w, h = h, cx = x+w/2, cy = y+h/2}
end

-- Grid positions are shared by hit testing and rendering. Scale vertically to compact laptop screens.
function Layout.new(studio)
    local w, h = window.size()
    local side = math.min(w*0.57, math.max(340, math.min(540, w*0.4)))
    local stage = w-side
    local scale = math.min(1.2, h/800)
    local pad = math.min(side*0.06, math.max(12, 24*scale))
    local x, size = stage+pad, side-2*pad
    local function row(y, height, index, count, gap)
        count, gap = count or 1, gap or 6*scale
        local width = (size-gap*(count-1))/count
        return rect(x+((index or 1)-1)*(width+gap), y*scale, width, height*scale)
    end
    local layout = {
        w=w, h=h, stage=stage, x=x, size=size, scale=scale, small=h < 640,
        title=41*scale, number=42*scale, tabs={}, tiles={}, colors={}, controls={},
        confirm=row(566,52), region=row(112,50), page=row(175,32), dye=row(391,30), remove=row(655,40),
        note=718*scale, back=row(741,45,1,2), next=row(741,45,2,2), angles={},
        zoom=rect(stage*0.5-72, h-54*scale, 144, 34*scale),
        outfit=rect(stage/2-math.min(104,stage/2-8),12,math.min(208,stage-16),math.max(26,34*scale)),
    }
    layout.previewBottom = layout.zoom.y-62*scale
    Rack.layout(layout, studio and Camera.close(studio.editor.preview))
    for i = 1, #Layout.tabs do layout.tabs[i] = row(74,31,i,#Layout.tabs,3) end
    for i = 1, 8 do
        layout.tiles[i] = row(i <= 4 and 217 or 300, 77, 1+(i-1)%4, 4)
    end
    for i = 1, 10 do layout.colors[i] = row(427,38,i,10,3) end
    for i = 1, 4 do
        layout.controls[i] = row(i <= 2 and 485 or 566, 72, 1+(i-1)%2, 2)
    end
    return layout
end

return Layout
