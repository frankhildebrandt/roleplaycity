local Frame = require("games.linden.scenery.city.frame")
local Signals = require("games.linden.klint.signals")
local heights = {red=5.69,amber=5.31,green=4.93}
local abs = math.abs

-- Expand the native shapes into triangles, wound outwards like geometry.cpp.
local function recorder()
    local g = {list={}}
    function g:triangle(...)
        local t = {...}
        local ax,ay,az = t[4]-t[1],t[5]-t[2],t[6]-t[3]
        local bx,by,bz = t[7]-t[1],t[8]-t[2],t[9]-t[3]
        local x,y,z = ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx
        assert(x*x+y*y+z*z>1e-12,"Collapsed face")
        t.nx,t.ny,t.nz = x,y,z
        self.list[#self.list+1] = t
    end
    function g:box(x,y,z,w,h,d,color,yaw)
        local c,s = math.cos(yaw or 0),math.sin(yaw or 0)
        local function face(n,u,v)
            local function at(i,j)
                local a,b,e = (n[1]+i*u[1]+j*v[1])*w/2,(n[2]+i*u[2]+j*v[2])*h/2,(n[3]+i*u[3]+j*v[3])*d/2
                return x+a*c+e*s,y+b,z+e*c-a*s
            end
            local a,b,e = at(-1,-1)
            local i,j,k = at(1,-1)
            local l,m,n2 = at(1,1)
            local o,p,q = at(-1,1)
            self:triangle(a,b,e,i,j,k,l,m,n2,color)
            self:triangle(a,b,e,l,m,n2,o,p,q,color)
        end
        local X,Y,Z = {1,0,0},{0,1,0},{0,0,1}
        face(X,Y,Z) face({-1,0,0},Z,Y) face(Y,Z,X) face({0,-1,0},X,Z) face(Z,X,Y) face({0,0,-1},Y,X)
    end
    g.tubes = 0
    function g:tube(_,_,_,_,_,_,_,tip,n) self.tubes = self.tubes+n*(tip>0 and 4 or 2) end
    return g
end

local function draw(detail,head)
    local g = recorder()
    Signals.draw(Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=head.yaw},detail),head)
    return g
end

local plain,named = {yaw=0},{yaw=0,street="Chain St"}

-- The near model may only spend what the busiest street tile has left. The others stay as they were.
local cost = {}
for detail,expected in pairs({[0]={296,356},{240,300},{60,60}}) do
    for i,head in ipairs({plain,named}) do
        local g = draw(detail,head)
        cost[#cost+1] = #g.list+g.tubes
        assert(#g.list+g.tubes==expected[i],("LOD %d used %d triangles"):format(detail,#g.list+g.tubes))
    end
end

-- Baked tiles must not depend on the order in which a hash table is walked.
local function sequence(detail)
    local g,out = {},{}
    for _,name in ipairs({"box","tube","triangle"}) do
        g[name] = function(_,...) out[#out+1] = name.." "..table.concat({...}," ") end
    end
    Signals.draw(Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=0},detail),named)
    return table.concat(out,"\n")
end
local native = pairs
local function ordered(descending)
    return function(t)
        local keys,i = {},0
        for key in native(t) do keys[#keys+1] = key end
        table.sort(keys,function(a,b)
            if descending then a,b = b,a end
            return tostring(a)<tostring(b)
        end)
        return function()
            i = i+1
            return keys[i],t[keys[i]]
        end
    end
end
for detail=0,2 do
    pairs = ordered(false)
    local first = sequence(detail)
    pairs = ordered(true)
    local second = sequence(detail)
    pairs = native
    assert(first==second,("LOD %d follows the hash order"):format(detail))
end

-- The yellow casting closes on every edge, faces outwards and keeps the size of the old housing.
local near = draw(0,plain).list
local paint = 0x3bd49126
local edges,low,high = {},{9,9,9},{-9,-9,-9}
for _,t in ipairs(near) do
    if t[10]==paint then
        local function key(i) return ("%.5f %.5f %.5f"):format(t[i]+0,t[i+1],t[i+2]) end
        for i=1,7,3 do
            local a,b = key(i),key(i%9+3>9 and 1 or i+3)
            assert(not edges[a.."|"..b],"Doubled edge")
            edges[a.."|"..b] = b.."|"..a
            for j=0,2 do
                low[j+1],high[j+1] = math.min(low[j+1],t[i+j]),math.max(high[j+1],t[i+j])
            end
        end
        assert((t[1]+4.5)*t.nx+(t[2]-5.31)*t.ny+t[3]*t.nz>0,"Inverted face")
    end
end
for _,back in pairs(edges) do assert(edges[back],"Open casting") end
for i,size in ipairs({0.51,1.36,0.4}) do assert(abs(high[i]-low[i]-size)<1e-6) end

-- Share of a lens that stays visible, counting only faces turned towards the eye.
local function visible(list,y,ex,ey,ez)
    local seen,total = 0,0
    for i=-4,4 do
        for j=-4,4 do
            local px,py = i*0.035,j*0.035
            if px*px+py*py<0.143^2 then
                total = total+1
                local ox,oy,oz = -4.5+px,y+py,0.2781
                local dx,dy,dz = ex-ox,ey-oy,ez-oz
                local clear = true
                for _,t in ipairs(list) do
                    local d = t.nx*dx+t.ny*dy+t.nz*dz
                    local s = ((t[1]-ox)*t.nx+(t[2]-oy)*t.ny+(t[3]-oz)*t.nz)/d
                    if d~=0 and s>0 and s<1 then
                        local qx,qy,qz = ox+s*dx,oy+s*dy,oz+s*dz
                        local inside = true
                        for k=1,7,3 do
                            local n = k==7 and 1 or k+3
                            local ux,uy,uz = t[n]-t[k],t[n+1]-t[k+1],t[n+2]-t[k+2]
                            local vx,vy,vz = qx-t[k],qy-t[k+1],qz-t[k+2]
                            inside = inside and (uy*vz-uz*vy)*t.nx+(uz*vx-ux*vz)*t.ny+(ux*vy-uy*vx)*t.nz>=0
                        end
                        if inside then clear = false break end
                    end
                end
                if clear then seen = seen+1 end
            end
        end
    end
    return seen/total
end

-- Drive up in all lanes and stand on both pavements, up to the stop line and out to the last lit lens.
local before,least = draw(1,plain).list,1
for _,z in ipairs({14,18,26,40,65}) do
    for x=-16,8,2 do
        for _,y in pairs(heights) do
            local now,old = visible(near,y,x,1.5,z),visible(before,y,x,1.5,z)
            assert(now>=old-0.001,("Lens hidden at %d, %d · %.2f instead of %.2f"):format(x,z,now,old))
            least = math.min(least,now)
        end
    end
end
assert(least>0.8)

print(("Klint signal heads: %s triangles, closed casting, at least %d%% of each lens in view")
    :format(table.concat(cost,"/"),least*100))
