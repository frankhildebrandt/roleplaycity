local min,max,sqrt = math.min,math.max,math.sqrt
local Boardwalk = {}
Boardwalk.__index = Boardwalk

-- Strips of boards along centre lines. Every point of a line carries its height in "y".
function Boardwalk.new(half,lines)
    local self = setmetatable({half=half,segments={}},Boardwalk)
    for _,points in ipairs(lines) do
        for i=2,#points do
            local a,b = points[i-1],points[i]
            local dx,dz = b.x-a.x,b.z-a.z
            self.segments[#self.segments+1] = {a=a,b=b,dx=dx,dz=dz,size=dx*dx+dz*dz}
        end
    end
    return self
end

-- Give a line its heights from a list of {metres from the start, height}. Returns its length.
function Boardwalk.climb(points,profile)
    local length,n = 0,2
    for i,p in ipairs(points) do
        local q = points[i-1]
        if q then length = length+sqrt((p.x-q.x)^2+(p.z-q.z)^2) end
        while n<#profile and length>profile[n][1] do n = n+1 end
        local a,b = profile[n-1],profile[n]
        p.y = a[2]+(b[2]-a[2])*min(1,(length-a[1])/(b[1]-a[1]))
    end
    return length
end

-- Distance from the edge of the boards, negative on them, and the height of the closest board.
function Boardwalk:nearest(x,z)
    local gap,y = math.huge,0
    for _,s in ipairs(self.segments) do
        local u,v = x-s.a.x,z-s.a.z
        local t = min(1,max(0,(u*s.dx+v*s.dz)/s.size))
        local d = sqrt((u-t*s.dx)^2+(v-t*s.dz)^2)-self.half
        if d<gap then gap,y = d,s.a.y+(s.b.y-s.a.y)*t end
    end
    return gap,y
end

return Boardwalk
