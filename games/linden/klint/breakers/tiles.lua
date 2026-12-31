-- Align the joints across all strips of a floor, stopping at the stair opening.
return function(k,x,y,z,w,h,d,color)
    k:box(x,y,z,w,h,d,color)
    local top = y+h/2+0.002
    for i=math.ceil((x-w/2)/1.2),math.floor((x+w/2)/1.2) do
        k:joint(i*1.2,top,z,0.007,d,0.34)
    end
    for i=math.ceil((z-d/2)/0.8),math.floor((z+d/2)/0.8) do
        k:joint(x,top,i*0.8,w,0.007,0.34)
    end
end
