local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Leaves = {}
local still = {x=0,y=0,z=0,yaw=0}
-- The collider matches the service doors of the shops, so reach, hearing and travel stay the same.
local block = {w=1.24,h=2.402,d=0.107,y=1.204}
local styles = {
    rubyrooms={leaf=M.planks+0x5c2530,panel=M.velvet+0x5c1626,metal=M.lacquer+0xb98a4a,plate=M.lacquer+0x2a0f18},
    aftercut={leaf=M.iron+0x343a48,panel=M.iron+0x454d5e,metal=M.iron+0x8d9299,plate=M.iron+0x1b1b24},
    velvetfinch={leaf=M.lacquer+0x15413e,panel=M.planks+0x533627,metal=M.lacquer+0xc59b5d,plate=M.lacquer+0x221f23},
}
-- Letters are strokes on a grid four units wide and six units high.
local letters = {
    W={{0,6,1,0,2,4,3,0,4,6}},C={{4,5,3,6,1,6,0,5,0,1,1,0,3,0,4,1}},
    B={{0,0,0,6,3,6,4,5,4,4,3,3,0,3},{3,3,4,2,4,1,3,0,0,0}},
    U={{0,6,0,1,1,0,3,0,4,1,4,6},{1,7.1,1,7.9},{3,7.1,3,7.9}},
    R={{0,0,0,6,3,6,4,5,4,4,3,3,0,3},{2,3,4,0}},O={{1,0,0,1,0,5,1,6,3,6,4,5,4,1,3,0,1,0}},
}

local function word(k,text,color)
    local unit = 0.0145
    local left = -(#text*5.6-1.6)/2
    for i=1,#text do
        for _,line in ipairs(letters[text:sub(i,i)]) do
            for j=1,#line-3,2 do
                local x = left+(i-1)*5.6
                k:rod((x+line[j])*unit,(line[j+1]-3)*unit,0,(x+line[j+2])*unit,(line[j+3]-3)*unit,0,0.0055,color,5)
            end
        end
    end
end

-- Both faces carry a panel above and below the rail, a kick plate, a bar handle and the sign.
local function face(k,s,text)
    k:bevel(0,1.66,0.03,0.94,0.98,0.02,s.panel,0.03,0.01)
    k:bevel(0,0.67,0.03,0.94,0.62,0.02,s.panel,0.03,0.01)
    k:box(0,0.17,0.028,1.16,0.26,0.008,s.metal)
    for t=-1,1,2 do
        k:box(0,1.66+t*0.505,0.034,0.97,0.016,0.014,s.metal)
        k:box(t*0.483,1.66,0.034,0.016,1.02,0.014,s.metal)
    end
    k:bevel(0,1.72,0.045,0.42,0.19,0.014,s.plate,0.02,0.006)
    word(k:at(0,1.715,0.053),text,s.metal)
    k:post(0.545,0.94,0.052,0.012,0.36,s.metal,nil,8)
    for t=-1,1,2 do k:rod(0.545,1.12+t*0.13,0.02,0.545,1.12+t*0.13,0.052,0.009,s.metal,6) end
end

local function sketch(style,text)
    return function(g)
        local k = Frame.new(g,still,still,0)
        k:bevel(0,block.y,0,block.w,block.h,0.046,style.leaf,0.012,0.008)
        for t=-1,1,2 do k:box(t*0.44,2.424,0,0.06,0.04,0.03,style.metal) end
        face(k,style,text)
        face(k:at(0,0,0,180),style,text)
    end
end

-- Name both leaves of a club. The first call registers them.
function Leaves.of(objects,id)
    local names = {office=id.."_buerotuer",washroom=id.."_wctuer"}
    if not objects.library[names.office] then
        objects:define(names.office,{draft={block},sketch=sketch(styles[id],"BURO")})
        objects:define(names.washroom,{draft={block},sketch=sketch(styles[id],"WC")})
    end
    return names
end

return Leaves
