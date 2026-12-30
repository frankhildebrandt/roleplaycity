local Sites = require("games.linden.klint.parking.sites")
local Driveways = {}
local lots = {}
for _,site in ipairs(Sites) do
    if site.lane then lots[#lots+1] = site end
end
local width,shoulder = 3.5,4.4

-- Cut the entire pavement in the coordinates of the driveway, including the back of each slab.
function Driveways.trim(emit,a,b,corner)
    if not corner then
        for _,p in ipairs(lots) do
            local u,v = Sites.localPoint(p,a.x,a.z)
            local r,t = Sites.localPoint(p,b.x,b.z)
            local edge = p.road-3.5
            if u>r and u>-width and r<width and math.abs(v-edge)<0.2 and math.abs(t-edge)<0.2 then
                local function cut(x,h)
                    local z = v+(t-v)*(u-x)/(u-r)
                    local px,pz = Sites.point(p,x,z)
                    return {x=px,z=pz,nx=-p.s,nz=-p.c,h=h,depth=1.5}
                end
                if u>shoulder then
                    local top = cut(shoulder,1)
                    emit(a,top)
                    a = top
                end
                if u>width then emit(a,cut(width,0)) end
                if r< -shoulder then
                    local top = cut(-shoulder,1)
                    emit(top,b)
                    b = top
                end
                if r< -width then emit(cut(-width,0),b) end
                return
            end
        end
    end
    emit(a,b,corner)
end

-- Clip the oblique joint against the road and reserve the lot's asphalt before laying the shoulder.
function Driveways.pave(lay,cut,color)
    for _,p in ipairs(lots) do
        local function point(u,v)
            local x,z = Sites.point(p,u,v)
            return {x=x,z=z}
        end
        local reach = p.road-3.5
        local a,b = point(-width,reach),point(width,reach)
        lay({a,point(-width,p.road),point(width,p.road),b},p.y,color)
        cut({point(-width,p.d/2),a,b,point(width,p.d/2)},true)
    end
end

return Driveways
