local M = require("games.linden.scenery.materials")
local marks = {
    slatecuts={{-4,4,3,-2,4,-3,3,-4,2,-3,3,-2},{4,4,-3,-2,-4,-3,-3,-4,-2,-3,-3,-2}},
    brasscomb={{-5,3,5,3,5,-3},{-5,3,-5,-3},{-3,3,-3,-2},{-1,3,-1,-2},{1,3,1,-2},{3,3,3,-2}},
    drypoint={{-4,0,0,5,4,0,0,-5,-4,0},{0,-5,0,0},{-1,0,0,1,1,0,0,-1,-1,0}},
    ironmark={{-5,4,5,4,3,1,1,1,1,-2,4,-4,-4,-4,-1,-2,-1,1,-3,1,-5,4}},
    threadline={{-5,-4,2,4,4,4,4,2,-5,-4},{-4,3,-1,2,2,-3,5,-2}},
    halftone={{-5,-4,5,-4},{-4,-2,4,-2},{-3,0,3,0},{-2,2,2,2},{-1,4,1,4}},
}

local poles = {slatecuts=true,halftone=true}

local function emblem(k,s)
    for _,line in ipairs(marks[s.id]) do
        for i=3,#line,2 do
            k:rod(line[i-2]*0.079,line[i-1]*0.079,0,line[i]*0.079,line[i+1]*0.079,0,0.032,s.ink,6)
        end
    end
end

local function barberPole(k)
    k:post(0,0.95,0,0.118,1.04,0xffefd7,nil,12)
    for i=1,24 do
        local a,b = (i-1)*math.pi/6,i*math.pi/6
        k:rod(math.sin(a)*0.118,0.95+(i-1)*0.043,math.cos(a)*0.118,
            math.sin(b)*0.118,0.95+i*0.043,math.cos(b)*0.118,0.036,0xb63324,6)
    end
    for _,y in ipairs({0.91,2.02}) do
        k:post(0,y,0,0.17,0.08,0xb4b6aa,nil,12)
        k:box(0,y+0.04,-0.19,0.1,0.07,0.38,0x293133)
    end
end

return function(k,s)
    local frame = M.iron+s.paint
    k:box(0,3.43,0,14.24,1.15,0.53,frame)
    k:box(0,2.66,0,2.4,0.41,0.18,frame)
    if k.detail>1 then
        k:box(0,1.43,0,14,2.86,0.12,M.lit+0x3c4748)
        return
    end
    k:box(0,2.86,0.25,14.26,0.05,0.18,s.ink)
    k:box(0,2.81,0.78,3.35,0.1,1.66,frame)
    k:box(0,2.75,1.41,2.63,0.028,0.11,0x01ffdda1)
    emblem(k:at(-5.96,3.43,0.31),s)
    for side=-1,1,2 do
        local x = side*4.1
        k:box(side*7.08,1.43,0,0.24,2.86,0.26,frame)
        k:box(x,0.205,0,5.8,0.41,0.31,frame)
        k:box(x,0.42,0.08,5.82,0.064,0.32,s.ink)
        k:box(x,2.38,0,5.8,0.082,0.19,frame)
        local count = s.id=="ironmark" and 6 or 3
        for i=0,count do
            local u = side*(1.2+i*5.8/count)
            k:box(u,1.46,0,0.085,2.92,0.19,frame)
            if s.id=="brasscomb" then k:box(u,1.46,0.101,0.028,2.91,0.02,s.ink) end
        end
        if s.id=="threadline" then
            for i=1,12 do
                k:box(x-3.25+i*0.5,2.48,-0.19,0.47,0.87,0.18,i%2==0 and s.paint or s.ink)
            end
        end
    end
    if poles[s.id] and k.detail==0 then barberPole(k:at(-1.35,0,0.41)) end
end
