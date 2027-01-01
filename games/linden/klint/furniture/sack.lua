local rings = {{0,0.84},{0.24,1.08},{0.58,0.93},{0.84,0.42},{0.95,0.13},{1.08,0.24}}
local coarse = {rings[1],rings[3],rings[5]}

-- A filled bag slumps over its own foot. The folds run up to the knot and follow the seed.
return function(k,x,y,z,r,h,color,seed)
    local near = k.detail==0
    local n,profile = near and 9 or 5,near and rings or coarse
    local function point(ring,i)
        local a = i%n*2*math.pi/n
        local fold = 1+0.11*math.sin(3*a+seed)+0.07*math.sin(5*a-seed*1.7)
        local lean = ring[1]*ring[1]*0.16*r
        local reach = r*ring[2]*fold
        return x+reach*math.cos(a)+lean*math.cos(seed),y+h*ring[1],z+reach*math.sin(a)*0.88+lean*math.sin(seed)
    end
    for j = 2,#profile do
        local low,high = profile[j-1],profile[j]
        for i = 1,n do
            local ax,ay,az = point(low,i)
            local bx,by,bz = point(low,i+1)
            local cx,cy,cz = point(high,i+1)
            local dx,dy,dz = point(high,i)
            k:tri(ax,ay,az,dx,dy,dz,cx,cy,cz,color)
            k:tri(ax,ay,az,cx,cy,cz,bx,by,bz,color)
        end
    end
end
