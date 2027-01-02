-- Report a lamp that belongs to a building. Only one in the open counts as a street lamp, which reaches much farther and
-- stays visible for miles. The reach of one in a room is a multiple of its radius and lights the corners where lamps cast no
-- shadows. Rooms with few lamps can afford a long one, crowded houses would overfill the lamp lists. The power falls with
-- the reach, so that a room keeps its brightness.
return function(renderer,x,y,z,radius,color,power,open,reach)
    if open then return renderer:light(x,y,z,radius,color,power,true) end
    reach = reach or 1.23
    renderer:light(x,y,z,reach*radius,color,power/(1.35*reach^1.5),false)
end
