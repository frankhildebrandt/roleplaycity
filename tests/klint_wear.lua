local Walk = require("games.linden.klint.sidewalk")
local Frame = require("games.linden.scenery.city.frame")
local chipped = require("games.linden.klint.wear.curb")
local Profile = require("games.linden.klint.lanes.profile")
local origin = {x=0,y=0,z=0,yaw=0}

-- A mirrored chip must still face the street and sky, and stay inside the original stone.
for s=-1,1,2 do
    for t=-1,1,2 do
        local faces = 0
        local function triangle(_,x,y,z,u,v,w,a,b,c,color)
            assert(x*s>=12 and x*s<=13.3 and z*t>=Profile.road and z*t<=Profile.road+0.32)
            assert(y>=0.023 and y<=0.181)
            assert(z*t<=Profile.road+0.03 or y>=0.115,"A chip sinks too far below the standing height")
            local ny = (w-z)*(a-x)-(u-x)*(c-z)
            local nz = (u-x)*(b-y)-(v-y)*(a-x)
            if color==3 then assert(ny>0)
            else assert(ny>=0 and nz*t<0) end
            faces = faces+1
        end
        local k = Frame.new({triangle=triangle},origin,origin,0)
        chipped(k,12,13.3,s,t,17,1,2,3)
        assert(faces>6)
    end
end

-- The dropped crossing is untouched, and all extra geometry is local to the closest mesh.
local function counts(detail,style)
    local crossing,straight = 0,0
    local function triangle(_,x)
        if x<Profile.past then crossing=crossing+1 else straight=straight+1 end
    end
    local k = Frame.new({triangle=triangle,box=function() end,joint=function() end},origin,origin,detail)
    for seed=1,16 do Walk.draw(k,1,1,seed,{{Profile.corner,48}},nil,style) end
    return crossing,straight
end
for detail=0,3 do
    local a,freight = counts(detail,"freight")
    local b,luxury = counts(detail,"luxury")
    assert(a==b)
    if detail==0 then assert(freight>luxury) else assert(freight==luxury) end
end
