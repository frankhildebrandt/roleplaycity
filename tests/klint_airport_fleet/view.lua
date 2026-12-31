-- Draw one part of the airfield without a GPU: luajit tests/klint_airport_fleet/view.lua FILE.bmp KIND DETAIL
-- followed by the camera X Y Z, the target X Y Z, the field of view and the size in pixels.
-- KIND is fire, fuel, cold or cargo at the origin, or "apron" for real placements in world coordinates.
package.path = "./?.lua;./?/init.lua;"..package.path
local Game = require("games.linden")
local Frame = require("games.linden.scenery.city.frame")
local Mesh = require("tests.klint_airport_fleet.mesh")
local ffi = require("ffi")
local file,kind,detail = arg[1],arg[2],tonumber(arg[3])
local camera = {tonumber(arg[4]),tonumber(arg[5]),tonumber(arg[6])}
local target = {tonumber(arg[7]),tonumber(arg[8]),tonumber(arg[9])}
local fov,width,height = tonumber(arg[10] or 45),tonumber(arg[11] or 1280),tonumber(arg[12] or 720)
local grid = require("engine.world").new(Game.layout).grid

local function record()
    local mesh = Mesh.new()
    local seen = {}
    grid:visit(camera[1]-110,camera[3]-110,camera[1]+110,camera[3]+110,function(cell)
        for _,p in ipairs(cell.airfield or {}) do
            if not seen[p] then
                seen[p] = true
                p.draw(Frame.new(mesh,{x=0,z=0},p,detail),unpack(p.args))
            end
        end
    end)
    return mesh
end

local function vehicle()
    local mesh,found = Mesh.new()
    grid:visit(-400,13040,260,13340,function(cell)
        for _,p in ipairs(cell.airfield or {}) do
            if p.args[1]==kind and not found then
                found = true
                p.draw(Frame.new(mesh,{x=0,z=0},{x=0,y=0,z=0,yaw=0},detail),kind)
            end
        end
    end)
    local g = 0.021
    mesh:triangle(-30,g,-30,-30,g,30,30,g,30,0x25706e68)
    mesh:triangle(-30,g,-30,30,g,30,30,g,-30,0x25706e68)
    return mesh
end
local mesh = kind=="apron" and record() or vehicle()

local function normal(t)
    local a,b,c,d,e,f = t[4]-t[1],t[5]-t[2],t[6]-t[3],t[7]-t[1],t[8]-t[2],t[9]-t[3]
    local x,y,z = b*f-c*e,c*d-a*f,a*e-b*d
    local l = math.sqrt(x*x+y*y+z*z)
    return {x/l,y/l,z/l,l}
end
local normals,smooth = {},{}
for i,t in ipairs(mesh) do normals[i] = normal(t) end
for _,g in ipairs(mesh.groups) do
    local shared = {}
    local function key(t,j)
        return ("%d,%d,%d,%d"):format(math.floor(t[j]*1e4+0.5),math.floor(t[j+1]*1e4+0.5),math.floor(t[j+2]*1e4+0.5),t[10])
    end
    for i=g.first,g.last do
        for j=1,7,3 do
            local id = key(mesh[i],j)
            shared[id] = shared[id] or {}
            table.insert(shared[id],i)
        end
    end
    for i=g.first,g.last do
        local n,out = normals[i],{}
        for j=1,7,3 do
            local x,y,z = 0,0,0
            for _,o in ipairs(shared[key(mesh[i],j)]) do
                local m = normals[o]
                if n[1]*m[1]+n[2]*m[2]+n[3]*m[3]>=g.limit-1e-9 then x,y,z = x+m[1]*m[4],y+m[2]*m[4],z+m[3]*m[4] end
            end
            local l = math.sqrt(x*x+y*y+z*z)
            out[#out+1],out[#out+2],out[#out+3] = x/l,y/l,z/l
        end
        smooth[i] = out
    end
end

local function unit(x,y,z)
    local l = math.sqrt(x*x+y*y+z*z)
    return {x/l,y/l,z/l}
end
local function cross(a,b) return a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1] end
local function basis(from,to)
    local forward = unit(to[1]-from[1],to[2]-from[2],to[3]-from[3])
    local right = unit(cross(forward,{0,1,0}))
    return right,{cross(right,forward)},forward
