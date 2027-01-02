-- How the tower rises above its podium: one or more volumes, each with a floor plan and the heights it covers.
-- Setbacks are measured in metres and differ per side, so no tier is a smaller copy of the one below. The turn from 0 to 1
-- moves the setbacks, which keeps neighbours with the same mass apart.
local Plan = require("games.linden.klint.towers.plan")
local Masses = {}

function Masses.terraced(w,d,low,top,turn)
    local rise,z = top-low,1.5*(turn-0.5)
    local first,second,third = low+rise*(0.22+0.22*turn),low+rise*(0.50+0.20*turn),low+rise*(0.80+0.10*turn)
    local cut = 4.6+2.8*turn
    return {
        {plan=Plan.notch(w-2.4,d-2.4,2+1.4*turn),low=low,high=first},
        {plan=Plan.notch(w-2.4-cut,d-6.4,3.2,0,z),low=first,high=second},
        {plan=Plan.notch(w-7-cut,d-11,2.8,0,z),low=second,high=third},
        {plan=Plan.notch(w-12-cut,d-16,2.2,0,z),low=third,high=top},
    }
end

-- Broad and narrow fronts take turns on the way up.
function Masses.stepped(w,d,low,top,turn)
    local rise,x = top-low,2*(turn-0.5)
    local first,second,third = low+rise*(0.18+0.24*turn),low+rise*(0.54+0.16*turn),low+rise*(0.84+0.06*turn)
    return {
        {plan=Plan.rect(w-2,d-2),low=low,high=first},
        {plan=Plan.rect(w-9-3*turn,d-2.6,x,0),low=first,high=second},
        {plan=Plan.rect(w-12.8,d-10,x,-1.5),low=second,high=third},
        {plan=Plan.notch(w-18,d-15,1.8,x,-1),low=third,high=top},
    }
end

function Masses.notched(w,d,low,top,turn)
    local cut = math.min(w,d)*0.11
    local upper = low+(top-low)*(0.70+0.18*turn)
    return {
        {plan=Plan.notch(w-1.6,d-1.6,cut),low=low,high=upper},
        {plan=Plan.notch(w*0.72,d*0.72,cut*0.8),low=upper,high=top},
    }
end

function Masses.slab(w,d,low,top,turn)
    return {
        {plan=Plan.rect(w-3,d*0.56,0,-d*0.1),low=low,high=top},
        {plan=Plan.rect(w*0.62,d*0.40,-w*0.13,d*0.25),low=low,high=low+(top-low)*(0.25+0.4*turn)},
    }
end

function Masses.twin(w,d,low,top,turn)
    return {
        {plan=Plan.rect(w*0.52,d-3,-w*0.2,0),low=low,high=top},
        {plan=Plan.rect(w*0.46,d-9,w*0.23,-2),low=low,high=low+(top-low)*(0.62+0.25*turn)},
    }
end

-- Wide towers fold their corners further back in the upper half. Slim ones keep one shape.
function Masses.chamfered(w,d,low,top,turn)
    local u,v,cut = w-math.min(4,w*0.12),d-math.min(3,d*0.1),math.min(4,w*0.2)
    if w<20 then return {{plan=Plan.chamfer(u,v,cut),low=low,high=top}} end
    local middle = low+(top-low)*(0.45+0.2*turn)
    return {{plan=Plan.chamfer(u,v,cut),low=low,high=middle},{plan=Plan.chamfer(u,v,2.1*cut),low=middle,high=top}}
end

function Masses.round(w,d,low,top)
    return {{plan=Plan.round(w-4,d-4,6),low=low,high=top}}
end

function Masses.shaft(w,d,low,top)
    return {{plan=Plan.rect(w-6,d-5),low=low,high=top}}
end

return Masses
