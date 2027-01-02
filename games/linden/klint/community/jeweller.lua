local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local petrol,gold,velvet = 0x163f43,0xdec18a,M.wear+0x163236
local Jewel = {shop=true,safe=true,skin=M.exterior(M.concrete)+0xd8c6a2,stone=M.concrete+0xe2d8c2,trim=petrol,floor=M.concrete+0xb8a78c}

local function counter(b,x,z)
    b:solid(x,0.61,z,4.21,1.22,1.12)
    b:box(x,0.39,z,4.16,0.78,1.07,petrol)
    b:box(x,0.76,z,4.23,0.064,1.12,gold)
    b:box(x,0.803,z,4.05,0.037,1,velvet)
    b:box(x,1.207,z,4.21,0.024,1.11,M.pane+0xf7fbfc)
    for s=-1,1,2 do
        b:box(x+s*2.08,0.99,z,0.024,0.42,1.11,M.pane+0xdceded)
        b:box(x,0.99,z+s*0.545,4.21,0.42,0.024,M.pane+0xe6efee)
        for t=-1,1,2 do b:box(x+s*2.08,1,z+t*0.548,0.045,0.46,0.045,gold) end
    end
end

function Jewel.fit(b)
    Shop.front(b,"ALDER & VALE",gold,false)
    for s=-1,1,2 do
        counter(b,s*4.05,-0.94)
        counter(b,s*4.05,-4.87)
        b:box(s*4.27,1.52,-10.49,4.61,2.82,0.08,petrol)
        for i=-1,1 do
            local x = s*4.27+i*1.38
            b:box(x,1.61,-10.39,1.18,1.76,0.14,gold)
            b:box(x,1.61,-10.29,1.07,1.64,0.11,velvet)
        end
    end
    b:prop("kcpd_safe",0,-15.38)
    b:prop("zweitfaden_tisch",4.29,-7.95)
    b:prop("polizei_stuhl",4.29,-6.86,180)
    b:prop("polizei_stuhl",4.29,-9.16,0)
    b:prop("mode_salon_kartenleser",4.78,-7.86,-15,0.84)
    b:prop("polizei_schreibtisch",-4.19,-8.01)
    b:prop("polizei_drehstuhl",-4.19,-9.12)
    b:prop("polizei_schreibtischlampe",-4.87,-8.16,35,0.761)
    b:box(-4.12,0.776,-8,0.87,0.03,0.59,velvet)
    b:box(-4.18,0.801,-7.51,0.18,0.06,0.34,M.planks+0x986039)
end

local function rings(k,x,z)
    for i=-2,2 do
        local u = x+i*0.774
        local h = 0.075+(2-math.abs(i))*0.064
        k:box(u,0.822+h/2,z,0.57,h,0.61,i%2==0 and velvet or 0xe9d9b8)
        local y = 0.844+h
        for s=-1,1,2 do
            k:loop(u+s*0.093,y+0.052,z,0.065,0.065,0.013,s<0 and gold or 0xdfe4eb,true,12)
        end
        k:ball(u+0.093,y+0.132,z,0.029,0x01e3ffff)
    end
end

function Jewel.draw(k)
    k:cord(0.04,gold,{-3.37,3.29,0.31,-3.09,3.79,0.31,-2.81,3.29,0.31,-3.23,3.53,0.31,-2.94,3.53,0.31})
    for s=-1,1,2 do
        rings(k,s*4.05,-0.94)
        rings(k,s*4.05,-4.87)
        for i=-1,1 do
            local x = s*4.27+i*1.38
            k:cord(0.02,gold,{x-0.35,2.21,-10.18,x-0.19,1.69,-10.18,x,1.53,-10.18,
                              x+0.19,1.69,-10.18,x+0.35,2.21,-10.18})
            k:oval(x,1.42,-10.18,0.079,0.137,0.049,8,i==0 and 0x3eaaa5 or 0xd8bc80)
            Shop.pendant(k,x,-4.87,2.96,gold)
        end
    end
    k:rod(-4.44,0.814,-7.86,-4.2,0.814,-8.18,0.023,0x97633b)
    k:rod(-4.31,0.844,-8.24,-4.13,0.844,-8.12,0.049,0x808689,8)
    k:loop(-3.94,0.81,-7.96,0.087,0.087,0.018,gold,false,12)
    k:loop(-4,1.31,-8.24,0.15,0.15,0.029,gold,true,16)
    k:rod(-3.85,0.78,-8.24,-3.85,1.33,-8.24,0.025,gold)
end

return Jewel
