local UI = require("games.linden.ui.panel")
local Icons = require("games.linden.character.clothing").labels.swimTop and require("games.linden.editor.gear_icons")
local count = require("games.linden.tattoos.fitting").count
local Rack = {}

-- Keep the edge controls clear of the camera controls.
function Rack.layout(l, compact)
    local rows, margin = math.ceil(count/2), 8
    local step = math.min(76, (l.previewBottom-64)/rows)
    local height = math.min(step-4, 52)
    local width = math.min(154, l.stage*0.215)
    if compact or width < 104 then
        width = Icons and height or math.min(100,l.stage*0.26)
    end
    local top = 56 + (l.previewBottom-56-step*rows)/2
    l.rack = {}
    for i = 1, count do
        local x = i <= rows and margin or l.stage-margin-width
        local y = top + (i-1)%rows*step
        l.rack[i] = {x=x, y=y, w=width, h=height, cx=x+width/2, cy=y+height/2}
    end
end

function Rack.draw(studio, l, fonts, accent)
    local fitting = studio.fitting
    local mx, my = input.position()
    local tip
    for i,r in ipairs(l.rack) do
        local slot = fitting.slots[i]
        local hidden, hot = fitting.hidden[slot.key], UI.hit(r,mx,my)
        local tint = not slot.title and 0x92a6aa or hidden and 0xffb394 or accent
        local icon = Icons and r.h*0.72 or 0
        local text = not Icons or r.w > r.h
        overlay.rect(r.x,r.y,r.w,r.h,8,hot and 0xff284953 or slot.title and 0xe4122931 or 0xa0122931)
        if Icons then Icons(slot.icon, r.x+r.h*0.46,r.cy,r.h*0.51,tint) end
        if text then
            local x = r.x+8+icon
            local width = r.w-icon-16
            local size = math.min(14,r.h*0.38)
            UI.label(fonts.bold,slot.name,x,r.cy-r.h*0.17,size,tint,width)
            UI.label(fonts.body,hidden and "Ausgeblendet" or slot.title or "Frei",x,r.cy+r.h*0.17,size-1,0xfff9ee,width)
        end
        if hidden and Icons then overlay.line(r.x+5,r.y+r.h-5,r.x+r.h-5,r.y+5,1.5,tint) end
        if hot then
            tip = slot.name .. " · " .. (slot.title or "Frei")
            if slot.title then tip = tip .. (hidden and " einblenden" or " ausblenden") end
        end
    end
    return tip
end

return Rack
