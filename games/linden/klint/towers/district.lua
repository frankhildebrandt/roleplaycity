-- Which design stands on which lot of Crown Point. Neighbours differ in design and in tone, and dark or glazed shafts
-- stand between the pale stone along the water. One column covers 48 metres from west to east, one row 48 metres from
-- north to south. Hotels wear their own colours on the design of their lot. A dot marks a building site or an open lot.
local District = {west=3,north=254}
local names = {l="limestone",b="buff",g="glazed",r="russet",s="slate",p="bands",a="aluminium",z="bronze",u="blue",f="frame"}
local lots = {
    "urzubzsrubzs",
    "lsbfargzpsfr",
    "..rzbusb.r..",
    "..parlzrgu..",
    "....sbau....",
    "....grzl....",
}

-- Slim lots carry a shaft of glass. Two of them may share a field, so they take turns on a finer grid.
local function slim(x)
    return math.floor(x/16)%2==0 and "blue" or "bronze"
end

-- The name of the design for a house in world coordinates, or nothing away from the towers downtown.
function District.design(b)
    local column,row = math.floor(b.x/48+0.5)-District.west+1,math.floor(b.z/48+0.5)-District.north+1
    if column<1 or column>12 or row<1 or row>7 then return end
    if b.w<20 then return slim(b.x) end
    return lots[row] and names[lots[row]:sub(column,column)]
end

return District
