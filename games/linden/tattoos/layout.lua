local Catalog = require("games.linden.tattoos.catalog")
local Camera = require("games.linden.tattoos.camera")
local Layer = require("games.linden.tattoos.layer")
local Rack = require("games.linden.tattoos.rack")
local Layout = {tabs = {"Kopf", "Rumpf", "Arme", "Hände", "Beine", "Füße"}, starts = {1, 11, 25, 33, 37, 45}}
Layout.styleColumns = 4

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
        title=32*scale, number=33*scale, tabs={}, tiles={}, colors={}, controls={},
        confirm=row(566,52), region=row(98,42), page=row(148,36), dye=row(338,24), tools={},
        note=715*scale, back=row(741,45,1,2), next=row(741,45,2,2),
        zoom=rect(stage*0.5-72, h-54*scale, 144, 34*scale),
        outfit=rect(stage/2-math.min(104,stage/2-8),12,math.min(208,stage-16),math.max(26,34*scale)),
    }
    layout.previewBottom = layout.zoom.y-62*scale
    Rack.layout(layout, studio and Camera.close(studio.editor.preview))
    if studio and studio.catalogue then
        layout.groups, layout.bands = {}, {}
        local columns = Layout.styleColumns
        local step = 512 / math.ceil(#Catalog.groups/columns)
        for i = 1, #Catalog.groups do
            layout.groups[i] = row(66+math.floor((i-1)/columns)*step, step-5, 1+(i-1)%columns, columns)
        end
        for i = 1, #Catalog.bands do
            layout.bands[i] = row(i <= 12 and 619 or 671, 47, 1+(i-1)%12, 12, 3)
        end
        layout.close = row(741,45)
        return layout
    end
    for i = 1, #Layout.tabs do layout.tabs[i] = row(59,32,i,#Layout.tabs,3) end
    for i = 1, 4 do layout.tools[i] = row(650,40,i,4) end
    if studio and studio.listing then
        require("games.linden.tattoos.layers").layout(layout, studio, row)
    else
        layout.browse = row(148,36,3,3)
        layout.page = rect(x,layout.page.y,layout.browse.x-x-6*scale,layout.page.h)
        local ids = Catalog.groups[studio and studio.page or 1].ids
        local columns = #ids/2
        for i = 1, #ids do
            layout.tiles[i] = row(i <= columns and 191 or 265, 68, 1+(i-1)%columns, columns)
        end
    end
    for i = 1, 10 do layout.colors[i] = row(365,38,i,10,3) end
    for i = 1, 4 do
        layout.controls[i] = row(i <= 2 and 416 or 493, 70, 1+(i-1)%2, 2)
    end
    local band = studio and studio.design and Layer.canWrap(studio.design.motif)
    layout.controls[5] = row(570,70,1,band and 2 or 1)
    if band then layout.wrap = row(570,70,2,2) end
    return layout
end

return Layout
