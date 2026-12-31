local Game = require("games.linden")
local Houses = require("games.linden.klint.houses")
local Facade = require("games.linden.klint.homes.facade")
local M = require("games.linden.scenery.materials")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(Game.layout)
local abs,min,max = math.abs,math.min,math.max
local function ignore() end
local g = {oval=ignore,wallUV=ignore,vertexCount=ignore,hem=ignore,sheet=ignore,flag=ignore,joint=ignore}
local site,pipes,fixtures,bends
local gaps = {}
local streets,homes,collars,exposed,club = 0,0,0,0,false

-- Only the round risers on the street face count. Side and rear drains remain square.
function g:tube(x,y,z,u,v,w,r,tip,sides)
    if (z-site.z)*site.facing<site.d/2 then return end
    assert(not (sides==6 and r==0.066 and v-y>3 and x==u and z==w),site.address)
    if sides~=8 or (r~=0.059 and r~=0.078) or x~=u then return end
    if z~=w then bends=bends+1 return end
    pipes[#pipes+1] = {x=x,z=z,low=min(y,v),high=max(y,v),r=max(r,tip)}
end

-- Expand the footprint of tilted boards and awnings before checking their clearance.
local function tilt(a,b,t)
    if not t or t==0 then return a,b end
    local c,s = abs(math.cos(t)),abs(math.sin(t))
    return c*a+s*b,s*a+c*b
end

-- Use the emitted footprint, including any shortened end bay or projecting sill.
function g:box(x,y,z,w,h,d,color,yaw,pitch,roll)
    h,d = tilt(h,d,pitch)
    w,d = tilt(w,d,yaw)
    w,h = tilt(w,h,roll)
    if (z-site.z)*site.facing+d/2<site.d/2-0.13 then return end
    assert(not (w==0.113 and d==0.135 and h>4),site.address)
    local kind
    if h==0.156 and d==0.46 or abs(h-0.11)<1e-6 and d==0.15 or h==0.132 and d==0.34 then kind="sill"
    elseif (w==0.49 or w==0.39) and d==0.37 then kind="pier"
    elseif h==4.12 and w==0.13 and d==0.13 then kind="post"
    elseif h==3.36 and d==0.16 or h==3.34 and d==0.39 or h==0.28 and d==0.48 then kind="shutter"
    elseif w==0.43 and h==0.7 and d==0.26 then kind="meter"
    elseif M.isPane(color) then kind="pane"
    elseif color==M.soil+0x594734 then kind="planter"
    elseif w==0.048 and h==0.044 then return -- fixings run from the socket to the wall
    elseif y-h/2<site.y+3.714 and y+h/2>site.y+0.14 then kind="street fitting"
    -- The pipe enters the belt course and the eaves. Check projecting bays between them.
    elseif y-h/2>site.y+3.9 and y-h/2<site.y+site.h-1 then kind="upper fitting"
    else return end
    fixtures[#fixtures+1] = {x=x,z=z,w=w,d=d,low=y-h/2,high=y+h/2,kind=kind}
end

-- Measure the planted sill from its soil, including the flared rim. Each pane spans two triangles.
function g:triangle(x,y,z,u,v,w,a,b,c,color)
    if color==M.soil+0x594734 and z==w then
        self:box((x+u)/2,y-0.043,(z+c)/2,abs(x-u)+0.032,0.114,0.124,color)
        return
    end
    if z~=w or z~=c or not M.isPane(color) then return end
    local left,right = min(x,u,a),max(x,u,a)
    local low,high = min(y,v,b),max(y,v,b)
    self:box((left+right)/2,(low+high)/2,z,right-left,high-low,0,color)
end

-- A round pipe needs radial clearance at the corners as well as over a flat face.
local function check(b,cell,home)
    site,pipes,fixtures,bends = b,{},{},0
    if home then Facade.draw(g,{x=0,z=0,homes={b},furniture=cell.furniture},0)
    else Houses.draw(g,b,0) end
    local outlets,upper,lowerClamps,sill = 0,0,0,false
    for _,p in ipairs(pipes) do
        if p.r==0.078 then
            collars=collars+1
            if p.high<b.y+3.72 then lowerClamps=lowerClamps+1 end
        elseif p.low<b.y+0.5 and p.high>b.y+3 then outlets=outlets+1
        else upper=upper+1 end
        for _,f in ipairs(fixtures) do
            if p.low<f.high and p.high>f.low then
                local dx = max(0,abs(p.x-f.x)-f.w/2)
                local dz = max(0,abs(p.z-f.z)-f.d/2)
                local gap = math.sqrt(dx*dx+dz*dz)-p.r
                assert(gap>0.001,("%s: %.3f m at %s, y=%.2f"):format(b.address,gap,f.kind,f.low))
                gaps[f.kind] = min(gaps[f.kind] or math.huge,gap)
                -- The old riser at 27 East Cut Avenue was 8.15 m left of centre.
                if f.kind=="sill" and f.high<b.y+1 and abs(b.x-8.15-f.x)<f.w/2 then sill=gap end
            end
        end
    end
    if b.address=="27 East Cut Avenue" then
        assert(b.seed==18587 and b.frontage.kind=="nightclub" and sill and sill>0.20)
        club=sill
    end
    if b.style=="finance" then assert(#pipes==0,b.address) return end
    assert(outlets==1 and lowerClamps==2 and upper==bends and upper<=1,b.address)
    exposed=exposed+upper
    if home then homes=homes+1 else streets=streets+1 end
end

world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,b in ipairs(cell.houses or {}) do
        if not b.rebuilt and not b.levels then check(b,cell,false) end
    end
    for _,b in ipairs(cell.homes or {}) do
        if b.layout=="block" and not b.host and not b.above then check(b,cell,true) end
    end
end)
assert(club and streets>0 and homes>0 and gaps.pane and gaps.post and gaps.shutter and gaps.planter)
assert(exposed>0 and exposed<streets+homes)
print(("Klint · %d street drains, %d residential drains, %d exposed upper runs, %d collars"):format(streets,homes,exposed,collars))
print(("  27 East Cut Avenue sill clearance %.1f mm"):format(club*1000))
for _,kind in ipairs({"sill","pane","post","pier","shutter","meter","planter","street fitting","upper fitting"}) do
    if gaps[kind] then print(("  %s clearance %.1f mm"):format(kind,gaps[kind]*1000)) end
end
