local M = require("games.linden.scenery.materials")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local Door = {}
local brass,velvet = M.lacquer+0xa67f45,M.velvet+0x6a1526
-- Three posts keep the queue along the east window. Metres from the threshold.
local posts,line = {2.8,3.75,4.7},0.68

function Door.solids(solid)
    solid((posts[1]+posts[#posts])/2,line,posts[#posts]-posts[1]+0.28,0.28,1)
end

function Door.draw(k)
    local y = Walk.slope(Profile.wall-line)
    local n,steps = k.detail==0 and 14 or 4,k.detail==0 and 8 or 2
    for i,x in ipairs(posts) do
        k:post(x,y,line,0.14,0.03,brass,0.125,n)
        k:post(x,y+0.03,line,0.021,0.88,brass,nil,n)
        if k.detail==0 then k:ball(x,y+0.95,line,0.045,brass) end
        if i>1 then
            local u,cord = posts[i-1],{}
            for j=0,steps do
                local t = j/steps
                cord[#cord+1],cord[#cord+2],cord[#cord+3] = u+(x-u)*t,y+0.84-0.9*t*(1-t),line
            end
            k:cord(0.022,velvet,cord)
        end
    end
end

return Door
