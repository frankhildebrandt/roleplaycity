local Site = {x=686,z=12597,angle=0.06,base=6.27,centre=5.95,width=1.35,
    front=-0.75,turn=-4.11,back=-5.46,count=12,galleryEdge=1.615}
local c,s = -math.cos(Site.angle),-math.sin(Site.angle)
Site.yaw = math.atan2(s,c)
Site.levels = {
    [0]={-8.5,8.5,-7,7,y=0},
    {-8.5,8.5,-7,7,y=3.35},
    {2.15,7.88,-5.85,2.6,y=7.13},
}

function Site.point(u,v)
    return Site.x+u*c+v*s,Site.z-u*s+v*c
end

function Site.localPoint(x,z)
    local dx,dz = x-Site.x,z-Site.z
    return dx*c-dz*s,dx*s+dz*c
end

function Site.floor(n)
    return Site.base+0.105+Site.levels[n].y
end

function Site.inside(x,z,n)
    if x<677 or x>695 or z<12589 or z>12605 then return false end
    local b = Site.levels[n or 0]
    local u,v = Site.localPoint(x,z)
    return b and u>=b[1] and u<=b[2] and v>=b[3] and v<=b[4]
end

-- Both flights use the lower layer. Only the return lane crosses the storey boundary.
function Site.height(n,x,z)
    if not Site.inside(x,z,n) then return end
    local u,v = Site.localPoint(x,z)
    local y = Site.floor(n)
    if v>Site.front or v<Site.back or math.abs(u-Site.centre)>Site.width then return y end
    if n==2 then
        if u<Site.centre and v>Site.front-0.28 then return y end
        return
    end
    local step = math.min(Site.count,(Site.front-v)*Site.count/(Site.front-Site.turn))
    local rise = u>Site.centre and math.ceil(step) or 2*Site.count-math.floor(step)
    return y+rise*(Site.floor(n+1)-y)/(2*Site.count)
end

function Site.ground(x,z)
    return Site.height(0,x,z)
end

function Site.advance(p,previousZ,previousX)
    if not Site.inside(p.x,p.z) then return end
    local u,v = Site.localPoint(p.x,p.z)
    if previousZ and u>=Site.centre-Site.width and u<Site.centre then
        local _,before = Site.localPoint(previousX or p.x,previousZ)
        local n = p.state.floor or 0
        if before>Site.front and v<=Site.front and n>0 then p.state.floor=n-1
        elseif before<=Site.front and v>Site.front and n<2 then p.state.floor=n+1 end
    end
    return true
end

return Site
