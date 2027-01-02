local Form = require("games.linden.klint.homes.studio.things.form")
local M = require("games.linden.scenery.materials")
-- Things of a young studio: painted walls, light strips, turntables, loudspeaker stacks, trays full of cable and shelves
-- of sneakers.
local Urban = {}
local black,steel,rubber = 0x1f2427,0x8f9695,0x15191b

-- A wall painting of overlapping waves and discs. The seed shifts both.
function Urban.mural(pen,side,along,low,w,h,tones,seed)
    local k = pen:wall(side,along,low,w/2,0.006)
    local function wave(t,i) return h*math.max(0,math.min(1,(i+0.5)/#tones+0.11*math.sin(t*6+seed*1.7+i*1.4))) end
    local count = math.max(6,math.floor(w*1.6))
    for i,tone in ipairs(tones) do
        for j=1,count do
            local a,b = (j-1)/count,j/count
            local u,v = (a-0.5)*w,(b-0.5)*w
            local p,q = i==#tones and h or wave(a,i),i==#tones and h or wave(b,i)
            local r,s = i==1 and 0 or wave(a,i-1),i==1 and 0 or wave(b,i-1)
            if p>r or q>s then Form.quad(k,{u,r,0},{v,s,0},{v,math.max(q,s),0},{u,math.max(p,r),0},M.plaster+tone) end
        end
    end
    for i=0,2 do
        local r = h*(0.1+((i*5+seed)%4)*0.035)
        local u,y = ((i*0.37+seed*0.21)%0.8-0.4)*w,h*(0.3+((i*3+seed)%5)*0.1)
        k:tube(u,y,0.002,u,y,0.004,r,r,24,M.plaster+tones[(i+seed)%#tones+1])
        k:tube(u,y,0.005,u,y,0.007,r*0.62,r*0.62,24,M.plaster+tones[(i+seed+2)%#tones+1])
    end
end

-- A strip of light in an aluminium profile along a wall.
function Urban.strip(pen,side,from,to,y,color,range)
    local k = pen:wall(side,(from+to)/2,y,(to-from)/2,0.01)
    k:box(0,0,0.012,to-from,0.05,0.024,steel)
    k:box(0,0,0.027,to-from-0.02,0.028,0.006,0x01000000+color)
    local x,z = pen:spot(side,(from+to)/2,(to-from)/2,0.35)
    if range then pen:light(x,y,z,range) end
end

local function turntable(k,x,y)
    k:bevel(x,y+0.05,0,0.45,0.09,0.37,black,0.012)
    k:tube(x-0.04,y+0.095,0,x-0.04,y+0.115,0,0.165,0.165,20,steel)
    k:tube(x-0.04,y+0.115,0,x-0.04,y+0.12,0,0.152,0.152,20,rubber)
    k:tube(x-0.04,y+0.12,0,x-0.04,y+0.122,0,0.05,0.05,12,0xe06a4e)
    k:rod(x+0.17,y+0.14,-0.12,x+0.09,y+0.135,0.08,0.007,steel,5)
    k:tube(x+0.17,y+0.095,-0.12,x+0.17,y+0.15,-0.12,0.025,0.022,10,steel)
end

-- Two turntables and a mixer on a flight case. Whoever plays stands on the side +Z.
function Urban.decks(pen,x,z,yaw)
    pen:block(x,z,1.7,0.62,1.05,yaw)
    local k = pen:at(x,0,z,yaw)
    k:bevel(0,0.45,0,1.7,0.86,0.6,0x2b3337,0.02)
    for s=-1,1,2 do
        k:box(s*0.84,0.45,0,0.03,0.9,0.62,steel)
        turntable(k,s*0.55,0.88)
    end
    k:bevel(0,0.93,0,0.3,0.1,0.38,0x343d42,0.012)
    for i=0,3 do
        k:box(-0.09+i*0.06,0.985,0.1,0.012,0.012,0.09,steel)
        for j=0,2 do k:tube(-0.09+i*0.06,0.98,-0.12+j*0.06,-0.09+i*0.06,1,-0.12+j*0.06,0.012,0.01,8,(i+j)%3==0 and 0xe06a4e or 0xd9dbd5) end
    end
    k:box(0,0.3,0.305,1.5,0.02,0.01,0x017ce0cc)
end

-- Crates with the spines of records.
function Urban.crates(pen,x,z,yaw,count)
    pen:block(x,z,count*0.4,0.36,0.72,yaw)
    local k = pen:at(x,0,z,yaw)
    local tones = {0xe06a4e,0x7cc2b4,0xe9d9b6,0x22313a,0x8f6fae,0xd9a441}
    for i=0,count-1 do
        for j=0,1 do
            local u,y = (i-(count-1)/2)*0.4,j*0.36
            k:box(u,y+0.015,0,0.36,0.03,0.34,0x7a6248)
            for s=-1,1,2 do
                k:box(u+s*0.172,y+0.16,0,0.018,0.3,0.34,0x8a7154)
                k:box(u,y+0.14,s*0.162,0.34,0.2,0.016,0x8a7154)
            end
            for n=0,8 do k:box(u-0.14+n*0.035,y+0.18,0,0.026,0.3,0.3,tones[(n*3+i*5+j)%6+1]) end
        end
    end
end

-- A stack of loudspeakers as it stands beside a stage.
function Urban.stack(pen,x,z,yaw,tiers)
    pen:block(x,z,0.9,0.7,0.95*tiers,yaw)
    local k = pen:at(x,0,z,yaw)
    for i=0,tiers-1 do
        local y = i*0.92
        k:bevel(0,y+0.45,0,0.88,0.9,0.66,black,0.03)
        k:box(0,y+0.45,0.332,0.78,0.8,0.012,0x2b3236)
        local r = i==tiers-1 and 0.19 or 0.33
        for s=(r<0.3 and -1 or 0),(r<0.3 and 1 or 0),2 do
            k:tube(s*0.2,y+0.45,0.335,s*0.2,y+0.45,0.35,r,r*0.94,18,0x3a4348)
            k:tube(s*0.2,y+0.45,0.345,s*0.2,y+0.45,0.358,r*0.4,r*0.2,12,black)
        end
    end
end

-- A tray below the ceiling with cables in many colours.
function Urban.tray(pen,x,z,y,w,turned)
    local k = pen:at(x,y,z,turned and 90 or 0)
    for s=-1,1,2 do k:box(0,0.04,s*0.15,w,0.08,0.012,steel) end
    for i=0,math.floor(w/0.5) do k:box(-w/2+i*w/math.floor(w/0.5),0.005,0,0.025,0.01,0.3,steel) end
    for i,tone in ipairs({0x22282b,0xe06a4e,0x7cc2b4,0x22282b,0xd9a441,0x35586a}) do k:box(0,0.03+i%2*0.018,-0.12+i*0.036,w-0.05,0.022,0.024,tone) end
    for s=-1,1,2 do k:rod(s*(w/2-0.4),0.08,0,s*(w/2-0.4),pen.clear-y,0,0.006,steel,3) end
end

-- Pads, a small mixer and a sampler on a desk top of the given height.
function Urban.pads(pen,x,z,yaw,y,seed)
    local k = pen:at(x,y,z,yaw)
    k:bevel(0,0.03,0,0.34,0.06,0.3,0x2b3337,0.01)
    for i=0,3 do for j=0,3 do
        k:box(-0.11+i*0.072,0.064,-0.06+j*0.055,0.058,0.01,0.044,(i*3+j*5+seed)%4==0 and 0x017ce0cc or (i+j*2+seed)%5==0 and 0x01ff8a66 or 0xb9bdb8)
    end end
    k:box(0,0.064,-0.115,0.24,0.01,0.04,0x0163d0ff)
end

-- Shoes on thin boards, every pair in its own colours.
function Urban.sneakers(pen,side,along,low,columns,rows)
    local w = columns*0.34
    local k = pen:wall(side,along,low,w/2,0.01)
    local tones = {0xe9e9e2,0xe06a4e,0x22313a,0x7cc2b4,0xd9a441,0x8f6fae}
    for j=0,rows-1 do
        k:box(0,j*0.36,0.14,w,0.022,0.28,0xcfd2cb)
        for i=0,columns-1 do
            local tone,sole = tones[(i*5+j*3)%6+1],tones[(i+j)%2==0 and 1 or 3]
            for s=-1,1,2 do
                local u = -w/2+(i+0.5)*0.34+s*0.065
                k:bevel(u,j*0.36+0.03,0.15,0.1,0.035,0.27,sole,0.01)
                k:bevel(u,j*0.36+0.075,0.17,0.09,0.07,0.22,tone,0.02)
                k:bevel(u,j*0.36+0.13,0.1,0.085,0.1,0.1,tone,0.02)
                k:box(u,j*0.36+0.115,0.19,0.03,0.012,0.09,0xe9e9e2)
            end
        end
    end
end

return Urban
