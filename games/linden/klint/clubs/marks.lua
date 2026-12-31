local Marks = {}

-- The two halves are displaced by the same fraction of a radius as the dance floor.
function Marks.record(k,ink)
    for s=-1,1,2 do
        local x,y = s*0.027,-s*0.045
        for _,r in ipairs({0.3,0.22,0.083}) do
            local u,v = x,y+r
            for i=1,10 do
                local a = i*math.pi/10
                local l,h = x+s*r*math.sin(a),y+r*math.cos(a)
                k:rod(u,v,0,l,h,0,0.016,ink)
                u,v = l,h
            end
        end
    end
end

-- A short bill, a folded wing and forked tail above the brass perch.
function Marks.finch(k,ink)
    k:cord(0.022,ink,{-0.36,-0.23,0, -0.22,-0.04,0, -0.11,0.08,0, -0.03,0.12,0,
        0.05,0.26,0, 0.19,0.29,0, 0.26,0.22,0, 0.39,0.15,0, 0.23,0.13,0,
        0.21,-0.01,0, 0.14,-0.12,0, 0.02,-0.16,0, -0.15,-0.1,0, -0.36,-0.23,0})
    k:cord(0.016,ink,{-0.29,-0.186,0, 0.04,0.06,0, 0.044,-0.021,0, -0.15,-0.1,0})
    k:ball(0.15,0.202,0,0.027,ink)
    for s=-1,1,2 do k:rod(0.02+s*0.046,-0.15,0,0.05+s*0.046,-0.25,0,0.014,ink) end
    k:rod(-0.15,-0.27,0,0.29,-0.24,0,0.018,ink)
end

return Marks
