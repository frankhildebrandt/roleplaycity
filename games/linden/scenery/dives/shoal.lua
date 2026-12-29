local sin,cos = math.sin,math.cos

-- Profiles of the long-snouted pipefish, silver herring and striped freshwater perch.
local function fish(g,x,y,z,size,kind)
    local height = size*(kind == 1 and 0.08 or 0.29)
    local fin = kind == 3 and 0xe96726 or 0xefbf50
    local body = kind == 1 and 0x9dae5f or kind == 2 and 0x94b6bf or 0x839957
    local function point(a,b,c)
        return x+a*size, y+b*height, z+c*height
    end
    local function sail(a,b,c,d,e,f,color)
        local ax,ay,az = point(a,b,0)
        local bx,by,bz = point(c,d,0)
        local cx,cy,cz = point(e,f,0)
        g:triangle(ax,ay,az, bx,by,bz, cx,cy,cz,color)
        g:triangle(cx,cy,cz, bx,by,bz, ax,ay,az,color)
    end
    g:oval(x,y,z, size,height,height*0.54,7,body)
    g:oval(x,y-height*0.38,z, size*0.87,height*0.66,height*0.49,6,0xcedab8)
    sail(-0.82,0,-1.34,1.2,-1.24,0,fin)
    sail(-0.82,0,-1.34,-1.2,-1.24,0,fin)
    sail(-0.6,0.6, -0.34,1.63, 0.16,0.73,body)
    sail(-0.48,-0.53, -0.39,-1.53, 0.04,-0.8,fin)
    if kind == 1 then
        g:tube(x+size*0.78,y,z, x+size*1.65,y,z, height*0.44,height*0.29,5,body)
    end
    for side=-1,1,2 do
        local u,v,w = point(0.68,0.15,side*0.36)
        g:oval(u,v,w,height*0.22,height*0.22,height*0.10,5,0x14252e)
        if kind == 3 then
            for j=-1,1 do
                local p,q,r = point(j*0.31,0.1,side*0.48)
                g:oval(p,q,r,0.011,height*0.73,0.01,5,0x354738)
            end
        end
    end
end

return function(kind)
    local g = Geometry.new()
    for i=1,kind==1 and 14 or 8 do
        local length = (kind==1 and 0.16 or 0.124)+0.051*sin(i*1.43)^2
        fish(g, 0.41*(i%4-1.5)+0.12*sin(i), 0.22*sin(i*4.15)+0.074*cos(i*7.4),
            0.28*cos(i*8.7),length,kind)
    end
    g:upload()
    return g
end
