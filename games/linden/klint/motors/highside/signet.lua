-- A front wheel in the air: tyre, fork and handlebar. Size 1 is the sign on the facade.
return function(k,size,ink,metal)
    local function at(...)
        local p = {...}
        for i=1,#p do p[i] = p[i]*size end
        return unpack(p)
    end
    local x,y,r = at(-0.2,-0.12,0.46)
    k:loop(x,y,0,r,r,0.11*size,ink,true,size<0.6 and k.detail==0 and 28 or 18)
    local function bar(a,b,c,d,radius)
        local u,v,w,t,z = at(a,b,c,d,0.05)
        k:rod(u,v,z,w,t,z,radius*size,metal)
    end
    bar(-0.2,-0.12,0.3,0.56,0.075)
    bar(0.08,0.62,0.62,0.42,0.07)
end
