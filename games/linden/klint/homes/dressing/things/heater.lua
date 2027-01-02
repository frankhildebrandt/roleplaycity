local M = require("games.linden.scenery.materials")
local paint = M.lacquer+0xe6e1d6

-- Ribs on the wall with a valve and two pipes into the floor.
return function(k,w,high,color)
    color = color or paint
    local count = math.floor(w/0.075)
    for i=1,count do k:box((i-(count+1)/2)*0.075,0.12+high/2,0.06,0.052,high,0.07,color) end
    for _,y in ipairs({0.17,0.07+high}) do k:box(0,y,0.06,count*0.075,0.045,0.05,color) end
    for s=-1,1,2 do k:rod(s*(count*0.0375+0.03),0,0.06,s*(count*0.0375+0.03),0.18,0.06,0.011,color,6) end
    k:box(count*0.0375+0.03,0.19,0.07,0.045,0.045,0.06,0xd9d4c8)
end
