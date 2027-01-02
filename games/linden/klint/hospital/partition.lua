local white,panel,teal = 0xe9e6da,0xcfd6cf,0x125359

-- Painted board above a washable impact panel. A coloured strip covers the joint.
return function(b,x,z,w,d)
    b:solid(x,1.98,z,w,3.96,d)
    b:box(x,0.069,z,w+0.034,0.142,d+0.034,teal)
    b:box(x,2.44,z,w,3.04,d,white)
    b:box(x,0.53,z,w+0.02,0.78,d+0.02,panel)
    b:box(x,0.94,z,w+0.03,0.05,d+0.03,b.color)
end
