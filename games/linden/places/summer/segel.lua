local C = require("games.linden.scenery.traces.palette")
local Cloth = require("games.linden.places.summer.cloth")
local panels = {0xef5b4a,0xffbb39,0x178f96,0xffe6a3,0xe05b73,0x41b7ae}
local masts = {}
for i = 0, 3 do
    for s = -1, 1, 2 do
        local y = 4.27+s*(i%2 == 0 and -1 or 1)
        masts[#masts+1] = {0.337,0.337,y+0.29, x=(i-1.5)*6.4, z=s*3.86, y=y}
    end
end

-- Cut the three edges inwards and let the centre sag between the corner rings.
local function sail(k, a, b, c, tint)
    if k.detail == 2 then
        Cloth.triangle(k,a.x,a.y,a.z, b.x,b.y,b.z, c.x,c.y,c.z,tint)
        return
    end
    local x,y,z = (a.x+b.x+c.x)/3, (a.y+b.y+c.y)/3-0.534, (a.z+b.z+c.z)/3
    local function edge(p, q)
        local u,v,w = (p.x+q.x)*0.46+x*0.08, (p.y+q.y)/2-0.256, (p.z+q.z)*0.46+z*0.08
        Cloth.triangle(k,x,y,z, p.x,p.y,p.z, u,v,w,tint)
        Cloth.triangle(k,x,y,z, u,v,w, q.x,q.y,q.z,tint)
        if k.detail == 0 then
            k:rod(p.x,p.y,p.z, u,v,w, 0.023,C.cream,3)
            k:rod(u,v,w, q.x,q.y,q.z, 0.023,C.cream,3)
        end
    end
    edge(a,b)
    edge(b,c)
    edge(c,a)
end

local function draw(k)
    for _, m in ipairs(masts) do
        k:post(m.x,-0.05,m.z, 0.136,m.y+0.34,C.wood,0.095,6)
        if k.detail < 2 then
            k:post(m.x,m.y-0.115,m.z, 0.128,0.186,C.rope)
            k:post(m.x,0,m.z, 0.162,0.29,C.iron)
        end
    end
    for i = 1, 5, 2 do
        sail(k,masts[i],masts[i+1],masts[i+3],panels[i])
        sail(k,masts[i],masts[i+2],masts[i+3],panels[i+1])
    end
end

return {parts = masts, draw = draw}
