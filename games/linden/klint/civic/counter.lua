local brass,top,dark = 0xb59961,0xd8d2c2,0x24201c

-- A public service counter in the wood and colour of its building. Local +Z faces the visitors.
return function(k,c)
    k:box(0,0.06,-0.03,4,0.12,0.78,dark)
    k:box(0,0.56,0,4.08,0.88,0.82,c.panel)
    k:box(0,1.02,0.02,4.16,0.045,0.92,top)
    k:box(0,0.94,0.415,4.08,0.03,0.016,brass)
    if k.detail>0 then return end
    for i=-3,3,2 do
        k:box(i*0.505,0.54,0.414,0.9,0.66,0.014,c.trim)
        k:box(i*0.505,0.54,0.421,0.82,0.58,0.012,c.panel)
    end
    for s=-1,1,2 do
        k:box(s*1.02,1.05,0.3,0.34,0.008,0.24,0x3a4144)
        k:box(s*1.02+0.36,1.06,0.3,0.1,0.03,0.05,brass)
        k:rod(s*1.02+0.36,1.07,0.3,s*1.02+0.44,1.16,0.28,0.006,dark,5)
        k:box(s*1.02-0.4,1.085,0.26,0.16,0.09,0.11,0xe9e5d8)
    end
end
