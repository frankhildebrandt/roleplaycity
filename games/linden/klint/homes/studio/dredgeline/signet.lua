-- A dredger's bucket on its line: a slack cable, a hook and a toothed bowl. Flat on a wall, within half its size.
return function(k,size,color,fine)
    local function quad(...)
        local p = {...}
        k:tri(p[1]*size,p[2]*size,0,p[3]*size,p[4]*size,0,p[5]*size,p[6]*size,0,color)
        k:tri(p[1]*size,p[2]*size,0,p[5]*size,p[6]*size,0,p[7]*size,p[8]*size,0,color)
    end
    local count = fine and 12 or 6
    local function sag(t) return 0.42-0.2*math.sin(t*math.pi) end
    for i=1,count do
        local a,b = (i-1)/count,i/count
        quad(a-0.5,sag(a)-0.03,b-0.5,sag(b)-0.03,b-0.5,sag(b)+0.03,a-0.5,sag(a)+0.03)
    end
    quad(-0.03,0.05,0.03,0.05,0.03,0.24,-0.03,0.24)
    quad(-0.3,0.02,0.3,0.02,0.3,0.09,-0.3,0.09)
    quad(-0.18,-0.3,0.18,-0.3,0.3,-0.02,-0.3,-0.02)
    for i=-1,1 do quad(i*0.12-0.035,-0.42,i*0.12+0.035,-0.42,i*0.12+0.05,-0.32,i*0.12-0.05,-0.32) end
end
