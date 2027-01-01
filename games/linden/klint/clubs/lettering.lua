-- Small metal capitals for door plates. Letters are strokes on a grid four units wide and six units high.
local letters = {
    W={{0,6,1,0,2,4,3,0,4,6}},C={{4,5,3,6,1,6,0,5,0,1,1,0,3,0,4,1}},
    B={{0,0,0,6,3,6,4,5,4,4,3,3,0,3},{3,3,4,2,4,1,3,0,0,0}},
    U={{0,6,0,1,1,0,3,0,4,1,4,6},{1,7.1,1,7.9},{3,7.1,3,7.9}},
    R={{0,0,0,6,3,6,4,5,4,4,3,3,0,3},{2,3,4,0}},O={{1,0,0,1,0,5,1,6,3,6,4,5,4,1,3,0,1,0}},
    P={{0,0,0,6,3,6,4,5,4,4,3,3,0,3}},E={{4,0,0,0,0,6,4,6},{0,3,3,3}},N={{0,0,0,6,4,0,4,6}},
    S={{4,5,3,6,1,6,0,5,0,4,1,3,3,3,4,2,4,1,3,0,1,0,0,1}},A={{0,0,2,6,4,0},{0.7,2,3.3,2}},L={{0,6,0,0,4,0}},
    V={{0,6,2,0,4,6}},I={{2,0,2,6}},
}
local pitch = 5.6
local Lettering = {}

-- The width of a word for letters with this height in metres.
function Lettering.width(text,height) return (#text*pitch-1.6)*height/6 end

-- Centre the word on the origin of the frame.
function Lettering.draw(k,text,height,color)
    local unit,left = height/6,-(#text*pitch-1.6)/2
    for i=1,#text do
        local x = left+(i-1)*pitch
        for _,line in ipairs(letters[text:sub(i,i)]) do
            for j=1,#line-3,2 do
                k:rod((x+line[j])*unit,(line[j+1]-3)*unit,0,(x+line[j+2])*unit,(line[j+3]-3)*unit,0,0.063*height,color,5)
            end
        end
    end
end

return Lettering
