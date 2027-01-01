-- Floors and departments on one board beside the entrance, the newcomer's first decision.
return function(b,x,z,yaw,rows)
    local a = math.rad(yaw)
    local function at(u,d) return x+u*math.cos(a)+d*math.sin(a),z-u*math.sin(a)+d*math.cos(a) end
    local h = 0.34+#rows*0.42
    local u,v = at(0,0.03)
    b:box(u,1.72,v,2.9,h,0.06,b.site.trim,yaw)
    u,v = at(0,0.065)
    b:box(u,1.72+h/2-0.06,v,2.7,0.025,0.012,b.finish.trim,yaw)
    for i,row in ipairs(rows) do
        local y = 1.72+h/2-0.34-(i-1)*0.42
        u,v = at(-1.16,0.07)
        b:box(u,y,v,0.3,0.3,0.02,b.finish.trim,yaw)
        u,v = at(-1.16,0.085)
        b:sign(row[1],u,y,v,0.18,yaw,0x24201c)
        u,v = at(0.2,0.066)
        b:sign(row[2],u,y,v,0.12,yaw)
    end
end
