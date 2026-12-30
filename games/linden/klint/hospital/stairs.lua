local Site = require("games.linden.klint.hospital.site")
local M = require("games.linden.scenery.materials")
local stairs = {}
local start,turn,back = Site.start,Site.turn,Site.back
local width,pitch = Site.width,Site.pitch
local stone,teal,oak = M.concrete+0xc6cabe,0x125359,M.planks+0xb28152
local pane = M.pane+0xbcdbdd

-- Leave the exact same openings in the rendered floor and in its trace volumes.
function stairs.slab(b)
    if b.floor==0 then return b:box(24,-0.12,22.5,48,0.24,45,stone) end
    b:wall(24,-0.12,start/2,48,0.24,start,stone)
    b:wall(24,-0.12,(back+45)/2,48,0.24,45-back,stone)
    local left = 0
    for _,x in ipairs(Site.cores) do
        b:wall((left+x-width)/2,-0.12,(start+back)/2,x-width-left,0.24,back-start,stone)
        left = x+width
    end
    b:wall((left+48)/2,-0.12,(start+back)/2,48-left,0.24,back-start,stone)
end

local function flight(b,x,s)
    local run = (turn-start)/Site.steps
    local function y(i)
        return Site.rise(s,start+(i-0.5)*run)
    end
    for i=1,Site.steps do
        local z = start+(i-0.5)*run
        b:box(x+s*width/2,y(i)-0.115,z,width,0.23,run,stone)
        b:box(x+s*width/2,y(i)+0.004,z-s*(run/2-0.031),width,0.008,0.061,teal)
        if i%3==1 then b:box(x+s*0.095,y(i)+0.48,z,0.04,0.96,0.04,teal) end
    end
    for _,u in ipairs({0.095,width-0.095}) do
        b:rod(x+s*u,y(1)+0.96,start+run/2,x+s*u,y(Site.steps)+0.96,turn-run/2,0.048,oak)
    end
end

function stairs.build(b)
    for _,x in ipairs(Site.cores) do
        for s=-1,1,2 do
            b:wall(x+s*width,pitch/2,(back+start)/2,0.1,pitch,back-start,pane)
            for i=0,3 do b:box(x+s*width,pitch/2,start+i*(back-start)/3,0.18,pitch,0.12,teal) end
        end
        b:wall(x,pitch/2,back,2*width,pitch,0.18,teal)
        b:solid(x,pitch/2,(start+turn)/2,0.16,pitch,turn-start)
        b:box(x,pitch/2,start,0.18,pitch,0.18,teal)
        b:box(x,3.04,start,4.2,0.73,0.23,teal)
        b:sign("STAIRS   /   "..b.floor,x,3.04,start-0.13,0.26,180)
        if b.floor<Site.top then
            b:box(x,pitch/2-0.12,(turn+back)/2,2*width,0.24,back-turn,stone)
            for s=-1,1,2 do flight(b,x,s) end
            b:sign(b.floor.."   /   "..(b.floor+1),x,3.71,back-0.1,0.55,180)
            b:light(x,4.38,back-0.48,5.3,0xffefd8,0.92)
        end
        if b.floor==0 then
            -- Close the unused descending lane before the height query sees the return flight.
            b:wall(x-width/2,1.35,start-0.6,width,2.7,0.12,teal)
            for _,u in ipairs({x-width,x}) do b:wall(u,1.35,start-0.3,0.12,2.7,0.6,teal) end
        elseif b.floor==Site.top then
            b:wall(x+width/2,1.35,start,width,2.7,0.15,teal)
        end
    end
end

return stairs
