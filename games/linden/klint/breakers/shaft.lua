-- Recess the panes into the mullions. The corner posts wrap both faces of the end wall.
return function(box,wall,u,mid,front,back,height,metal,glass)
    local length = front-back
    local pane = wall(u,mid,(front+back)/2,0.075,height-0.024,length-0.12,glass)
    for i=0,3 do
        box(u,mid,front-i*length/3,0.11,height,0.14,metal)
    end
    return pane
end
