local names = {"layers", "recenter", "pockets", "undo", "redo", "roles", "slot", "empty", "reset", "cancel", "save",
               "closure", "zoom", "previous", "next"}
local lists = {"gear", "sections", "tabs", "arrangements", "groups", "rows", "places", "manners", "cards", "zones"}

-- Check that no control of an editor screen overlaps another or leaves the window. Buttons nested on purpose and
-- hidden zoom switches are left out.
return function(l, picker)
    local boxes = {}
    local function add(r, name)
        if not r or name == "zoom" and r.w == 0 then return end
        local top = r.top or r.y
        assert(r.w > 0 and r.h > 0 and r.x >= 0 and top >= 0 and r.x+r.w <= l.w+0.001 and r.y+r.h <= l.h+0.001, name)
        for id, other in pairs(boxes) do
            assert(r.x+r.w <= other.x+0.001 or r.y+r.h <= (other.top or other.y)+0.001 or
                other.x+other.w <= r.x+0.001 or other.y+other.h <= top+0.001, name .. " overlaps " .. id)
        end
        boxes[name] = r
    end
    for _, name in ipairs(names) do add(l[name], name) end
    if not picker then add(l.random, "random") end
    for _, name in ipairs(lists) do
        for i, area in ipairs(l[name] or {}) do
            add(area, name .. i)
            if area.image then assert(area.image.h >= 24 and area.image.w >= 24) end
        end
    end
    return l
end
