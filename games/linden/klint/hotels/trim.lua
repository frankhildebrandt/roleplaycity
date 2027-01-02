local Trim = {}

local function strip(b,side,line,dir,u,y,w,h,depth,color)
    local at = line+dir*depth/2
    if side then b:box(at,y,u,depth,h,w,color) else b:box(u,y,at,w,h,depth,color) end
end

-- Moulding where a wall meets the ceiling. Side walls run along z, all others along x. Dir points into the room.
function Trim.crown(b,side,line,from,to,dir)
    local color,u,w = b.site.decor.crown,(from+to)/2,to-from
    strip(b,side,line,dir,u,b.h-0.05,w,0.1,0.07,color)
    strip(b,side,line,dir,u,b.h-0.125,w,0.05,0.035,color)
end

-- Skirting and, on request, battened panel and chair rail along one wall. Arguments as for the crown.
function Trim.wall(b,side,line,from,to,dir,panel)
    local c,length = b.site.decor,to-from
    local function put(...) strip(b,side,line,dir,...) end
    local middle = (from+to)/2
    put(middle,0.08,length,0.14,0.035,c.base)
    if not panel then return end
    put(middle,0.55,length,0.8,0.014,c.panel)
    put(middle,0.97,length,0.05,0.045,b.site.trim)
    local count = math.max(1,math.floor(length/0.9+0.5))
    for i=1,count do put(from+length*(i-0.5)/count,0.55,length/count-0.16,0.62,0.024,c.raised) end
end

-- Slabs of two tones, laid as a chequerboard where the house likes it.
function Trim.tiles(k,item)
    local c,size = item.decor,1.2
    local nx,nz = math.floor(item.w/size/2),math.floor(item.d/size/2)
    for i=-nx,nx do
        for j=-nz,nz do
            if (i+j)%2==0 then
                local x,z,r = i*size,j*size,size/2-0.008
                k:tri(x-r,0,z-r, x-r,0,z+r, x+r,0,z+r, c.tile)
                k:tri(x-r,0,z-r, x+r,0,z+r, x+r,0,z-r, c.tile)
            end
        end
    end
end

-- Beams divide the plaster ceiling into fields.
function Trim.coffers(b,w,d)
    local c,y = b.site.decor,b.h
    b:box(0,y-0.006,0,w,0.012,d,c.ceiling)
    local nx,nz = math.floor(w/3.7+0.5),math.floor(d/3.66/2)
    for i=1,nx-1 do b:box(-w/2+i*w/nx,y-0.07,0,0.26,0.14,d,c.crown) end
    for j=-nz,nz do b:box(0,y-0.07,(j-0.5)*3.66,w,0.14,0.26,c.crown) end
end

-- Curtains gathered beside the glass hang from a rail.
function Trim.curtain(k,item)
    for i=0,4 do
        k:box((i-2)*0.095,item.h/2+0.03,(i%2-0.5)*0.05,0.13,item.h-0.08,0.02,item.color,i%2==0 and 30 or -30)
    end
    k:box(0,item.h*0.46,0.045,0.42,0.05,0.03,item.trim)
end

return Trim
