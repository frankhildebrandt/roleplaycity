local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Containers = {}
local iron = M.iron + 0x384849
local stacks = {
    {-14.6,-7.5, 0x396c83,0x964934,0xd39844}, {-12.05,-7.5, 0x9d503b,0x4e877e},
    {-14.6,-1.2, 0x9e5839,0xc49143}, {-12.05,-1.2, 0x47787d},
    {-13.4,6.8, 0xb57736}, {7.3,8.6, 0x305e77,0xad4f35}, {9.9,8.6, 0x40877b},
}

function Containers.build(site)
    for _, stack in ipairs(stacks) do
        local h = (#stack-2)*2.59
        site:box(stack[1],h/2,stack[2], 2.44,h,6.1)
    end
    for side = -1, 1, 2 do
        site:box(5.8+side*1.17,1.3,-6.5, 0.1,2.6,6.1,iron,1)
        site:box(5.8+side*1.22,1.28,-2.87, 0.1,2.53,1.15,C.rust,1)
    end
    site:box(5.8,1.3,-9.5, 2.24,2.6,0.1,C.rust,1)
    site:box(5.8,2.55,-6.46, 2.24,0.1,6.02,C.rust,1)
    site:box(5.8,0.55,-8.8, 2,1.1,1.1)
    site:light(5.8,2.22,-6.8, 3.6,0xffcf97,1.05)
    site:label("PL 308",7.3,1.78,11.704, 0.265,C.cream)
end

-- Keep the door pattern and corner castings when the corrugation is too small to read.
local function sealed(k, color)
    k:box(0,1.295,0, 2.41,2.57,6.06,M.iron+color)
    if k.detail > 1 then return end
    for side = -1, 1, 2 do
        k:box(side*1.155,1.3,3.012, 0.124,2.59,0.14,C.coal)
        k:box(side*0.56,1.28,3.034, 1.073,2.21,0.064,color)
        k:box(side*0.87,1.28,3.078, 0.047,2.32,0.039,C.zinc)
        k:box(0,1.295+side*1.21,3.04, 2.2,0.145,0.068,iron)
        if k.detail == 0 then
            k:box(side*0.196,1.28,3.078, 0.046,2.32,0.039,C.tin)
            k:box(side*0.335,0.87,3.098, 0.38,0.06,0.036,C.zinc)
            local wall = k:at(side*1.214,0,0,90*side)
            for i = -7, 7 do Paint.face(wall,i*0.4,1.288,0, 0.127,2.27,color) end
        end
    end
    Paint.face(k,-0.6,1.55,3.073, 0.43,0.43,C.yellow,45)
    Paint.face(k,-0.6,1.55,3.076, 0.26,0.26,C.coal,45)
end

function Containers.draw(k)
    for _, stack in ipairs(stacks) do
        for i = 3, #stack do sealed(k:at(stack[1],(i-3)*2.59,stack[2]), stack[i]) end
    end
    if k.detail > 1 then return end
    local hold = k:at(5.8,0,-6.5)
    Paint.sheet(hold,0,0.035,0, 2.24,6.1,C.oak)
    hold:box(0,2.47,0, 0.12,0.056,2.46,0x18ffe7ac)
    for side = -1, 1, 2 do
        hold:box(side*1.16,1.28,3.12, 0.15,2.54,0.15,C.ochre)
        if k.detail == 0 then
            for i = -4, 4 do hold:box(side*1.112,1.25,0.62*i, 0.044,2.5,0.092,C.zinc) end
            Cargo.frachtplombe(hold:at(side*0.494,0.035,-2.45))
        end
    end
    if k.detail == 0 then
        Cargo.bruchkiste(hold:at(-0.49,0.605,-2.45))
        Cargo.umreifung(hold:at(0.5,0.605,-2.42))
    else
        hold:box(0,0.5,-2.41, 1.92,1,0.64,C.wood)
    end
end

return Containers
