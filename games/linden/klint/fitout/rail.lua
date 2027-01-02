local steel = 0x8f9896

-- A cushioned cap rail on wall brackets, returned to the wall at both ends. Dir points from the wall into the passage.
return function(b,side,line,a,c,dir,color)
    local span,at = c-a,line+dir*0.082
    local function piece(u,y,v,w,h,d,tint)
        if side then b:box(v,y,u,d,h,w,tint) else b:box(u,y,v,w,h,d,tint) end
    end
    piece((a+c)/2,0.9,at,span,0.115,0.038,color)
    for _,u in ipairs({a+0.019,c-0.019}) do piece(u,0.9,line+dir*0.04,0.038,0.115,0.08,color) end
    local n = math.max(1,math.ceil(span/1.3))
    for i=1,n do piece(a+span*(i-0.5)/n,0.872,line+dir*0.035,0.045,0.04,0.07,steel) end
end
