local Plan = require("games.linden.island.atlas").klint
local Style = require("games.linden.map.style")
local fill = {
    quay = 0x7d8f93, loft = 0x9e7664, tenement = 0x836459, mill = 0x5d6c70,
    estate = 0x787777, finance = 0x526576, luxury = 0x968d78,
}

-- Fill the quays first so adjacent strips have one continuous waterfront.
local function quays(l, margin, color)
    local s = l.scale
    for _, block in ipairs(Plan.blocks) do
        local x, y = l.ox + block.x1*s, l.oy + block.z1*s
        local w, h = (block.x2-block.x1)*s, (block.z2-block.z1)*s
        overlay.rect(x-margin, y-margin, w+2*margin, h+2*margin, margin, color)
    end
end

local function streets(l)
    local s = l.scale
    for _, block in ipairs(Plan.blocks) do
        for x = block.left, block.right-96, 96 do
            for z = block.top, block.bottom-96, 96 do
                local _, style = Plan.district(x+48, z+48)
                local left, top = l.ox + x*s, l.oy + z*s
                if fill[style] then
                    overlay.rect(left+7*s, top+7*s, 82*s, 82*s, 3*s, fill[style])
                    if l.zoom > 1.5 then
                        overlay.rect(left+12*s, top+12*s, 72*s, 72*s, 0, 0x360b252f)
                        overlay.rect(left+12*s, top+46*s, 72*s, 4*s, 0, fill[style])
                    end
                end
            end
        end
    end
end

local function park(l)
    local x, y, s = l.ox + 408*l.scale, l.oy + 11976*l.scale, l.scale
    overlay.rect(x-88*s, y-184*s, 176*s, 368*s, 5*s, 0x447355)
    overlay.line(x, y-184*s, x, y+184*s, 8*s, 0xc2c29c)
    for i = -1, 1 do
        local v = y + i*96*s
        overlay.line(x-88*s, v, x+88*s, v, 5*s, 0xc2c29c)
    end
    overlay.circle(x, y-96*s, 42*s, 0xc2c29c)
    overlay.circle(x, y-96*s, 38*s, 0x2a5b6d)
end

return function(l)
    quays(l, 8, 0x204956)
    quays(l, 4, 0x306272)
    quays(l, 0, 0xddd2bb)
    streets(l)
    park(l)
    for _, bridge in ipairs(Plan.bridges) do
        local x, y = l:point(bridge)
        local span, width = 96*l.scale, math.max(3, 12*l.scale)
        overlay.line(x-span, y, x+span, y, width+2, Style.ink)
        overlay.line(x-span, y, x+span, y, width, Style.gold)
    end
end
