local Shop = require("games.linden.klint.community.shop")
local Boutique = {}
-- Where a stack of knitwear fits between the goods of a table, in metres from its middle. The other tables are full.
local stacks = {mode_salon_havn_={-0.4,0},mode_salon_fundstueck_={0.27,0.17}}

-- One changing room per side shares the rear partition with the office and the washroom.
local function cabin(b,s)
    local paint = b.design.trim
    local inner,outer = b.half-4.08,b.half-0.13
    local x = s*(inner+outer)/2
    b:wall(x,1.51,-9.16,outer-inner,3.02,0.14,paint)
    for t=-1,1,2 do b:wall(s*inner,1.51,-10.9+t*1.25,0.14,3.02,0.94,paint) end
    b:wall(s*inner,2.735,-10.9,0.14,0.57,1.56,paint)
    b:door(s<0 and 4 or 5,s*inner,-10.9,1.56,-s*90,"privacy")
    b:prop("mode_haus_spiegel",x,-12.46,0,0.11)
    b:prop("mode_haus_haken",s*outer,-11.72,-s*90,1.52)
    b:prop("mode_haus_bank",s*(outer-0.5),-10.72,-s*90)
    b:prop("mode_haus_matte",x,-10.93)
    b:box(x,3.04,-10.9,outer-inner,0.12,3.49,paint)
    b:box(x,2.93,-10.9,1.9,0.12,0.18,0x01fff2dc)
    b:light(x,2.63,-10.9,3.4,0xffefe3,0.94)
end

local function window(b,s,line,lift)
    local x,w = s*(b.half+1.3)/2,b.half-1.7
    b:wall(x,lift/2,-1.13,w,lift,1.5,b.design.trim)
    b:box(x,lift+0.018,-1.13,w+0.04,0.036,1.54,b.design.ink)
    b:prop(line.."puppe_links",x-1.05,-1.16,12,lift+0.036)
    b:prop(line.."puppe_rechts",x+1.05,-1.16,-10,lift+0.036)
end

-- Windows, racks, tables and changing rooms follow one plan. Each label picks its goods and adds its own centrepiece.
function Boutique.fit(b)
    local design = b.design
    local furniture = design.furniture or design.lines
    Shop.front(b,design.name,design.ink,design.serif)
    for i,s in ipairs({-1,1}) do
        window(b,s,design.lines[i],0.38)
        cabin(b,s)
        for n=1,2 do b:prop(design.racks[i][n],s*(b.half-0.55),-1.05-n*2.72,-s*90) end
        b:prop(furniture[i].."teppich",s*(b.half-4.1),-5.3,90)
        b:prop(furniture[i].."tisch_en",s*(b.half-4.1),-5.3,90,0.008)
        local stack = stacks[furniture[i]]
        if stack then b:prop("zweitfaden_stapel",s*(b.half-4.1)+stack[2],-5.3-stack[1],90,0.83) end
    end
    b:prop("klint_ladentheke",b.half-2.9,-8.5)
    b:prop("mode_salon_kartenleser",b.half-2.4,-8.26,-9,1.032)
    b:prop("klint_kasse",b.half-3.4,-8.47,0,1.032)
end

return Boutique
