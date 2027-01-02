local Roads = require("games.linden.klint.lanes.roads")
local Line = require("games.linden.klint.lanes.line")
local inner,outer = 0.13,Line.rim
local Divider = {}

-- Cut both lines on the angle bisector so neighbouring sections share the same vertices.
local function slope(a,b)
    if not a or not b then return 0 end
    return (a.dx*b.dz-a.dz*b.dx)/(1+a.dx*b.dx+a.dz*b.dz)
end

-- Keep paint independent of lamp placement and of the arbitrary cuts in the road mesh.
function Divider.install(r,nearby,own)
    local before,after = r.path[r.index-1],r.path[r.index+1]
    local function run(a,b)
        if a>0 then a=a+0.3 end
        if b<r.length then b=b-0.3 end
        if b-a<0.5 then return end
        local count = math.ceil((b-a)/22)
        local width = (b-a)/count
        for i=1,count do
            local t = a+width*(i-0.5)
            own({x=r.x+t*r.dx,z=r.z+t*r.dz,y=0,yaw=math.atan2(-r.dz,r.dx),divider=width,
                 flare=i==1 and a==0 and r.flare,
                 left=i==1 and a==0 and slope(before,r) or 0,
                 right=i==count and b==r.length and -slope(r,after) or 0})
        end
    end

    local start
    local n = math.ceil(r.length/0.4)
    for i=0,n do
        local t = r.length*(i/n)
        local h = Roads.clearance(nearby,r.x+t*r.dx,r.z+t*r.dz,before,after)
        if h==1 then
            start=start or t
        elseif start then
            run(start,r.length*((i-1)/n))
            start=nil
        end
    end
    if start then run(start,r.length) end
end

function Divider.draw(k,p)
    if k.detail==3 then return end
    local half,y = p.divider/2,0.059
    for side=-1,1,2 do
        local low,high = side==1 and -inner or -outer,side==1 and outer or inner
        local one,two = Line.tints(k,Line.yellow,"street",low,high)
        local u,v = side*0.13+low,side*0.13+high
        local a,b = -half+p.left*u,-half+p.left*v
        local c,d = half+p.right*u,half+p.right*v
        local l,r = u,v
        if p.flare then
            -- Meet the yellow lines on the transverse joint at the foot of the spur.
            l,r = side*0.49+low,side*0.49+high
            a,b = -half-k.c*l,-half-k.c*r
            l,r = -k.s*l,-k.s*r
        end
        k:tri(a,y,l,b,y,r,d,y,v,one)
        k:tri(a,y,l,d,y,v,c,y,u,two)
    end
end

return Divider
