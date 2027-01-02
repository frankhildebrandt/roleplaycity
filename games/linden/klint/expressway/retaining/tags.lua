-- Short marker names, written with a slanted nib. Each letter lists its strokes in a box one unit high.
local letters = {
    A={0.5,{0,0,0.26,1,0.48,-0.04},{0.07,0.33,0.52,0.42}},
    E={0.5,{0.5,0.96,0.1,0.84,0.06,0.07,0.52,0},{0.09,0.46,0.42,0.53}},
    I={0.16,{0.11,1,0.04,-0.05}},
    K={0.56,{0.06,1,0,0},{0.53,0.98,0.06,0.46,0.59,-0.09}},
    M={0.68,{0,0,0.11,1,0.31,0.36,0.55,1.03,0.63,-0.04}},
    N={0.55,{0,0,0.08,1,0.41,0.04,0.52,1.08}},
    O={0.56,{0.27,1,0.02,0.62,0.17,0.03,0.49,0.28,0.47,0.79,0.31,0.97}},
    R={0.56,{0.02,-0.04,0.07,1,0.47,0.78,0.11,0.48,0.58,-0.1}},
    S={0.5,{0.5,0.88,0.2,1,0.05,0.74,0.44,0.38,0.31,0.03,-0.02,0.13}},
    Z={0.58,{0,0.91,0.51,0.99,0.03,0.05,0.62,0.09}},
    L={0.44,{0.07,1,0,0.02,0.46,0.06}},
    T={0.52,{0,0.93,0.55,1.01},{0.3,0.97,0.22,-0.1}},
    U={0.54,{0.05,1,0.02,0.19,0.27,-0.02,0.46,0.25,0.52,1.02}},
    V={0.52,{0,1.03,0.21,-0.05,0.55,1.06}},
    ["7"]={0.48,{0,0.9,0.5,0.97,0.17,-0.07}},
}
local names = {
    "SKOR","NIMO","ZEK7","ORIK","LUMZ","TOKA","VEZ","RUNE","ILSO","MOT7","UZO","KELT","NAVI","STRUL",
}
local nibX,nibY = 0.042,0.03

-- Neighbouring strokes lie on different layers, so that a turn never shares its plane with the stroke before it.
return function(k,x,y,size,color,chance,depth)
    local name = names[1+math.floor(chance*#names)]
    local layer = 0
    local function stroke(points,left)
        for i=3,#points,2 do
            local ax,ay,bx,by = points[i-2],points[i-1],points[i],points[i+1]
            if (bx-ax)*nibY-(by-ay)*nibX<0 then ax,ay,bx,by = bx,by,ax,ay end
            local a,b,c,d = left+size*ax,y+size*ay,left+size*bx,y+size*by
            local u,v,z = size*nibX,size*nibY,depth+layer%4*0.0032
            k:tri(a+u,b+v,z, a-u,b-v,z, c-u,d-v,z,color)
            k:tri(a+u,b+v,z, c-u,d-v,z, c+u,d+v,z,color)
            layer = layer+1
        end
    end
    for i=1,#name do
        local letter = letters[name:sub(i,i)]
        for j=2,#letter do stroke(letter[j],x) end
        x = x+size*(letter[1]+0.13)
    end
    stroke({0,-0.27,0.9,-0.2},x-size*1.9)
end
