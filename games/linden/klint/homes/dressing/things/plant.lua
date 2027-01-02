local M = require("games.linden.scenery.materials")

-- A rubber plant on its origin. The size scales its height of almost one metre, the leaves turn around the stem.
return function(k,size)
    k:rod(0,0,0,0.01,0.7*size,0,0.009*size,0x5b4a33,5)
    for i=1,11 do
        local a,y = i*2.4,(0.07+i*0.058)*size
        local c,s,long = math.cos(a),math.sin(a),(0.2-i*0.006)*size
        local x,z = long*c,long*s*0.85
        for side=-1,1,2 do
            local p,q = x/2-side*0.055*size*s,z/2+side*0.055*size*c
            k:tri(0,y,0,p,y+0.07*size,q,x,y+0.05*size,z,M.leaves+0x3f6b45)
            k:tri(0,y,0,x,y+0.05*size,z,p,y+0.07*size,q,M.leaves+0x35593c)
        end
    end
end
