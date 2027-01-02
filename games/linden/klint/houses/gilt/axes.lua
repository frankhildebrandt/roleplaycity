-- The groups of windows along one wall, symmetrical about its middle.
local Axes = {}
local kinds = {
    P={sashes={1.2,1.2},post=0.36},
    S={sashes={1.46},post=0},
    T={sashes={0.74,1.5,0.74},post=0.2},
}

-- Across town each group is one pane. There are fewer and wider ones, which keep the share of glass.
local distant = 7.4

local function group(letter,x,wide)
    local kind = kinds[letter]
    local span = (#kind.sashes-1)*kind.post
    for _,w in ipairs(kind.sashes) do span = span+w end
    span = span*(wide or 1)
    local sashes,left = {},-span/2
    for _,w in ipairs(wide and {span} or kind.sashes) do
        sashes[#sashes+1] = {from=x+left,to=x+left+w}
        left = left+w+kind.post
    end
    return {x=x,from=x-span/2,to=x+span/2,sashes=sashes,letter=letter}
end

-- The street front has an odd number of groups, so its door stands below the middle one.
function Axes.of(p,width,front,merged)
    local pitch = merged and distant or p.pitch
    local count = front and 2*math.floor(width/(2*pitch))+1 or math.floor(width/pitch+0.5)
    local list,gap = {},width/count
    for i=1,count do
        local place = i-(count+1)/2
        local n = math.floor(math.abs(place))%#p.pattern+1
        list[i] = group(p.pattern:sub(n,n),place*gap,merged and distant/p.pitch)
    end
    return list
end

return Axes
