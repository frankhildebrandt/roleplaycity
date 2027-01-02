-- The windows of one wall of a factory. A narrower pitch gives more of them, except where real rooms lie behind.
return function(b,look,bays,distant)
    if b.residents then return bays end
    local width = bays.count*bays.gap
    local count = math.max(2,math.floor(width/(distant and 6.4 or look.pitch or 4)))
    if look.columns and not distant then count = 2*math.max(2,math.floor(width/4)) end
    local gap = width/count
    return {floors=bays.floors,step=bays.step,count=count,gap=gap,width=gap*look.width,height=bays.step*look.height}
end
