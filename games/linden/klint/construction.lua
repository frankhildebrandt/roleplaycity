local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local crane = require("games.linden.klint.construction.crane")
local Shed = require("games.linden.klint.construction.shed")
local Site = {shed=Shed.draw,lights=Shed.lights}
local iron, stone, plywood = M.iron+0x453e39,M.concrete+0x837e72,M.planks+0x9f754a
local safety, zinc = M.iron+0xa94b25,M.iron+0x656962
local floors = {[12240]={[336]=26}, [11808]={[960]=13}, [11904]={[144]=3}, [11760]={[-144]=4},
                [12288]={[528]=6}, [12048]={[912]=2}}

function Site.assign(cell,b)
    local row = floors[cell.z]
    if not row or not row[cell.x] or #cell.houses > 0 or b.shop then return end
    b.levels = row[cell.x]
    b.h = b.levels*3.65+3.1
    Shed.populate(cell,b)
end

local function scaffold(k,w,levels)
    local n = math.floor(w/3.2)
    local pitch = w/n
    for i = 0,n do
        local x = i*pitch-w/2
        k:box(x,levels*1.85,0,0.12,3.7*levels,0.12,zinc)
        if i < n then
            for j = 0,levels-1 do
                k:rod(x,j*3.65,0,x+pitch,(j+1)*3.65,0,0.052,zinc)
                k:rod(x+pitch,j*3.65,0,x,(j+1)*3.65,0,0.052,zinc)
            end
        end
    end
    for j = 1,levels do
        k:box(0,j*3.65,-0.56,w,0.16,1.38,plywood)
        k:box(0,j*3.65+0.76,0,w,0.078,0.09,safety)
    end
end

local function hoarding(k,w)
    local paint = M.iron+0x354847
    k:box(0,1.1,0,w,2.2,0.16,paint)
    if k.detail > 1 then return end
    for x = -w/2+0.2,w/2,1.9 do
        k:box(x,1.1,0,0.11,2.3,0.19,iron)
        k:box(x,1.87,0.098,1.65,0.072,0.035,0x9b947c)
    end
    k:box(0,1.31,0.16,5.1,2.62,0.12,plywood)
    for s = -1,1,2 do
        k:box(s*1.26,1.34,0.26,0.13,3.14,0.13,iron,-s*4)
        k:rod(s*2.39,0.14,0.3,s*0.1,2.42,0.3,0.075,iron)
        k:post(2.8*s,2.28,0,0.13,0.24,0x18ff8a28)
    end
end

function Site.draw(g,b,detail)
    local k = Frame.new(g,{x=0,z=0},{x=b.x,y=0,z=b.z,yaw=b.facing==1 and 0 or math.pi},detail)
    local n,w,d = b.levels,b.w-4,b.d-4
    local high = n >= 12
    local height = n*3.65
    k:box(0,b.h/2,0,w*0.36,b.h,d*0.42,stone)
    local faces = {k,k:at(0,0,0,180),k:at(0,0,0,90),k:at(0,0,0,-90)}
    for i,face in ipairs(faces) do
        local u,v = i < 3 and w or d,i < 3 and d or w
        local count = math.ceil(u/6)
        for j = 0,count-1 do
            local x,z = (u-1)*(j/count-0.5),v/2-0.5
            face:box(x,height/2,z,0.72,height+0.3,0.72,stone)
            if detail < 2 then
                for s = -1,1,2 do face:post(x+s*0.19,height,z,0.046,1.8,iron) end
            end
        end
        hoarding(face:at(0,0,v/2+1.84),u+3.7)
        if detail < 2 and (i == 1 or i == 3) then scaffold(face:at(0,0,v/2+1.47),u,math.min(5,n)) end
        for j = math.max(1,n-3),n do
            face:box(0,j*3.65+0.6,v/2,u,0.91,0.12,safety)
            face:box(0,j*3.65+1.21,v/2,u,0.087,0.12,zinc)
        end
    end
    for j = 0,n do
        k:box(0,j*3.65,0,w,0.34,d,stone)
        if high and j > 1 and j < n-5 then k:box(0,j*3.65+1.8,0,w-0.7,3.36,d-0.7,M.glass+0x364043) end
    end
    if high then
        crane(k:at(-w/3,0,0,b.seed%2 == 0 and 24 or -38),height,n<20)
    else
        for j = 1,n do
            k:box(-w/3,j*3.65-1.62,-d/3,w/4,3.26,d/4,M.brick+0x7f4734)
        end
        for j = 1,5 do k:box(w/4,height+j*0.21,0,1.42,0.18,5.9,plywood) end
    end
end

return Site
