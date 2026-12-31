local pitch,depth,crest = 0.104,0.016,0.27

-- The curtain of a roller shutter. Every slat leans outwards from its upper edge and folds back just above the next one.
return function(k,x,z,low,high,w,color)
    local count = math.floor((high-low)/pitch+0.5)
    local step,left,right = (high-low)/count,x-w/2,x+w/2
    local function band(y,out,v,far)
        k:tri(left,y,out,right,y,out,right,v,far,color)
        k:tri(left,y,out,right,v,far,left,v,far,color)
    end
    for i=0,count-1 do
        local y = low+i*step
        band(y,z,y+crest*step,z+depth)
        band(y+crest*step,z+depth,y+step,z)
    end
end
