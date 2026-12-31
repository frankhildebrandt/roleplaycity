local Fabric = require("games.linden.klint.furniture.fabric")
local M = require("games.linden.scenery.materials")
local between,raised = Fabric.between,Fabric.raised
local oak,zinc = M.planks+0x76513a,M.iron+0x7d817c
local lining,horn = 0xb5a589,0x2c2522

-- Columns run across the front, then around the back. The front laps over itself at the button line.
local front = {-1,-0.68,-0.36,0.05,0.06,0.36,0.68,1}
local back = {0.68,0.36,0,-0.36,-0.68,-1}
-- How far each column swings out at the hem. Neighbours alternate, so two or three soft folds remain.
local folds = {
    {0,0.8,-0.7,0.6,0.6,-0.9,0.5,0, 0.7,-0.6,0.9,-0.8,0.5,0},
    {0.2,-0.6,0.9,-0.3,-0.3,0.7,-0.8,0.1, -0.7,0.8,-0.9,0.7,-0.4,0.2},
    {0,0.9,0.2,-0.8,-0.8,0.3,1,0, 0.4,0.8,-0.9,0.6,0.8,0},
}
local notch = 1.36

-- The shoulders fall away from the neck. The front opens down to the first button.
local function top(u,s)
    if math.abs(u)<0.1 then return s>0 and notch or 1.652 end
    return 1.691-0.092*math.abs(u)
end

-- One point of the body. Loose is zero at the chest and one at the hem.
local function point(cut,i,u,s,row)
    local fold = cut.folds[i]*row.loose
    local y = row.y or top(u,s)-row.drop
    local open = row.drop==0 and (math.abs(u)>0.1 and 0 or 0.86) or row.depth
    local z = s*(0.057*open*math.sqrt(1-u^4)+0.026*fold)
    if i==4 then z = z+0.005 end
    if row.loose==1 then y = y+0.007*cut.folds[i]+cut.slant*u end
    return {u*row.half+0.006*fold,y,z,1+0.15*math.min(fold,0)}
end

