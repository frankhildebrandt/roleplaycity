local E = require("games.linden.klint.kcpd.equipment")
local O = require("games.linden.klint.civic.ornament")
local Boards = require("games.linden.klint.fitout.boards")
local Safety = require("games.linden.klint.fitout.safety")
local Inspection = {}
local teal,navy,steel,dark,white = 0x2d4648,0x182b35,0x9aa2a0,0x23292b,0xe6e2d4

-- Show a fitting only to people inside the building.
local function near(draw)
    return function(k,...) if k.detail<=1 then draw(k,...) end end
end

-- Fabric panels take the echo out of the high rooms.
local function absorbers(k,count)
    for i=1,count do
        local x = (i-(count+1)/2)*1.42
        k:box(x,3.55,0.03,1.3,2.1,0.06,dark)
        k:box(x,3.55,0.05,1.26,2.06,0.05,i%3==1 and 0x6d7f7a or i%3==2 and 0x8b8a78 or 0x55696a)
    end
end

local function folded(k,x,z,color,n)
    for i=0,n-1 do k:box(x,0.03+i*0.035,z,0.26,0.03,0.2,i%2==0 and color or color+0x101010) end
end

-- Officers unpack a suitcase next to the scale and the box of finds.
local function bench(k)
    k:box(0,0.86,0,2.6,0.05,0.82,steel)
    k:box(0,0.3,0,2.4,0.03,0.7,0x7c8583)
    for s=-1,1,2 do for t=-1,1,2 do k:box(s*1.22,0.43,t*0.34,0.05,0.84,0.05,0x6c7573) end end
    for i=-5,5 do k:box(0.25+i*0.1,0.892,0,0.01,0.008,0.74,0x7c8583) end
    local case = k:at(-0.45,0.885,0.02,4)
    case:box(0,0.02,0,0.82,0.04,0.56,0x5c3628)
    for s=-1,1,2 do
        case:box(s*0.4,0.09,0,0.02,0.17,0.56,0x5c3628)
        case:box(0,0.09,s*0.27,0.82,0.17,0.02,0x5c3628)
    end
    for i=0,5 do case:box(0,0.19+i*0.07,-0.3-i*0.016,0.82,0.072,0.05,0x724431) end
    folded(case,-0.24,0.1,0x6d7f8f,4)
    folded(case,0.06,0.1,0xc9b48a,3)
    folded(case,-0.1,-0.12,0x8d4b40,4)
    case:box(0.28,0.09,0.02,0.14,0.1,0.34,dark)
    k:box(0.62,0.92,0.08,0.4,0.06,0.34,0xc8cbc4)
    k:box(0.62,0.955,0.06,0.34,0.01,0.24,steel)
    k:box(0.62,0.925,0.253,0.14,0.035,0.006,0x016fbfa8)
    k:box(1.06,0.95,-0.05,0.3,0.14,0.42,0x3f5f73)
    for i=0,2 do k:post(1+i*0.06,0.96,-0.14+i*0.1,0.03,0.2,({0x7b5a2c,0x3d6b4a,0xa33a2f})[i+1],0.022,8) end
end

-- Children wait at a low table with blocks and crayons.
local function playTable(k)
    k:post(0,0.034,0,1.05,0.008,0x3f6f74,nil,24)
    k:post(0,0.04,0,0.16,0.4,0xd39b45,0.07,10)
    k:post(0,0.44,0,0.5,0.045,0xd8c79c,nil,20)
    for i=0,5 do
        local color = ({0xb8473a,0x3f7f8a,0xd9a441})[i%3+1]
        k:box(0.18+i%2*0.085,0.525+math.floor(i/2)*0.08,0.1,0.08,0.08,0.08,color,i*7)
    end
    k:box(-0.16,0.49,-0.04,0.26,0.005,0.19,white,14)
    for i=0,2 do
        k:rod(-0.3+i*0.07,0.495,0.16,-0.24+i*0.07,0.495,0.22,0.008,({0xb8473a,0x3f7f8a,0x5c7c4e})[i+1],5)
        local a = i*2.1+0.4
        k:post(0.78*math.sin(a),0.04,0.78*math.cos(a),0.15,0.26,({0xb8473a,0x3f7f8a,0xd9a441})[i+1],0.13,12)
    end
