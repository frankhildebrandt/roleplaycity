-- A flat round face towards +Z. Everything that is only seen from the front needs no more than this.
return function(k,x,y,z,r,sides,color)
    for i=1,sides do
        local a,b = (i-1)*2*math.pi/sides,i*2*math.pi/sides
        k:tri(x,y,z,x+r*math.cos(a),y+r*math.sin(a),z,x+r*math.cos(b),y+r*math.sin(b),z,color)
    end
end
