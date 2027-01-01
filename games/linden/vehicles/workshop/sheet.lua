-- Buttons and the colour chart beside a car on the stage. A sheet keeps its page of the chart as `page` and the areas
-- that can be clicked in `layout.items`.
local Panel = require("games.linden.ui.panel")
local Palette = require("games.linden.palette")
local Sheet = {}
local paper, mint, soft, ink = 0xfff9ee, 0x91e2c6, 0xaac0c2, 0x11232a

function Sheet.layout(count)
    local layout = Panel.layout(count, 10)
    layout.items = {}
    return layout
end

function Sheet.hit(layout, x, y)
    for _, button in ipairs(layout.items) do
        if Panel.hit(button, x, y) then return button.action end
    end
end

function Sheet.area(l, r, id)
    r.action = id
    l.items[#l.items+1] = r
    return r
end

function Sheet.split(row, index, count)
    local width = row.w/count
    return {x = row.x+(index-1)*width+2, w = width-4, cx = row.x+(index-0.5)*width,
            y = row.y, h = row.h, cy = row.cy}
end

function Sheet.button(l, fonts, r, id, label, active)
    Panel.button(fonts.bold, Sheet.area(l, r, id), label, active, l.small or r.h < 35)
end

-- One page of the chart in the first eight rows. `choice` makes the action of a colour, `page` turns the page.
function Sheet.palette(self, l, fonts, value, choice)
    local rows, size = l.rows, l.small and 13 or 16
    local x = l.x + l.size*0.27
    local width = (l.size+l.x-x)/8
    for i = 1, 8 do
        local family = Palette.families[(self.page-1)*8+i]
        local row = rows[i]
        Panel.label(fonts.body, family.name, l.x, row.cy, size, soft, x-l.x-5)
        for j, index in ipairs(family.ids) do
            local r = Sheet.area(l, {x = x+(j-1)*width, y = row.y, w = width, h = row.h}, choice(index))
            local hot = Panel.hit(r, input.position())
            local pad = value == index and 4 or 2
            if hot or value == index then
                overlay.rect(r.x,r.y,r.w,r.h,6, value == index and mint or paper)
            end
            overlay.rect(r.x+pad, r.y+pad, r.w-2*pad, r.h-2*pad, 4, Palette.palette[index])
            if value == index then
                overlay.circle(r.x+r.w/2,row.cy,4,ink)
                overlay.circle(r.x+r.w/2,row.cy,2,paper)
            end
        end
    end
end

function Sheet.turn(self, l, fonts, r)
    Sheet.button(l, fonts, r, "page", "Palette  " .. self.page .. " / 2   >")
end

return Sheet
