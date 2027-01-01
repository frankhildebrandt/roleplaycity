-- A compact cabinet on a wall bracket, turned by the given degrees. The frame stands on the wall and faces the room.
return function(k,y,turn,shell,ring)
    k:box(0,y,0.13,0.05,0.05,0.14,shell)
    local f = k:at(0,y,0.32,turn)
    f:bevel(0,0,0,0.3,0.52,0.28,shell,0.03,0.02,true)
    f:box(0,0,0.141,0.25,0.46,0.006,0x141619)
    for i,p in ipairs({{-0.09,0.095},{0.13,0.05}}) do
        f:loop(0,p[1],0.147,p[2],p[2],0.008,ring,true,i==1 and 20 or 14)
        f:rod(0,p[1],0.143,0,p[1],0.15,p[2]*0.4,ring,10)
    end
end
