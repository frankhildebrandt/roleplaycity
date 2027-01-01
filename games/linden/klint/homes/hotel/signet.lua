-- A tail fin resting in a crescent: the plane is down for the night. Everything lies within one metre times the size.
return function(k,x,y,z,size,color)
    local function point(radius,lift,a) return x+size*radius*math.cos(a),y+size*(lift+radius*math.sin(a)) end
    local function quad(x1,y1,x2,y2,x3,y3,x4,y4)
        k:tri(x1,y1,z,x2,y2,z,x3,y3,z,color)
        k:tri(x1,y1,z,x3,y3,z,x4,y4,z,color)
    end
    local count = k.detail==0 and 14 or 8
    for i=1,count do
        local t,u = (i-1)/count,i/count
        local a,b = math.pi*(1.08+0.84*t),math.pi*(1.08+0.84*u)
        local c,d = math.pi*(1.17+0.66*t),math.pi*(1.17+0.66*u)
        local x1,y1 = point(0.5,0.06,a)
        local x2,y2 = point(0.5,0.06,b)
        local x3,y3 = point(0.566,0.26,d)
        local x4,y4 = point(0.566,0.26,c)
        quad(x1,y1,x2,y2,x3,y3,x4,y4)
    end
    local function at(u,v) return x+size*u,y+size*v end
    local x1,y1 = at(-0.2,-0.2)
    local x2,y2 = at(0.2,-0.2)
    local x3,y3 = at(0.33,0.42)
    local x4,y4 = at(0.15,0.42)
    quad(x1,y1,x2,y2,x3,y3,x4,y4)
end
