local Paint = require("games.linden.scenery.traces.paint")
local Boards = {}
local frame,paper = 0x9ba1a0,0xe9e6da
local inks = {0x2f5c8f,0xa63b32,0x3b6e4b,0x2d3438}
local notes = {0xe9e6da,0xf0dc8a,0xbcd6dd,0xe8bba8,0xe9e6da}

-- Ruled whiteboard with a column of beds or cases and the strokes of a shift in progress.
function Boards.status(k,item)
    local w,h = item.w or 1.8,item.h or 1.1
    k:box(0,1.55,0.012,w,h,0.024,frame)
    k:box(0,1.55,0.022,w-0.06,h-0.06,0.014,0xf3f3ee)
    k:box(0,1.55-h/2-0.02,0.045,w*0.7,0.02,0.07,frame)
    if k.detail>0 then return end
    local rows = math.floor((h-0.26)/0.13)
    Paint.face(k,0,1.55+h/2-0.1,0.0305,w-0.14,0.085,item.color)
    for i=1,rows do
        local y = 1.55+h/2-0.12-i*0.13
        Paint.face(k,0,y-0.05,0.03,w-0.14,0.004,0x8c9496)
        for j=0,3 do
            local seed = (item.seed*7+i*5+j*3)%11
            if seed>1 then
                local len = (w-0.3)/4*(0.35+seed*0.055)
                Paint.face(k,-w/2+0.12+j*(w-0.2)/4+len/2,y,0.031,len,0.022,inks[j==0 and 4 or seed%4+1],seed-5)
            end
        end
    end
    for i=0,2 do k:rod(-0.2+i*0.13,1.57-h/2-0.015,0.05,-0.1+i*0.13,1.57-h/2-0.015,0.05,0.008,inks[i+1],5) end
end

-- Pinned notices overlap like those on a real staff wall.
function Boards.cork(k,item)
    local w,h = item.w or 1.5,item.h or 0.95
    k:box(0,1.52,0.014,w,h,0.028,0x8a6442)
    k:box(0,1.52,0.024,w-0.07,h-0.07,0.014,0xb98f5f)
    local n = math.floor(w/0.27)
    for i=1,n do
        for j=0,1 do
            local seed = (item.seed*5+i*7+j*4)%13
            if seed>2 then
                local x = -w/2+0.03+(i-0.5)*(w-0.06)/n
                local y = 1.52+(j-0.5)*(h-0.1)/2+(seed%4-1.5)*0.018
                Paint.face(k,x,y,0.0325+j*0.001+i%2*0.001,0.19,0.25+seed%3*0.03,notes[seed%5+1],seed-7)
                if k.detail==0 then
                    Paint.face(k,x,y+0.09,0.0365,0.13,0.024,inks[seed%4+1],seed-7)
                    for r=0,2 do Paint.face(k,x,y+0.03-r*0.035,0.0365,0.14,0.008,0x8b8d88,seed-7) end
                    k:post(x,y+0.108,0.036,0.009,0.012,0xc8382e,nil,5)
                end
            end
        end
    end
end

-- A single framed plan or chart with a coloured heading.
function Boards.chart(k,item)
    local w,h = item.w or 0.62,item.h or 0.88
    k:box(0,1.6,0.01,w,h,0.02,frame)
    k:box(0,1.6,0.018,w-0.04,h-0.04,0.01,paper)
    if k.detail>0 then return end
    Paint.face(k,0,1.6+h/2-0.085,0.0245,w-0.1,0.07,item.color)
    for i=0,4 do
        local len = (w-0.16)*(0.55+(item.seed*3+i*4)%5*0.1)
        Paint.face(k,-(w-0.16-len)/2,1.6+h/2-0.19-i*0.1,0.0245,len,0.045,inks[(item.seed+i)%4+1])
    end
end

return Boards
