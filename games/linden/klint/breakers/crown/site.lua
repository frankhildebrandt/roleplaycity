-- The local front faces the city. Both stair lanes belong to the lower landing.
local Site = {x=734,z=12597,base=9.95,angle=0.04,pitch=3.35,first=-1.05,turn=-4.35,last=-5.8,
    centre=5.9,width=1.45,count=11}
local c,s = -math.cos(Site.angle),-math.sin(Site.angle)
Site.yaw = math.atan2(s,c)
Site.levels = {
    [0]={-9,9,-7,7}, {-9,9,-7,7}, {-8.4,8.4,-6.4,4.46}, {-3.36,7.85,-6.25,2.88},
}

function Site.point(u,v)
    return Site.x+u*c+v*s,Site.z-u*s+v*c
end

function Site.localPoint(x,z)
    local dx,dz = x-Site.x,z-Site.z
    return dx*c-dz*s,dx*s+dz*c
end

function Site.inside(x,z,n)
    if x<724 or x>744 or z<12589 or z>12605 then return false end
    local b = Site.levels[n or 0]
    local u,v = Site.localPoint(x,z)
    return b and u>=b[1] and u<=b[2] and v>=b[3] and v<=b[4]
end

function Site.floor(n)
    return Site.base+0.105+n*Site.pitch
end

function Site.height(n,x,z)
    if not Site.inside(x,z,n) then return end
    local u,v = Site.localPoint(x,z)
    local h = Site.floor(n)
    if v>Site.first or v<Site.last or math.abs(u-Site.centre)>Site.width then return h end
    if n==3 and u<Site.centre and v>Site.first-0.3 then return h end
    if n==3 then return end
    local step = math.min(Site.count,(Site.first-v)*Site.count/(Site.first-Site.turn))
    local rise = u>Site.centre and math.ceil(step) or 2*Site.count-math.floor(step)
    return h+rise*Site.pitch/(2*Site.count)
end

-- Test the rotated threshold even when the player crosses it moving east or west.
function Site.advance(p,previousZ,previousX)
    if not previousZ then return end
    local u,v = Site.localPoint(p.x,p.z)
    if u<Site.centre-Site.width or u>=Site.centre then return end
    local _,before = Site.localPoint(previousX or p.x,previousZ)
    local n = p.state.floor
    if before>Site.first and v<=Site.first and n>0 then p.state.floor=n-1
    elseif before<=Site.first and v>Site.first and n<3 then p.state.floor=n+1 end
end

return Site
