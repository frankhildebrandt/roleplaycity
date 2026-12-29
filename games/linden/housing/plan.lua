local wall, gap, paper = 0x386063, 0xf6f7f5, 0xe4eeea

-- Draw the same door openings as the venue. Numbered discs are the actual placement pivots.
return function(ui, flat, x, y, width, height, selected)
    if not flat.split then return end
    local w, h = flat.right-flat.left, flat.front-flat.back
    local scale = math.min((width-18)/w, (height-18)/h)
    x, y = x+(width-w*scale)/2, y+(height-h*scale)/2
    local function px(u) return x + (u-flat.left)*scale end
    local function py(v) return y + (flat.front-v)*scale end
    local right, bottom, split, divider = px(flat.right), py(flat.back), py(flat.split), px(flat.divider)
    local door = px(flat.door.x)
    overlay.rect(x, y, right-x, bottom-y, 0, paper)
    overlay.rect(math.min(door, divider), split, math.abs(door-divider), bottom-split, 0, 0xd7e7ea)
    overlay.rect(x, y, right-x, split-y, 0, 0xefe8d7)
    overlay.line(x, y, right, y, 3, wall)
    overlay.line(x, bottom, right, bottom, 3, wall)
    overlay.line(x, y, x, bottom, 3, wall)
    overlay.line(right, y, right, bottom, 3, wall)
    overlay.line(divider, split, divider, bottom, 2, wall)
    overlay.line(x, split, right, split, 2, wall)
    for _, u in ipairs({flat.bath, flat.bedroom}) do
        overlay.line(px(u-.60), split, px(u+.60), split, 3, gap)
    end
    overlay.line(door, py(flat.door.z+.60), door, py(flat.door.z-.60), 4, gap)
    overlay.circle(door, py(flat.door.z), 3, flat.color)
    local outer = door == x and right or x
    ui:text("Bad", (door+divider)/2, (split+bottom)/2, 14, wall, math.abs(door-divider)-6, "center")
    if not selected then
        ui:text("Wohnen", (x+right)/2, (y+split)/2, 15, wall, right-x-10, "center", "bold")
        ui:text("Schlafen", (outer+divider)/2, (split+bottom)/2, 14, wall, math.abs(outer-divider)-6, "center")
        return
    end
    for i, spot in ipairs(flat.slots) do
        local cx, cy = px(spot.x), py(spot.z)
        local hot = ui:area("@slot " .. i, cx-14, cy-14, 28, 28)
        overlay.circle(cx, cy, 12, gap)
        overlay.circle(cx, cy, 10.5, (selected == i or hot) and flat.color or 0xffffff)
        ui:text(tostring(i), cx, cy, 14, (selected == i or hot) and 0xffffff or wall, 18, "center", "bold")
    end
end
