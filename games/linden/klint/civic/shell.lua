local M = require("games.linden.scenery.materials")
local Sites = require("games.linden.klint.civic.sites")
local Flanks = require("games.linden.klint.civic.flanks")
local Stairs = require("games.linden.klint.civic.stairs")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Shell = {}
local glass,brass = M.pane+0xd0e1e2,0xd4af70
local pitch,ceiling = Sites.pitch,Sites.ceiling

-- Masonry towards the street and painted board towards the room. The board ends at the side walls.
local function face(b,x,y,z,w,h)
    local reach = b.site.w/2-0.27
    local left,right = math.max(x-w/2,-reach),math.min(x+w/2,reach)
    b:box(x,y,z,w,h,0.27,b.site.face)
    b:box((left+right)/2,y,z-(z>0 and 0.145 or -0.145),right-left,h,0.02,b.finish.wall)
end

-- Sills and transoms occupy the same wall plane. High courtyard lights protect private rooms.
local function windows(b,z,left,right,high)
    local s = b.site
    local sill = high and 2.52 or 0.91
    local n = math.max(1,math.floor((right-left)/3.45))
    local bay = (right-left)/n
    local w = bay*0.62
    local mid,width = (left+right)/2,right-left
    b:solid(mid,pitch/2,z,width,pitch,0.28)
    face(b,mid,sill/2,z,width,sill)
    face(b,mid,(3.5+ceiling)/2,z,width,ceiling-3.5)
    b:box(mid,0.075,z-(z>0 and 0.16 or -0.16),width,0.15,0.03,b.finish.base)
    for i=1,n do
        local x = left+(i-0.5)*bay
        local h,y = 3.5-sill,(sill+3.5)/2
        for sign=-1,1,2 do
            face(b,x+sign*(w+bay)/4,y,z,(bay-w)/2,h)
            b:box(x+sign*w/2,y,z,0.083,h,0.24,s.trim)
        end
        b:box(x,y,z,w,h,0.03,glass)
        b:box(x,y,z,0.074,h,0.13,s.trim)
        b:box(x,3.04,z,w,0.065,0.14,s.trim)
        b:box(x,sill,z,w+0.29,0.12,0.43,s.stone)
    end
end

local function endWall(b,side)
    local s = b.site
    local front = side==s.front
    local z = side*(s.d/2-0.135)
    if b.floor>0 then return windows(b,z,-s.w/2,s.w/2,not front) end
    local gap = front and 2.8 or 2
    for sign=-1,1,2 do
        if front and s.rooms=="shelter" then
            local x,w = sign*(s.w+gap)/4,(s.w-gap)/2
            b:solid(x,pitch/2,z,w,pitch,0.27)
            face(b,x,ceiling/2,z,w,ceiling)
        else
            local inner,outer = sign*gap/2,sign*s.w/2
            windows(b,z,math.min(inner,outer),math.max(inner,outer),not front)
        end
    end
    b:solid(0,3.49,z,gap,2.02,0.27)
    face(b,0,(2.48+ceiling)/2,z,gap,ceiling-2.48)
    local yaw = side==1 and 0 or 180
    local door = b:door(0,side*s.d/2,gap,yaw,front and "entry" or "steel")
    if not front and s.rooms=="court" then b:secure(door) end
    for sign=-1,1,2 do b:box(sign*(gap/2+0.055),1.25,z,0.15,2.5,0.48,s.trim) end
    b:light(0,2.85,z+side*0.97,5,0xffdb9c,1.12)
    if front then
        b:sign(s.name,0,3.37,side*(s.d/2+1.68),s.rooms=="shelter" and 0.38 or 0.44,yaw)
    else
        b:box(0,2.7,z,2.5,0.083,0.59,0x01ffebc4)
    end
end

function Shell.build(b)
    local s = b.site
    Stairs.slab(b)
    Stairs.build(b)
    for side=-1,1,2 do
        endWall(b,side)
        local x = side*(s.w/2-0.14)
        local proud = s.rooms=="shelter" and 0 or Flanks.proud
        b:solid(x+side*proud/2,pitch/2,0,0.28+proud,pitch,s.d-0.54)
        b:box(x,(0.68+ceiling)/2,0,0.28,ceiling-0.68,s.d-0.54,s.stone)
        b:box(x,0.34,0,0.31,0.68,s.d-0.54,s.rooms=="shelter" and s.trim or M.concrete+0x6f6b65)
        F.cover(b,side*(s.w/2-0.3),0,0.04,s.d-0.56)
    end
    if b.floor==s.top then b:wall(0,pitch-Sites.slab/2,0,s.w,Sites.slab,s.d,s.stone) end
end

-- Keep the distant skyline solid when interior geometry is culled. The entablature of the classical fronts takes the place
-- of the upper rim.
function Shell.draw(k,s)
    local roof,stone = (s.top+1)*pitch,s.ashlar or s.stone
    local rims = s.rooms=="shelter" and s.top+1 or s.top
    if k.detail>1 then
        k:box(0,roof/2,0,s.w,roof,s.d,s.face)
        for side=-1,1,2 do
            for n=0,s.top do
                k:box(0,n*pitch+2.25,side*s.d/2,s.w-1,2.44,0.05,M.glass+0x40525b)
            end
        end
        for n=1,rims do
            k:box(0,n*pitch-0.19,0,s.w+0.09,0.33,s.d+0.42,stone)
        end
    else
        -- Only the projecting rim belongs here. The interior slabs leave the stairs open.
        for n=1,rims do
            local y = n*pitch-0.19
            for side=-1,1,2 do
                k:box(0,y,side*(s.d+0.21)/2,s.w+0.09,0.33,0.21,stone)
                k:box(side*(s.w+0.045)/2,y,0,0.045,0.33,s.d,stone)
            end
        end
    end
    if s.rooms~="shelter" then Flanks.draw(k,s) end
    local front = k:at(0,0,s.front*s.d/2,s.front==1 and 0 or 180)
    local span = s.rooms=="shelter" and 4.65 or 8
    front:box(0,3.37,0.74,span,0.79,1.84,s.trim)
    front:box(0,3.01,1.65,span+0.01,0.056,0.07,brass)
    for side=-1,1,2 do
        front:box(side*1.13,2.96,1.19,1.24,0.052,0.22,0x01ffe0ae)
        front:rod(side*(span/2-0.24),3.7,1.47,side*(span/2-0.24),4.48,0,0.044,brass)
    end
end

return Shell
