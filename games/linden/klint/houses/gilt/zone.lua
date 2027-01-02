-- One zone of a wall: the masonry between two heights with its rows of windows. Close by the panes lie deep in it. High above the
-- street they are flush and, a little further away, lose their sills.
local M = require("games.linden.scenery.materials")
local Zone = {}
local deep,corner = 0.2,0.92
local shadow = M.concrete+0x8d8472

-- Masonry between the groups, with the stones of the corners in their own colour. They end at the outer groups.
local function piers(s,axes,z)
    local left,right = -s.half,s.half
    if z.corner then
        local wide = math.min(corner,right-axes[#axes].to)
        s:panel(left,left+wide,z.low,z.high,z.corner)
        s:panel(right-wide,right,z.low,z.high,z.corner)
        left,right = left+wide,right-wide
    end
    for _,a in ipairs(axes) do
        s:panel(left,a.from,z.low,z.high,z.color)
        left = a.to
    end
    s:panel(left,right,z.low,z.high,z.color)
end

-- Channels between the courses of the base.
local function joints(s,axes,z)
    for y=z.low+z.joint,z.high-0.3,z.joint do
        if y>0.55 then
            local left = -s.half
            for _,a in ipairs(axes) do
                s:panel(left,a.from,y-0.022,y+0.022,shadow,0.012)
                left = a.to
            end
            s:panel(left,s.half,y-0.022,y+0.022,shadow,0.012)
        end
    end
end

local function window(s,a,row,z,rich)
    local low,high,glass = row.low,row.high,M.framed(z.pane(a,row))
    local back = rich and -deep or 0
    for i,sash in ipairs(a.sashes) do
        s:panel(sash.from,sash.to,low,high,glass,back)
        if i>1 then s:panel(a.sashes[i-1].to,sash.from,low,high,z.post or z.color) end
        if rich then
            s:flank(sash.from,low,high,-deep,0,z.color,1)
            s:flank(sash.to,low,high,-deep,0,z.color,-1)
        end
    end
    if rich then s:shelf(a.from,a.to,high,-deep,0,z.color,true) end
end

-- A stone under each group and, on brick, one above it.
local function stones(s,a,row,z,rich)
    local from,to,y = a.from-0.14,a.to+0.14,row.low
    s:panel(from,to,y-0.15,y,z.trim,0.1)
    if rich then
        s:shelf(from,to,y,-deep,0.1,z.trim)
        s:shelf(from,to,y-0.15,0,0.1,z.trim,true)
    end
    if z.lintel then s:panel(a.from-0.1,a.to+0.1,row.high,row.high+0.25,z.trim,0.03) end
end

-- A row of one group and the wall below it. The fill between two rows may have a colour of its own.
local function storey(s,a,row,z,y)
    local detail = s.k.detail
    local rich = row.low<(detail==0 and not z.plain and 40 or detail<2 and 16 or 0)
    s:panel(a.from,a.to,y,row.low,y>z.low and z.fill and z.accent:find(a.letter,1,true) and z.fill or z.color)
    window(s,a,row,z,rich)
    if detail<2 or detail==2 and not z.plain and row.low<32 then stones(s,a,row,z,rich) end
end

-- Rows run from the lowest to the highest.
function Zone.draw(s,axes,z)
    piers(s,axes,z)
    if z.joint and s.k.detail<2 then joints(s,axes,z) end
    for _,a in ipairs(axes) do
        local y = z.low
        for _,row in ipairs(z.rows) do
            storey(s,a,row,z,y)
            y = row.high
        end
        s:panel(a.from,a.to,y,z.high,z.color)
    end
end

return Zone
