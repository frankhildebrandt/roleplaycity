local Patina = {}

-- A scraped edge exposes the undercoat in two splinters and a wider flake.
function Patina.chip(k,x,y,z,w,h,color)
    k:tri(x-w/2,y,z, x-w*0.13,y-h,z, x+w*0.26,y,z,color)
    k:tri(x,y-h*0.84,z, x+w*0.34,y-h*0.58,z, x+w*0.12,y-h*0.46,z,color)
    k:tri(x+w*0.29,y,z, x+w*0.38,y-h*0.37,z, x+w/2,y,z,color)
end

-- Moisture breaks into separate runs just below the projecting rim.
function Patina.runs(k,x,y,z,h,color)
    k:tri(x-0.058,y,z, x-0.025,y-h,z, x+0.013,y,z,color)
    k:tri(x+0.019,y,z, x+0.028,y-h*0.72,z, x+0.065,y,z,color)
    k:tri(x+0.083,y,z, x+0.096,y-h*0.35,z, x+0.106,y,z,color)
end

-- Leave a dry gap in the uneven ring left by a cup or bottle.
function Patina.ring(k,x,y,z,r,color)
    local u,v,t = 1,0,0.82
    for i=1,9 do
        local a = i*math.pi/5
        local c,s = math.cos(a),math.sin(a)
        local q = 0.79+0.05*(i%3)
        k:tri(x+r*u,y,z+r*v, x+r*t*u,y,z+r*t*v, x+r*c,y,z+r*s,color)
        k:tri(x+r*t*u,y,z+r*t*v, x+r*q*c,y,z+r*q*s, x+r*c,y,z+r*s,color)
        u,v,t = c,s,q
    end
end

return Patina
