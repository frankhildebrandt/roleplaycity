local bevel = require("games.linden.scenery.city.bevel")

-- Test the actual triangles, including seams between the caps, bend and front of a pillar.
local function verify(rolled)
    local mesh, edges = {detail=0,g={}}, {}
    local function point(x,y,z)
        assert(math.abs(x)<=0.27 and math.abs(y)<=1.1 and math.abs(z)<=0.27)
        return ("%.6f %.6f %.6f"):format(x,y,z)
    end
    local function edge(a,b)
        assert(a~=b and not edges[a..b])
        edges[a..b]=b..a
    end
    function mesh:tri(x,y,z,u,v,w,i,j,k)
        local a,b,c = point(x,y,z),point(u,v,w),point(i,j,k)
        edge(a,b)
        edge(b,c)
        edge(c,a)
        assert(x*(v*k-w*j)+y*(w*i-u*k)+z*(u*j-v*i)>0)
    end
    bevel(mesh,0,0,0,0.54,2.2,0.54,0,0.074,0.019,rolled)
    local count=0
    for _,reverse in pairs(edges) do
        count=count+1
        assert(edges[reverse])
    end
    assert(count==(rolled and 76 or 44)*3)
end

verify(false)
verify(true)
