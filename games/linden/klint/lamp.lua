-- Report a lamp that belongs to a building. Only one in the open counts as a street lamp, which reaches much farther and
-- stays visible for miles. A room throws the light back, so the same fixture needs less power there. The wider radius
-- reaches the corners before the shadow map of the lamp is ready.
return function(renderer,x,y,z,radius,color,power,open)
    if open then return renderer:light(x,y,z,radius,color,power,true) end
    renderer:light(x,y,z,1.12*radius,color,power/1.6,false)
end
