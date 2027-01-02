-- Block letters of the sign painters as centre lines on a field of four by six.
local Surface = require("games.linden.klint.houses.industrial.surface")
local top,middle,foot = {0,6,4,6},{0,3,4,3},{0,0,4,0}
local left,right = {0,0,0,6},{4,0,4,6}
local glyphs = {
    A={{0,0,2,6},{4,0,2,6},{1,2,3,2}}, B={left,{0,6,3.5,6},{0,3,3.5,3},{0,0,3.5,0},{4,3.5,4,5.6},{4,0.4,4,2.5}},
    C={left,top,foot}, D={left,{0,6,3.3,6},{0,0,3.3,0},{4,0.5,4,5.5}}, E={left,top,{0,3,3.2,3},foot},
    F={left,top,{0,3,3.2,3}}, G={left,top,foot,{4,0,4,2.8},{2.3,2.8,4,2.8}}, H={left,right,middle}, I={{2,0,2,6}},
    K={left,{0,2.4,4,6},{1.3,3.5,4,0}}, L={left,foot}, M={left,right,{0,6,2,2.2},{4,6,2,2.2}}, N={left,right,{0,6,4,0}},
    O={left,right,top,foot}, P={left,top,middle,{4,3,4,6}}, R={left,top,middle,{4,3,4,6},{1.8,3,4,0}},
    S={top,middle,foot,{0,3,0,6},{4,0,4,3}}, T={top,{2,0,2,6}}, U={left,right,foot}, Y={{0,6,2,3},{4,6,2,3},{2,0,2,3}},
}
local Letters = {advance=0.95}

local function stroke(k,x,y,z,unit,way,line,color)
    local a,b,c,d = unpack(line)
    local level = b==d
    local u,v = level and 0 or 0.48*unit,level and 0.48*unit or 0
    local reach = level and 0.48 or 0
    local ax,cx = x+way*(a-reach-2)*unit,x+way*(c+reach-2)*unit
    local ay,cy = y+(b-3)*unit,y+(d-3)*unit
    Surface.tip(k,ax-u,ay-v,z,ax+u,ay+v,cx+u,cy+v,color,color)
    Surface.tip(k,ax-u,ay-v,z,cx+u,cy+v,cx-u,cy-v,color,color)
end

-- One centred line of this height on a wall that faces away from the middle of the house.
function Letters.draw(k,text,y,z,height,color)
    local unit,way = height/7,z<0 and -1 or 1
    for i=1,#text do
        local x = way*(i-(#text+1)/2)*height*Letters.advance
        for _,line in ipairs(glyphs[text:sub(i,i)] or {}) do stroke(k,x,y,z,unit,way,line,color) end
    end
end

return Letters
