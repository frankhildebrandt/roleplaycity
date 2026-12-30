local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Bays = {}
local iron, zinc = M.iron+0x282e30, M.iron+0x73746b
local wood, brick = M.exterior(M.planks)+0x705038, M.salt+0x58372d
local shadow = M.iron+0x191f21

-- An overhead runner serves the stacked pairs of goods doors below it.
function Bays.hoist(k, x, z, w, h, levels, paint)
    local top = 4.12+h*levels
    k:box(x, top-0.18, z+0.97, 0.26, 0.33, 2.32, paint)
    k:box(x, top-0.36, z+1, 0.41, 0.08, 2.35, iron)
    for i=1,levels do
        local y = 4.12+h*(i-0.5)
        k:box(x, y, z+0.12, w, h-0.24, 0.34, wood)
        k:box(x, y-h/2+0.15, z+0.26, w+0.33, 0.19, 0.94, iron)
        if k.detail==0 then
            k:panel(x, y, z+0.31, 0.08, h-0.3, shadow)
            for s=-1,1,2 do
                local u = x+s*w/4
                local rise, run = h-0.98, w/2-0.19
                k:box(u, y, z+0.34, math.sqrt(run^2+rise^2), 0.13, 0.065, iron, s*math.atan(rise/run))
                for t=-1,1,2 do k:panel(u, y+t*rise/2, z+0.39, w/2-0.09, 0.15, paint) end
            end
        end
    end
    if k.detail>0 then return end
    k:tube(x-0.16,top-0.56,z+1.86, x+0.16,top-0.56,z+1.86, 0.22,0.22,8,iron)
    k:box(x, top-1.11, z+1.86, 0.036, 1.05, 0.036, iron)
    k:box(x, top-1.71, z+1.86, 0.21, 0.31, 0.18, M.iron+0xb68037)
end

-- A sealed bank of axial fans in place of the first row of windows.
function Bays.coolers(k, x, z, w, h, _, paint)
    local y = 4.12+h/2
    local count = math.max(1, math.floor(w/2.1))
    local r = math.min(w/count-0.35,h-0.93)*0.46
    k:box(x, y, z+0.29, w, h-0.4, 0.76, paint)
    k:box(x, y-h/2+0.22, z+0.45, w+0.23, 0.17, 1.18, iron)
    for i=1,count do
        local u = x+(i-(count+1)/2)*w/count
        k:tube(u,y,z+0.62, u,y,z+0.75, r,r,12,shadow)
        if k.detail==0 then
            for j=0,5 do
                local a = j*math.pi/3+0.19*i
                local dx, dy = r*math.cos(a), r*math.sin(a)
                k:tri(u,y,z+0.78, u+dx*0.9,y+dy*0.9,z+0.78,
                      u+dx*0.62-dy*0.38,y+dy*0.62+dx*0.38,z+0.78, zinc)
            end
            k:tube(u,y,z+0.77, u,y,z+0.84, 0.17,0.17,8,iron)
            for j=-2,2 do
                k:panel(u, y+j*r/3, z+0.86, 2*math.sqrt(r^2-(j*r/3)^2), 0.037, iron)
            end
        end
    end
end

-- Ducts pass through a blind brick bay and turn back into the plant.
function Bays.ducts(k, x, z, w, h, levels, paint)
    local top = 4.12+h*levels-0.61
    local count = math.min(4,math.floor(w/0.98))
    k:box(x, (top+5.03)/2, z+0.08, w, top-3.67, 0.29, brick)
    for i=1,count do
        local u, y = x+(i-(count+1)/2)*w/count, top-(i-1)*0.27
        local r = i%2==1 and 0.31 or 0.19
        local metal = i%2==1 and paint or zinc
        k:tube(u,4.87,z+0.69, u,y,z+0.69, r,r,8,metal)
        k:tube(u,y,z+0.13, u,y,z+0.78, r,r,8,metal)
        k:tube(u,4.87,z+0.16, u,4.87,z+0.78, r,r,8,metal)
        if k.detail==0 then
            for j=1,levels do
                local ring = 4.87+(y-4.87)*(j-0.5)/levels
                k:tube(u,ring,z+0.69, u,ring+0.11,z+0.69, r+0.046,r+0.046,8,iron)
            end
        end
    end
end

function Bays.dispatch(k, x, z, w, h, _, paint)
    local y = 4.12+h/2
    k:box(x, y, z+0.56, w, h-0.38, 1.36, paint)
    k:box(x, y+h/2-0.18, z+0.74, w+0.35, 0.18, 1.8, iron)
    k:box(x, y-h/2+0.21, z+0.58, w+0.14, 0.17, 1.51, iron)
    local count = math.floor(w/1.16)
    for i=1,count do
        local u = x+(i-(count+1)/2)*(w-0.3)/count
        k:panel(u, y+0.19, z+1.27, (w-0.3)/count-0.09, h*0.51, Rooms.tint(Rooms.dispatch,k.b.seed+i))
    end
    if k.detail>0 then return end
    k:box(x, y-0.255*h+0.14, z+1.31, w+0.13, 0.098, 0.29, zinc)
    k:panel(x, y+0.16*h, z+1.29, w-0.26, 0.08, iron)
    for s=-1,1,2 do
        k:panel(x+s*(w/2+0.02), y+0.19, z+0.74, 0.81, h*0.51, Rooms.tint(Rooms.dispatch,k.b.seed+s), true)
        k:box(x+s*(w/2-0.05),y,z+1.24, 0.14,h-0.27,0.16, iron)
    end
end

function Bays.louvres(k, x, z, w, h, levels, paint)
    local rise = h*levels
    k:box(x, 4.12+rise/2, z+0.15, w, rise-0.33, 0.42, shadow)
    local count = math.floor((rise-0.45)/(k.detail==0 and 0.38 or 0.76))
    for i=1,count do
        local y = 4.35+(i-0.5)*(rise-0.45)/count
        if k.detail==0 then
            k:box(x, y, z+0.45, w-0.19, 0.21, 0.37, paint, 0, 0.34)
        else
            k:panel(x, y, z+0.52, w-0.19, 0.51, paint)
        end
    end
    for s=-1,1,2 do
        k:box(x+s*w/2, 4.12+rise/2, z+0.22, 0.21, rise-0.17, 0.86, iron)
    end
end

-- Open maintenance galleries keep the original steel sash visible.
function Bays.gallery(k, x, z, w, h, levels, paint)
    for i=1,levels do
        local y = 4.28+(i-1)*h
        k:box(x, y, z+0.67, w, 0.18, 1.53, iron)
        k:box(x, y+1.04, z+1.38, w, 0.075, 0.084, paint)
        local posts = math.ceil(w/(k.detail==0 and 1.38 or 3.2))
        for j=0,posts do
            k:box(x+(j/posts-0.5)*(w-0.09), y+0.54, z+1.38, 0.062, 1, 0.062, iron)
        end
        if k.detail==0 then
            k:box(x, y+0.57, z+1.38, w, 0.055, 0.074, iron)
            for s=-1,1,2 do
                local u = x+s*(w-0.09)/2
                k:box(u, y+1.04, z+0.66, 0.075, 0.068, 1.42, paint)
                k:tube(u,y+1.64,z, u,y,z+1.31, 0.046,0.046,4,iron)
            end
        end
    end
end

return Bays
