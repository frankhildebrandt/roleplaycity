-- A fog horn that throws three rings of sound. It lies flat on a wall, everything within half its size.
return function(k,size,color,fine)
    local function ring(r,wide,from,to)
        local count = fine and 10 or 5
        for i=1,count do
            local a,b = from+(to-from)*(i-1)/count,from+(to-from)*i/count
            local p,q = r-wide/2,r+wide/2
            local function at(d,t) return size*(-0.16+d*math.cos(t)),size*d*math.sin(t) end
            local x1,y1 = at(p,a)
            local x2,y2 = at(q,a)
            local x3,y3 = at(q,b)
            local x4,y4 = at(p,b)
            k:tri(x1,y1,0,x2,y2,0,x3,y3,0,color)
            k:tri(x1,y1,0,x3,y3,0,x4,y4,0,color)
        end
    end
    local function quad(a,b,c,d)
        k:tri(a[1]*size,a[2]*size,0,b[1]*size,b[2]*size,0,c[1]*size,c[2]*size,0,color)
        k:tri(a[1]*size,a[2]*size,0,c[1]*size,c[2]*size,0,d[1]*size,d[2]*size,0,color)
    end
    quad({-0.46,-0.07},{-0.22,-0.09},{-0.22,0.09},{-0.46,0.07})
    quad({-0.2,-0.1},{0.04,-0.24},{0.04,0.24},{-0.2,0.1})
    quad({-0.38,-0.3},{-0.3,-0.3},{-0.3,-0.1},{-0.38,-0.1})
    quad({-0.48,-0.36},{-0.2,-0.36},{-0.2,-0.3},{-0.48,-0.3})
    for i=1,3 do ring(0.2+i*0.12,0.05,-0.62,0.62) end
end