end

local function counterNumber(k)
    k:box(0,3.05,0.06,0.9,0.74,0.1,navy)
    k:box(0,2.69,0.07,0.9,0.035,0.11,0xd3983d)
end

local function interviews(site)
    site.part(near(absorbers),48.14,21.5,90,5)
    site.part(near(absorbers),52.4,25.86,180,5)
    site.part(near(E.scanner),50.3,25.5,180)
    site.solid(50.3,25.5,0.84,0.6,1.8)
    site.part(near(Boards.chart),52,25.86,180,{color=navy,seed=2})
    site.part(near(Boards.cork),54,25.86,180,{w=1.8,h=0.9,seed=3})

    site.part(near(absorbers),48.14,30.5,90,5)
    site.part(near(absorbers),52.4,26.14,0,5)
    site.part(near(bench),53.2,26.68,0)
    site.solid(53.2,26.68,2.6,0.82,0.92)
    site.part(near(Safety.gloves),51.3,26.14,0)
    site.part(near(Boards.status),55.6,26.14,0,{w=1.7,h=0.8,color=navy,seed=5})
    site.part(near(E.belongings),50.1,34.6,180)
    site.solid(50.1,34.6,2.2,0.46,2)
end

local function group(site)
    site.part(near(absorbers),48.14,41.5,90,7)
    site.part(near(absorbers),67.56,41.5,-90,7)
    for i,x in ipairs({54,64.41}) do
        site.part(near(counterNumber),x,35.14,0)
        site.sign(tostring(i),x,3.08,35.27,0,0.5)
        local lane = x+(i==1 and 2.9 or -2.9)
        site.part(near(O.queue),lane,37,0,{posts=3,gap=1.15,color=teal})
        site.solid(lane,38.15,0.3,2.6,1)
    end
    site.part(near(O.tickets),59.1,35.5,0,teal)
    site.solid(59.1,35.5,0.4,0.34,1.38)
    site.part(near(playTable),66.2,46.3,0)
    site.solid(66.2,46.3,1,1,0.5)
    site.part(near(Boards.cork),57.6,35.14,0,{w=1.7,h=0.95,seed=7})
end

-- Somebody counted the days on the wall above the bunk and left a towel to dry.
local function traces(k,days)
    for i=0,days-1 do
        local x = (i%5)*0.045+math.floor(i/5)*0.3
        if i%5==4 then k:rod(x-0.2,1.62,0.003,x-0.02,1.79,0.003,0.004,dark,4)
        else k:box(x,1.7,0.003,0.009,0.15+i%3*0.014,0.004,dark) end
    end
    k:box(-0.9,1.34,0.04,0.44,0.03,0.05,0x7f8886)
    k:box(-0.9,1.1,0.05,0.34,0.5,0.03,0x8fa3a0)
end

local function luggage(k,y,color)
    E.bag(k:at(0,y,0),color)
end

-- Gear of the shift in the police rooms beside the hall.
local function wing(site)
    site.part(near(E.rack),112.93,13.4,90,{count=5,seed=3})
    site.part(near(luggage),116,3.02,8,0.48,0x3f4a3d)
    site.part(near(Boards.chart),105.93,13.2,90,{color=navy,seed=2})
    site.part(near(E.lockboxes),105.93,15,90)
end

function Inspection.install(site)
    interviews(site)
    group(site)
    for i=1,4 do site.part(near(traces),117.2,17.14+i*6,0,({3,14,9,4})[i]) end
    wing(site)
end

return Inspection
