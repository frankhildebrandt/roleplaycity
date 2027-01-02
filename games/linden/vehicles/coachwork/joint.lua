-- The cross section of a joint between two panels: the distance from its middle and the depth below the metal. It is a
-- shallow hollow whose paint runs into a dark line. A deep groove would hide its floor from aside, and a hard edge
-- would fall apart into dots as soon as it is thinner than a pixel. The line is lacquered, because only lacquer gets a
-- rim where a door is cut.
local Joint = {floor = 0.0014, edge = 0.0105, color = 0x3d11171a}
Joint.half = {{0,Joint.floor}, {0.003,Joint.floor}, {Joint.edge,0}}
Joint.full = {{-Joint.edge,0}, {-0.003,Joint.floor}, {0.003,Joint.floor}, {Joint.edge,0}}

-- Insert a joint into a rising list of places, or a single place for a simple body.
function Joint.insert(list, place, near, make)
    if not near then
        list[#list+1] = make(place, 0)
        return
    end
    for _, step in ipairs(Joint.full) do list[#list+1] = make(place + step[1], step[2]) end
end

-- The colour of a place at the bottom of a joint. Other places take that of their panel.
function Joint.tint(place)
    return place.sink == Joint.floor and Joint.color or nil
end

-- From afar a dark ribbon on the metal stands for a joint. It follows a path of places with the offset {a, b} to both sides.
function Joint.ribbon(body, surface, path, half)
    local rows = {}
    for i, p in ipairs(path) do
        rows[i] = {{p[1] - half[1], p[2] - half[2], sink = -0.004}, {p[1] + half[1], p[2] + half[2], sink = -0.004}}
    end
    body:skin(surface, rows, Joint.color)
end

return Joint
