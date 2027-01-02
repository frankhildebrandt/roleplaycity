local shade = require("games.linden.klint.homes.dressing.shade")
local Cloth = {}

-- Something soft that was dropped here. Its folds rise to this height and its rim lies on the ground at the origin.
-- The valleys between them keep some shade.
function Cloth.rumple(k,w,d,high,color,dice)
    local cols,rows = math.max(4,math.floor(w/0.1)),math.max(4,math.floor(d/0.1))
    local start = k.g.smooth and k.g:triangles()
    local lean = dice:between(0.6,1.5)
    local function point(i,j)
        local rim = i==0 or j==0 or i==cols or j==rows
        local u,v = i/cols-0.5,j/rows-0.5
        local up = 0.5+0.3*math.sin(i*1.9+j*lean)+0.2*dice:between(-1,1)
        local out = rim and dice:between(0.9,1.03) or 1
        return {u*w*out,rim and 0.004 or high*up,v*d*out,shade(color,rim and -0.2 or 0.7*(up-0.72))}
    end
    local function face(a,b,c) k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],k.g:vertexColors(a[4],b[4],c[4])) end
    local last
    for j=0,rows do
        local line = {}
        for i=0,cols do
            line[i] = point(i,j)
            if last and i>0 then
                face(last[i-1],line[i-1],line[i])
                face(last[i-1],line[i],last[i])
            end
        end
        last = line
    end
    if start then k.g:smooth(50,start) end
end

-- Cloth that hangs in soft folds from its middle at the origin.
local function folds(k,x,top,w,h,color)
    local count = math.max(2,math.floor(w/0.055+0.5))
    for i=1,count do
        local out = i%2==0
        k:box(x+(i-(count+1)/2)*w/count,top-h/2,out and 0.006 or -0.006,w/count+0.004,h-(i%3)*0.008,0.016,out and color or shade(color,-0.12))
    end
end

-- Clothes as they dry on a line or hang on a hanger.
function Cloth.shirt(k,color)
    folds(k,0,0,0.3,0.5,color)
    for s=-1,1,2 do k:tube(s*0.13,-0.035,0,s*0.2,-0.34,0.01,0.045,0.038,6,shade(color,-0.06)) end
    k:box(0,-0.015,0.016,0.11,0.028,0.006,shade(color,-0.2))
end

function Cloth.sock(k,color)
    k:tube(0,0,0,0,-0.18,0,0.028,0.026,6,color)
    k:tube(0,-0.18,0,0.085,-0.215,0.005,0.027,0.022,6,shade(color,-0.15))
end

function Cloth.sheet(k,color)
    folds(k,0,0,0.44,0.6,color)
    k:box(0,-0.52,0.013,0.44,0.03,0.006,shade(color,-0.25))
end

function Cloth.trousers(k,color)
    k:box(0,-0.055,0,0.28,0.11,0.03,color)
    for s=-1,1,2 do folds(k,s*0.075,-0.1,0.13,0.58,color) end
end

-- A coat on its hook: shoulders, sleeves and a hem that falls a little wider. It hangs at a height of 1.71 m.
function Cloth.coat(k,x,long,color,line)
    k:tube(x,1.71,0.07,x,1.6,0.08,0.03,0.08,10,color)
    k:tube(x,1.6,0.08,x,1.35,0.085,0.08,0.07,10,color)
    k:tube(x,1.35,0.085,x,1.66-long,0.09,0.07,0.1,10,color)
    for s=-1,1,2 do
        k:tube(x+s*0.045,1.63,0.08,x+s*0.088,1.53,0.085,0.04,0.045,7,color)
        k:tube(x+s*0.088,1.53,0.085,x+s*0.1,1.08,0.1,0.045,0.033,7,line)
    end
    k:rod(x,1.58,0.162,x,1.7-long,0.188,0.005,line,4)
end

return Cloth
