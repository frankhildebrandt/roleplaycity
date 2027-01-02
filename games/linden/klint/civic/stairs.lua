local Sites = require("games.linden.klint.civic.sites")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Boards = require("games.linden.klint.fitout.boards")
local Stairs = {}
local half,run,length,count = 1.7,4.5,6.6,15
local pitch,slab,ceiling = Sites.pitch,Sites.slab,Sites.ceiling
local rise,tread = pitch/(2*count),run/count

-- Each U-shaped stair belongs to the lower floor until the return flight meets the gallery.
function Stairs.height(n,x,z)
    local s = Sites.at(x,z)
    if not s or n<0 or n>s.top then return end
    local level = s.y+n*pitch
    for _,a in ipairs(s.stairs) do
        local u,v = x-s.x-a.x,a.z+s.z-z
        if math.abs(u)<=half and v>=0 and v<=length then
            if n==s.top then return level end
            local step = math.min(count,v/tread)
            return level+(u>0 and math.ceil(step) or 2*count-math.floor(step))*rise
        end
    end
    return level
end

function Stairs.advance(p,previousZ)
    local s = Sites.at(p.x,p.z)
    if not s then return end
    for _,a in ipairs(s.stairs) do
        local u,z = p.x-s.x-a.x,s.z+a.z
        if previousZ and u<0 and u>=-half then
            local n = p.state.floor or 0
            if previousZ>z and p.z<=z and n>0 then p.state.floor=n-1 end
            if previousZ<=z and p.z>z and n<s.top then p.state.floor=n+1 end
        end
    end
    return true
end

-- Visit the floor around every opening in one pass, from west to east. A recess keeps the edges inside the walls of the
-- house and of the stairs.
function Stairs.bays(s,fill,recess)
    recess = recess or 0
    local shaft = half+recess
    local left,back,front = -s.w/2+recess,-s.d/2+recess,s.d/2-recess
    for _,a in ipairs(s.stairs) do
        fill(left,a.x-shaft,back,front)
        fill(a.x-shaft,a.x+shaft,back,a.z-length-recess)
        fill(a.x-shaft,a.x+shaft,a.z,front)
        left = a.x+shaft
    end
    fill(left,s.w/2-recess,back,front)
end

-- Cut the slab and its collider. The ground floor has no openings.
function Stairs.slab(b)
    local s = b.site
    if b.floor==0 then return b:box(0,-slab/2,0,s.w,slab,s.d,s.stone) end
    Stairs.bays(s,function(x1,x2,z1,z2)
        b:wall((x1+x2)/2,-slab/2,(z1+z2)/2,x2-x1,slab,z2-z1,s.stone)
    end,s.recess)
end

function Stairs.build(b)
    for _,a in ipairs(b.site.stairs) do
        local x,z = a.x,a.z
        for sign=-1,1,2 do
            local side = x+sign*(half+0.07)
            b:solid(side,pitch/2,z-length/2,0.14,pitch,length)
            F.cover(b,side,z-length/2,0.14,length)
        end
        b:solid(x,pitch/2,z-length,2*half+0.28,pitch,0.15)
        F.cover(b,x,z-length,2*half+0.28,0.15)
        b:solid(x,pitch/2,z-run/2,0.12,pitch,run)
        local h = b.floor==b.site.top and ceiling or pitch
        b:box(x,h/2,z-run/2,0.12,h,run+0.01,F.steel)
        if b.floor==0 then
            b:wall(x-half/2,1.08,z+0.55,half,2.16,0.12,b.finish.panel)
            b:part(Boards.cork,x-half/2,0,z+0.62,0,{w=1.3,h=0.8,seed=math.floor(b.site.w)})
        end
        if b.floor==b.site.top then
            b:solid(x+half/2,pitch/2,z,half,pitch,0.12)
            b:box(x+half/2+0.03,ceiling/2,z,half-0.06,ceiling,0.12,b.site.trim)
        else
            b:box(x,pitch/2-0.1,z-(run+length)/2,2*half,0.2,length-run,F.chalk)
            b:light(x,pitch/2+1.7,z-length+0.4,5.4,0xffedcd,0.92)
            b:box(x,pitch/2+2,z-length+0.12,2.4,0.1,0.1,F.light)
        end
        b:box(x,3.12,z+0.04,half*2+0.3,0.54,0.22,b.site.trim)
        b:sign("STAIRS   /   "..b.floor,x,3.11,z+0.16,0.21,0)
    end
end

function Stairs.draw(k,b)
    if b.floor==b.site.top then return end
    for _,a in ipairs(b.site.stairs) do
        local flight = k:at(a.x,0,a.z)
        for side=-1,1,2 do
            local function height(i) return side==1 and i*rise or pitch-(i-1)*rise end
            for i=1,count do
                local y,z = height(i),-(i-0.5)*tread
                flight:box(side*half/2,y-0.12,z,half,0.24,tread,F.chalk)
                flight:box(side*half/2,y+0.003,z+side*0.12,half,0.006,0.046,b.site.trim)
                if i%3==1 then flight:post(side*1.59,y,z,0.026,0.97,F.steel) end
            end
            flight:rod(side*1.59,height(1)+0.96,-0.15,side*1.59,height(count)+0.96,-run+0.15,0.045,F.brass)
        end
    end
end

return Stairs
