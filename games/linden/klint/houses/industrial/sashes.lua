-- Steel windows with many small panes, and iron shutters on the walls of the old stores.
local M = require("games.linden.scenery.materials")
local Dice = require("games.linden.klint.houses.industrial.dice")
local Landings = require("games.linden.klint.houses.landings")
local Masonry = require("games.linden.klint.houses.masonry")
local Surface = require("games.linden.klint.houses.industrial.surface")
local Sashes = {}
local patches = {M.planks+0x7d6a50,M.iron+0x5a625e,M.wear+0x8d948c,M.iron+0x23282a,M.wear+0xa39a84}
local sky = M.glass+0x6a7070

-- The fields of a window, between sixty and eighty centimetres wide.
local function grid(w,h)
    return math.max(2,2*math.floor(w/1.6+0.5)),math.max(3,math.floor(h/0.66+0.5))
end

-- Single panes that were painted over, boarded up or replaced by sheet metal.
local function repairs(wall,x,y,w,h,cols,rows,floor,i)
    for n=1,2 do
        local z = wall.z+wall.s*(0.01+n*0.004)
        local pick = Dice(wall.seed+n*977,floor,i)
        if pick<0.2 then
            local col,row = math.floor(pick*5*cols),math.floor(Dice(wall.seed+n*31,i,floor)*rows)
            wall.k:panel(x+((col+0.5)/cols-0.5)*w,y+((row+0.5)/rows-0.5)*h,z,w/cols,h/rows,
                patches[math.floor(pick*1000)%#patches+1])
        end
    end
end

-- The middle of a large window tilts out at its lower edge.
local function vent(wall,x,y,w,h,cols,rows)
    local k,half,a,b = wall.k,w/cols,y-h/2+h/rows,y-h/2+2*h/rows
    local near,far = wall.z+wall.s*0.24,wall.z+wall.s*0.05
    local u = half*wall.s
    k:panel(x,(a+b)/2,wall.z+wall.s*0.022,2*half,b-a,wall.look.sash)
    k:tri(x-u,a,near,x+u,a,near,x+u,b,far,sky)
    k:tri(x-u,a,near,x+u,b,far,x-u,b,far,sky)
end

-- Two leaves per window. Some stay shut, and a lost one leaves its half of the wall bare.
local function leaves(wall,x,y,w,h,floor,i)
    local k,paint = wall.k,wall.look.shutter
    local pick = Dice(wall.seed+401,floor,i)
    local color = Masonry.shade(paint,0.8+0.5*Dice(wall.seed+83,i,floor))
    if pick<0.3 then
        k:panel(x,y,wall.z+wall.s*0.09,w,h,color)
        if k.detail==0 then k:panel(x,y,wall.z+wall.s*0.1,0.05,h,Masonry.shade(paint,0.5)) end
        return true
    end
    local z,leaf = wall:field()+wall.s*0.05,w/2
    for s=-1,1,2 do
        if pick<0.4 or pick>=0.47+0.03*s then
            Surface.sheet(k,x+s*(w/2+leaf/2+0.03),y-0.13,z,leaf,h-0.3,Masonry.shade(color,0.8),color)
        end
    end
end

-- The strip of the fire escape stays free of leaves that would stand in its landings.
local function free(wall,x,w,floor)
    local stairs = Landings.axis(wall.face,wall.b,floor,wall.side,{})
    return not stairs or math.abs(x-stairs)>Landings.width/2+w
end

function Sashes.draw(wall,x,y,w,h,floor,i)
    local k,look = wall.k,wall.look
    local shut = look.shutter and not wall.b.residents and not wall.narrow and free(wall,x,w,floor)
        and leaves(wall,x,y,w,h,floor,i)
    if shut then return end
    local z = wall.z+wall.s*0.035
    if k.detail==2 then
        if wall.front and not look.shutter and not look.columns then k:panel(x,y,z,0.09,h,look.sash) end
        return
    end
    if look.columns then return k:panel(x,y+h*0.16,z,w,0.09,look.sash) end
    local cols,rows = grid(w,h)
    k:panel(x,y,z,0.09,h,look.sash)
    k:panel(x,y+h*(math.floor(rows*0.7)/rows-0.5),z,w,0.08,look.sash)
    if wall.b.residents then return end
    repairs(wall,x,y,w,h,cols,rows,floor,i)
    local open = not look.shutter and Dice(wall.seed+59,floor,i)<0.13
    if open then vent(wall,x,y,w,h,cols,rows) end
    if k.detail>0 then return end
    local thin,back = Masonry.shade(look.sash,1.5),z-wall.s*0.005
    for col=1,cols-1 do if col~=cols/2 then k:panel(x+(col/cols-0.5)*w,y,back,0.055,h,thin) end end
    for row=1,rows-1 do
        if row~=math.floor(rows*0.7) then k:panel(x,y+(row/rows-0.5)*h,back,w,0.055,thin) end
    end
end

return Sashes
