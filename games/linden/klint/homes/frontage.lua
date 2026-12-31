-- The shop takes the closed bays at one end of the ground floor. Gives their middle and their width.
return function(b)
    local widest
    for _,s in ipairs(b.plans[0].spaces) do
        if s.kind=="solid" and s.z2>b.d/2-0.01 and (not widest or s.x2-s.x1>widest.x2-widest.x1) then widest = s end
    end
    if widest then return (widest.x1+widest.x2)/2,widest.x2-widest.x1 end
end
