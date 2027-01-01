local Houses = require("games.linden.klint.houses")
local quarters = require("games.linden.klint.quarters")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(require("games.linden").layout)
local abs,max = math.abs,math.max
local function ignore() end
local house = {triangle=ignore,wallUV=ignore,oval=ignore,hem=ignore,flag=ignore,sheet=ignore,joint=ignore,plant=ignore,still=ignore}
local front = {triangle=ignore,oval=ignore}
local pipes,posts,roofs,site
local gap,count = math.huge,0
function house:vertexCount() return 0 end

-- Capture the actual street risers and their collars, including square sections on older facades.
function house:box(x,y,z,w,h,d)
    if (z-site.z)*site.facing<site.d/2 or w~=0.113 and w~=0.176 and w~=0.19 then return end
    pipes[#pipes+1] = {x=x,y=y,z=z,w=w,h=h,d=d}
end
function house:tube(x,y,z,u,v,w,r,tip)
    if x~=u or z~=w or (z-site.z)*site.facing<site.d/2 then return end
    if r~=0.066 and r~=0.059 and r~=0.078 then return end
    local diameter = 2*max(r,tip)
    pipes[#pipes+1] = {x=x,y=(y+v)/2,z=z,w=diameter,h=abs(y-v),d=diameter}
end

-- The roof still needs to bear on every post after cutting the notch for the pipe.
function front:box(x,y,z,w,h,d)
    for _,p in ipairs(pipes) do
        if abs(p.y-y)<(h+p.h)/2 then
            local clearance = max(abs(x-p.x)-(w+p.w)/2,abs(z-p.z)-(d+p.d)/2)
            assert(clearance>0.01,("%s · %.1f mm at y=%.2f"):format(site.address,clearance*1000,y))
            gap = math.min(gap,clearance)
        end
    end
    if w>4 and h==0.15 then roofs[#roofs+1] = {x=x,y=y-h/2,z=z,w=w,d=d} end
    if h==2.58 then posts[#posts+1] = {x=x,y=y+h/2,z=z,w=w,d=d} end
end
function front:tube(x,y,z,u,v,w,r,tip)
    local d = 2*max(r,tip)
    self:box((x+u)/2,(y+v)/2,(z+w)/2,abs(x-u)+d,abs(y-v)+d,abs(z-w)+d)
end

local function check(b,detail)
    site,pipes,posts,roofs = b,{},{},{}
    Houses.draw(house,b,detail)
    assert(#pipes>0,b.address)
    quarters(front,{x=0,z=0,houses={b}},detail)
    assert(#posts==6 and #roofs>=2,b.address)
    for _,p in ipairs(posts) do
        local supported = false
        for _,r in ipairs(roofs) do
            if p.y>=r.y and abs(p.x-r.x)<(p.w+r.w)/2 and abs(p.z-r.z)<(p.d+r.d)/2 then
                supported = true
            end
        end
        assert(supported,b.address)
    end
end

world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
    for _,b in ipairs(cell.houses or {}) do
        if b.address=="31 Pilot Avenue" or b.address=="33 Pilot Avenue" then
            for detail=0,1 do check(b,detail) end
            count = count+1
        end
    end
end)
assert(count==2 and gap<math.huge)
print(("Klint · 31 and 33 Pilot Avenue · LOD 0/1 canopy clearance %.1f mm"):format(gap*1000))
