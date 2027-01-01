-- The cross section of a joint between two panels: the distance from its middle and the depth below the metal. The
-- edges are bevelled, so they catch the light. The floor is lacquered, because only lacquer gets a rim where a door is cut.
local Joint = {
    full = {{-0.0065,0}, {-0.004,0.002}, {-0.004,0.009}, {0.004,0.009}, {0.004,0.002}, {0.0065,0}},
    half = {{0,0.009}, {0.004,0.009}, {0.004,0.002}, {0.0065,0}},
    edge = 0.0065, floor = 0.009, color = 0x3d151b1f,
}

-- Insert a joint into a rising list of places, or a single place for a simple body.
function Joint.insert(list, place, near, make)
    if not near then
        list[#list+1] = make(place, 0)
        return
    end
    for _, step in ipairs(Joint.full) do list[#list+1] = make(place + step[1], step[2]) end
end

-- Everything that touches the floor of a joint is dark.
function Joint.deep(...)
    for i = 1, select("#", ...) do
        if select(i, ...).sink == Joint.floor then return true end
    end
    return false
end

return Joint
