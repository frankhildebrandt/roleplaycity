local brands = {
    snack = {"Rook Market", "rook", 0x16433e, 0xffc15e, {"apple","pastry","bread","water"}},
    pizza = {"Ninth St. Diner", "bowl", 0x884431, 0xfae8bd, {"moewenrot","deichgruen","water","food"}},
    coffee = {"Pier Coffee", "cup", 0x254244, 0xf4cec0, {"coffee","pastry","water"}},
    fashion = {"Cutler & Pike", "lapel", 0x20262b, 0xd4b583},
}

-- Share local coordinates between the storefront, the cash register and the sales floor.
local function unit(id,kind,x,z,dir,w)
    local name,mark,color,ink,stock=unpack(brands[kind])
    local a=math.rad(dir)
    local c,s=math.cos(a),math.sin(a)
    local shop={id=id,name=name,kind=kind,mark=mark,color=color,ink=ink,stock=stock,w=w,
        origin={x=x,z=z+13056,yaw=dir},label="Ironhook Field"}
    function shop.point(u,v)
        return x+c*u+s*v,z-s*u+c*v
    end
    if stock then
        shop.x,shop.z=shop.point(0.94,-1.37)
        shop.z=shop.z+13056
    else
        shop.service="shop"
        function shop.sales(u,v) return math.abs(u)<w/2-0.1 and v<0 and v>-4.55 end
    end
    return shop
end

return {
    unit("aircoffee","coffee",94,29.10,-90,3.65),
    unit("airwear","fashion",94,32.75,-90,3.65),
    unit("airpizza","pizza",94,36.40,-90,3.65),
    unit("airsnack","snack",94,40.05,-90,3.65),
    unit("hallpizza","pizza",53.35,4.52,90,7.8),
    unit("hallcoffee","coffee",53.35,12.32,90,7.8),
}