end

-- Orthographic depth from the sun, for shadows below the vehicles and inside the arches.
local sun = unit(0.52,0.74,0.42)
local size,span = 2048,kind=="apron" and 46 or 14
local middle = kind=="apron" and {target[1],0,target[3]} or {0,1,0}
local sr,su,sf = basis({middle[1]+sun[1]*80,middle[2]+sun[2]*80,middle[3]+sun[3]*80},middle)
local function dot(a,x,y,z) return a[1]*x+a[2]*y+a[3]*z end
local function shade(x,y,z)
    x,y,z = x-middle[1],y-middle[2],z-middle[3]
    return (dot(sr,x,y,z)/span+0.5)*size,(dot(su,x,y,z)/span+0.5)*size,dot(sf,x,y,z)
end
local shadow = ffi.new("float[?]",size*size,1e9)

local function fill(ax,ay,bx,by,cx,cy,w,h,put)
    local area = (bx-ax)*(cy-ay)-(by-ay)*(cx-ax)
    if area==0 then return end
    local x0,x1 = math.max(0,math.floor(math.min(ax,bx,cx))),math.min(w-1,math.ceil(math.max(ax,bx,cx)))
    local y0,y1 = math.max(0,math.floor(math.min(ay,by,cy))),math.min(h-1,math.ceil(math.max(ay,by,cy)))
    for y=y0,y1 do
        for x=x0,x1 do
            local px,py = x+0.5,y+0.5
            local u = ((bx-px)*(cy-py)-(by-py)*(cx-px))/area
            local v = ((cx-px)*(ay-py)-(cy-py)*(ax-px))/area
            local t = 1-u-v
            if u>=0 and v>=0 and t>=0 then put(y*w+x,u,v,t) end
        end
    end
end

local function transparent(color) return math.floor(color/2^24)==0x3e end
for _,t in ipairs(mesh) do
    if not transparent(t[10]) then
        local ax,ay,ad = shade(t[1],t[2],t[3])
        local bx,by,bd = shade(t[4],t[5],t[6])
        local cx,cy,cd = shade(t[7],t[8],t[9])
        fill(ax,ay,bx,by,cx,cy,size,size,function(i,u,v,w)
            local d = u*ad+v*bd+w*cd
            if d<shadow[i] then shadow[i] = d end
        end)
    end
end

local right,up,forward = basis(camera,target)
local w,h = 2*width,2*height
local focal = h/2/math.tan(math.rad(fov/2))
local depth,image = ffi.new("float[?]",w*h,1e9),ffi.new("float[?]",3*w*h)
for i=0,w*h-1 do
    local t = math.floor(i/w)/h
    image[3*i],image[3*i+1],image[3*i+2] = 0.42+0.3*t,0.58+0.2*t,0.78+0.08*t
end

local function project(x,y,z)
    x,y,z = x-camera[1],y-camera[2],z-camera[3]
    return dot(right,x,y,z),dot(up,x,y,z),dot(forward,x,y,z)
end

local function lit(x,y,z)
    local sx,sy,sd = shade(x,y,z)
    local sum = 0
    for dx=-1,1 do
        for dy=-1,1 do
            local i,j = math.floor(sx+dx),math.floor(sy+dy)
            if i<0 or j<0 or i>=size or j>=size or shadow[j*size+i]>sd-0.03 then sum = sum+1 end
        end
    end
    return sum/9
end

