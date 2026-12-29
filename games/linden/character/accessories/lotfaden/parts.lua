local Parts = {}

function Parts.bead(mesh, p, radius, color, sides)
    mesh:oval(p[1], p[2], p[3], radius, radius, radius, color, sides)
end

-- Fold a marquise around its midrib. The mounting surface bends it around a ring or over the chest.
function Parts.leaf(mesh, point, x, y, dx, dy, width, enamel, vein)
    local length = math.sqrt(dx*dx + dy*dy)
    local function place(across, t, out)
        local side = across + width*t*(1-t)
        return point(x + dx*t + dy*side/length, y + dy*t - dx*side/length, out + .34*width*t)
    end
    local profile = {
        {0, 0, 0}, {.18, width*.64, width*.26, enamel}, {.44, width, width*.5, enamel},
        {.72, width*.75, width*.38, enamel}, {1, 0, 0, enamel},
    }
    mesh:loft(profile, 8, place)
    if not vein then return end
    local last, gauge = place(0, 0, 0), width*.12
    for i = 2, #profile do
        local t, _, out = unpack(profile[i])
        local p, tip = place(0, t, out+.025*width), width*(.12-.08*t)
        mesh:tube(last, p, gauge, vein, tip)
        last, gauge = p, tip
    end
end

return Parts
