-- Conway's cast key faces local +Z on both the airport desk and the return machines.
return function(k,scale)
    local s,ink = scale or 1,0xffedcb
    k:loop(-0.15*s,0,0,0.109*s,0.109*s,0.023*s,ink,true,24)
    k:rod(-0.05*s,0,0,0.25*s,0,0,0.027*s,ink,12)
    for i=1,2 do k:bevel(0.116*i*s,-0.047*s,0,0.043*s,0.091*s,0.042*s,ink,0.005*s) end
end
