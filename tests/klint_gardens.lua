local Frame = require("games.linden.scenery.city.frame")
local residence = require("games.linden.klint.breakers.residence")
local origin = {x=0,z=0}

-- Check the drawn plinth on both long edges, including the downhill end of 2 Crown Walk.
local function hillside(b,ground)
    local mesh = {count=0}
    function mesh:triangle() end
    function mesh:tube() end
    function mesh:joint() end
    function mesh:grass() end
    function mesh:plant() end
    function mesh:still() end
    function mesh:box(x,y,z,w,h,d,color)
        if color~=b.palette.stone or (d~=0.73 and d~=0.28) then return end
        self.count = self.count+1
        for i=0,32 do
            for side=-1,1,2 do
                local u,v = w*(i/32-0.5),side*d/2
                local lawn = ground(x+u*b.cos+v*b.sin,z-u*b.sin+v*b.cos)
                assert(y-h/2<lawn,b.address)
            end
        end
    end
    residence(Frame.new(mesh,origin,b,0),b)
    assert(mesh.count==4,b.address)
end

return function(world)
    local ground = world.terrain.sampler(true)
    for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
        if b.home then
            if b.y>0 then hillside(b,ground) end
            assert(#b.beds==(b.garage and 1 or 2),b.address)
            for _,bed in ipairs(b.beds) do
                local function blocked(u)
                    return world:blocked(b.x+u*b.cos+bed.z*b.sin,b.z-u*b.sin+bed.z*b.cos,0.32)
                end
                assert(blocked(bed.x) and blocked(bed.lamp),b.address)
                assert(not blocked(b.path.center) and not blocked(0),b.address)
            end
        end
    end
end
