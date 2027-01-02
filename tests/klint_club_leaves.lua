if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

-- Count every shape without keeping its vertices.
local function recorder()
    local count,g = 0,{}
    setmetatable(g,{__index=function()
        return function() count = count+1 end
    end})
    return g,function() return count end
end

-- The small alphabet of the door plates must hold each letter in use. Only drawing a leaf reveals a missing one.
local function check(world)
    local names = {}
    for id,shape in pairs(world.objects.library) do
        local club,name = id:match("^(%l+)_(%l+tuer)$")
        if club and shape.sketch then
            local g,count = recorder()
            shape.sketch(g)
            assert(count()>40,id.." is not drawn")
            names[name] = (names[name] or 0)+1
        end
    end
    assert(names.buerotuer==4 and names.wctuer==4 and names.personaltuer==1)
    print("Clubs and shops · office, washroom and staff leaves drawn with their plates")
end

if ... then return check end
check(require("engine.world").new(require("games.linden").layout))