local function body(cut)
    local hem = cut.hem
    local rows = {
        {drop=0,half=0.2,loose=0}, {drop=0.016,half=0.202,depth=0.62,loose=0},
        {drop=0.055,half=0.2,depth=0.94,loose=0}, {y=1.22,half=0.19,depth=1,loose=0.1},
        {y=1.05,half=0.184,depth=0.96,loose=0.3}, {y=(1.05+hem)/2,half=0.19,depth=1,loose=0.7},
        {y=hem,half=cut.flare,depth=1.03,loose=1},
    }
    for j,row in ipairs(rows) do
        local points = {}
        for i,u in ipairs(front) do points[i] = point(cut,i,u,1,row) end
        for i,u in ipairs(back) do points[#front+i] = point(cut,#front+i,u,-1,row) end
        rows[j] = points
    end
    return rows
end

-- The sleeve head rolls over the shoulder. The arm hangs with a slight bend towards the front.
local function sleeve(k,color,s,cut)
    local cloth = Fabric.new(k,color,M.wool)
    local rows = {}
    for j,r in ipairs({
        {0.211,1.579,0,0.033,0.02}, {0.229,1.5,0,0.049,0.009},
        {0.237,1.27,-0.006-cut.bend/3,0.044,0}, {0.234,cut.cuff,cut.bend,0.039,0.004},
    }) do
        rows[j] = {}
        for i = 0,6 do
            local a = i*math.pi/3
            local x,z = math.cos(a),-math.sin(a)
            rows[j][i+1] = {s*r[1]+r[4]*x,r[2]-r[5]*s*x,r[3]+1.12*r[4]*z,j==3 and z>0.5 and 0.89 or 1}
        end
    end
    cloth:cap({s*0.19,1.604,0},rows[1])
    cloth:sheet(rows)
    cloth:cap({s*0.234,cut.cuff+0.012,cut.bend,0.5},rows[#rows],true)
    cloth:finish(62)
end

-- Fold one half of the collar over the shoulder seam. Both leaves stand slightly off the coat.
local function lapel(cloth,s,cut,v)
    local function face(a,b,c)
        if s<0 then b,c = c,b end
        cloth:tri(a,b,c)
    end
    local function rim(a,b,drop,depth)
        local d,e = {b[1],b[2]-drop,b[3]-depth,0.72},{a[1],a[2]-drop,a[3]-depth,0.72}
        face(a,e,d)
        face(a,d,b)
    end
    local neck,nape = {s*0.071,1.693,0.004},{0,1.697,-0.046}
    local gorge = between(neck,v,0.36)
    local tip,step = {s*0.114,1.622,0.049},{s*0.099,1.585,0.06}
    local point = {s*cut.lapel,1.567,0.063}
    local side,rear,spine = {s*0.113,1.663,0.002},{s*0.081,1.647,-0.058},{0,1.634,-0.067}
    face(neck,gorge,step)
    face(neck,step,tip)
    face(gorge,v,point)
    face(gorge,point,step)
    face(neck,tip,side)
    face(neck,side,rear)
    face(neck,rear,spine)
    face(neck,spine,nape)
    rim(v,point,0.004,0.009)
    rim(point,step,0.004,0.009)
    rim(step,tip,0.006,0.012)
    rim(tip,side,0.022,0.01)
    rim(side,rear,0.015,-0.004)
    rim(rear,spine,0.004,-0.01)
end

-- Look past the open collar onto the lined back instead of through the coat.
local function lined(k,v)
    local cloth = Fabric.new(k,lining)
    local nape,deep = {0,1.697,-0.046},{0,1.43,-0.036,0.7}
    for s = -1,1,2 do
        local neck = {s*0.071,1.693,0.004}
        local a,b = s<0 and neck or deep,s<0 and deep or neck
        cloth:tri(a,b,nape)
        cloth:tri(a,v,b)
    end
    cloth:finish()
end

local function button(cloth,p)
    local ring = {}
    for i = 0,6 do
        local a = i*math.pi/3
        ring[i+1] = {p[1]-0.012*math.cos(a),p[2]-0.012*math.sin(a),p[3]+0.002,0.8}
    end
    cloth:cap(raised(p,0.008),ring)
end

-- Sew the buttons onto the overlap, so they follow the folds. The broad cut has a second row.
local function buttons(k,rows,double)
    local cloth = Fabric.new(k,horn)
    for _,b in ipairs({{3,0.35},{4,0.65},{5,0.58}}) do
        local above,below = rows[b[1]],rows[b[1]+1]
        for column = double and b[1]>3 and 0 or 1,1 do
            local t = 0.1+0.72*column
            button(cloth,between(between(above[3],above[4],t),between(below[3],below[4],t),b[2]))
        end
    end
    cloth:finish()
end

local function pocket(cloth,above,below,i)
    local function corner(u,t)
        local p = raised(between(between(above[i],above[i+1],u),between(below[i],below[i+1],u),t),0.009)
        p[4] = p[4]*0.93
        return p
    end
    local a,b,c,d = corner(0.1,0.3),corner(0.1,0.52),corner(0.95,0.52),corner(0.95,0.3)
    cloth:quad(a,b,c,d)
    local e,f = raised(b,-0.009),raised(c,-0.009)
    e[4],f[4] = 0.68,0.68
    cloth:quad(b,e,f,c)
end

-- The wire rests on top of the rail and carries the wooden shoulders inside the coat.
local function hanger(k,rail)
    local wire = 0.005
    local reach = rail.radius+wire
    local bottom = rail.y-1.4*reach
    local bend = {0,bottom,0}
    for i = 2,-2,-1 do
        local a = (i*45+22.5)*math.pi/180
        bend[#bend+1] = 0
        bend[#bend+1] = rail.y+reach*math.cos(a)/math.cos(math.pi/8)
        bend[#bend+1] = reach*math.sin(a)/math.cos(math.pi/8)
    end
    k:rod(0,1.685,0,0,bottom,0,wire,zinc,3)
    k:cord(wire,zinc,bend)
    for s = -1,1,2 do k:tube(0,1.692,0,s*0.095,1.629,0,0.012,0.008,4,oak) end
end

-- Hang one coat on the rail. Its seed sets length, flare, folds, sleeves and closure.
return function(k,color,seed,rail)
    local cut = {
        hem=0.47+seed%5*0.073,flare=0.194+seed%4*0.004,folds=folds[seed%3+1],slant=(seed%4-1.5)*0.005,
        bend=0.012+seed%3*0.008,cuff=0.985+seed%4*0.012,lapel=0.126+math.floor(seed/3)%3*0.008,
    }
    local cloth,rows = Fabric.new(k,color,M.wool),body(cut)
    local last = rows[#rows]
    local v = raised(rows[1][4],0.004)
    cloth:sheet(rows)
    cloth:cap({0,cut.hem+0.02,0,0.5},last,true)
    for s = -1,1,2 do
        lapel(cloth,s,cut,v)
        pocket(cloth,rows[5],rows[6],s<0 and 2 or 6)
    end
    cloth:finish()
    for s = -1,1,2 do sleeve(k,color,s,cut) end
    lined(k,v)
    buttons(k,rows,math.floor(seed/2)%2==0)
    hanger(k,rail)
end