-- Clip at the near plane, then draw the polygon as a fan.
local function polygon(t,smoothed,n)
    local list = {}
    for j=0,2 do
        local x,y,z = t[3*j+1],t[3*j+2],t[3*j+3]
        local a,b,c = project(x,y,z)
        local s = smoothed
        list[j+1] = {a,b,c,x,y,z,s and s[3*j+1] or n[1],s and s[3*j+2] or n[2],s and s[3*j+3] or n[3]}
    end
    local out,near = {},0.05
    for i,p in ipairs(list) do
        local q = list[i%#list+1]
        if p[3]>=near then out[#out+1] = p end
        if (p[3]>=near)~=(q[3]>=near) then
            local r,m = (near-p[3])/(q[3]-p[3]),{}
            for j=1,9 do m[j] = p[j]+(q[j]-p[j])*r end
            out[#out+1] = m
        end
    end
    return out
end

local function draw(i,t,glass)
    local n = normals[i]
    if (camera[1]-t[1])*n[1]+(camera[2]-t[2])*n[2]+(camera[3]-t[3])*n[3]<=0 then return end
    local flag,color = math.floor(t[10]/2^24),t[10]%2^24
    local r,g,b = (math.floor(color/65536)/255)^2.2,(math.floor(color/256)%256/255)^2.2,(color%256/255)^2.2
    local gloss = (flag==0x3b or flag==0x15 or glass) and 0.35 or flag==0 and 0.14 or 0.03
    local list = polygon(t,smooth[i],n)
    for j=3,#list do
        local p,q,s = list[1],list[j-1],list[j]
        local function screen(v) return w/2+v[1]/v[3]*focal,h/2-v[2]/v[3]*focal end
        local ax,ay = screen(p)
        local bx,by = screen(q)
        local cx,cy = screen(s)
        fill(ax,ay,bx,by,cx,cy,w,h,function(at,u,v,e)
            u,v,e = u/p[3],v/q[3],e/s[3]
            local z = 1/(u+v+e)
            if z>=depth[at] then return end
            u,v,e = u*z,v*z,e*z
            if not glass then depth[at] = z end
            local x,y,d = u*p[4]+v*q[4]+e*s[4],u*p[5]+v*q[5]+e*s[5],u*p[6]+v*q[6]+e*s[6]
            local m = unit(u*p[7]+v*q[7]+e*s[7],u*p[8]+v*q[8]+e*s[8],u*p[9]+v*q[9]+e*s[9])
            local eye = unit(camera[1]-x,camera[2]-y,camera[3]-d)
            local diffuse = math.max(0,dot(sun,m[1],m[2],m[3]))
            local light = diffuse>0 and diffuse*lit(x+0.02*n[1],y+0.02*n[2],d+0.02*n[3])*2.1 or 0
            local ambient = 0.42+0.34*m[2]
            if y<1 and m[2]<0.5 then ambient = ambient*(0.55+0.45*y) end
            local facing = math.max(0,m[1]*eye[1]+m[2]*eye[2]+m[3]*eye[3])
            local sky = (2*facing*m[2]-eye[2])*0.5+0.5
            local mirror = gloss*(0.12+0.88*(1-facing)^4)*sky
            local half = unit(sun[1]+eye[1],sun[2]+eye[2],sun[3]+eye[3])
            local spark = light>0 and gloss*math.max(0,m[1]*half[1]+m[2]*half[2]+m[3]*half[3])^60 or 0
            local cover = glass and 0.1 or 1
            for c,value in ipairs({r,g,b}) do
                local k = 3*at+c-1
                image[k] = image[k]*(1-cover)+cover*value*(ambient+light)+mirror*(0.7+0.1*c)+spark
            end
        end)
    end
end
for i,t in ipairs(mesh) do if not transparent(t[10]) then draw(i,t,false) end end
for i,t in ipairs(mesh) do if transparent(t[10]) then draw(i,t,true) end end

-- Average four samples and write a 24 bit bitmap.
local stride = math.ceil(width*3/4)*4
local bytes = ffi.new("uint8_t[?]",stride*height)
for y=0,height-1 do
    for x=0,width-1 do
        for c=0,2 do
            local sum = 0
            for _,o in ipairs({0,1,w,w+1}) do
                local v = image[3*((2*y)*w+2*x+o)+c]
                sum = sum+(v/(1+0.25*v))^(1/2.2)
            end
            bytes[(height-1-y)*stride+3*x+2-c] = math.min(255,math.max(0,sum/4*255))
        end
    end
end
local header = ffi.new("uint32_t[13]",stride*height+54,0,54,40,width,height,1+24*65536,0,stride*height,2835,2835,0,0)
local out = assert(io.open(file,"wb"))
out:write("BM",ffi.string(header,52),ffi.string(bytes,stride*height))
out:close()
print(("%s: %d x %d, %d triangles"):format(file,width,height,#mesh))
