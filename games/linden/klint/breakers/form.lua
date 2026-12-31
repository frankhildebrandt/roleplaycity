-- The masses of the four villa types in the frame of the house. Facade and floor plan share these measures.
local Form = {pitch=3.35,entry=3.44}

local function box(x,z,w,d)
    return {x=x,z=z,w=w,d=d,x1=x-w/2,x2=x+w/2,z1=z-d/2,z2=z+d/2}
end

local function block(x,z,w,d,low,high,color,hollow)
    local b = box(x,z,w,d)
    b.low,b.high,b.color,b.hollow = low,high,color,hollow
    return b
end

-- A sun deck lies in front of the pavilion and ends at the edge of the storey below.
local function deck(x,z2,w,depth)
    return box(x,z2-depth/2,w,depth)
end

local variants = {}

function variants.tower(form,s,w,d,front,p)
    form[1] = box(-s*w*0.09,-0.98,w*0.74,d-3.1)
    form.blocks[1] = block(s*w*0.371,-0.18,w*0.2,d-1.42,0,6.82,p.stone,true)
    form.screens[1] = {level=1,x=-s*w*0.328,z=front-2.37,w=w*0.21,h=3.01}
end

function variants.gable(form,s,w,d,front,p)
    form[1] = box(s*w*0.18,-0.12,w*0.55,d-1.2)
    form.blocks[1] = block(-s*w*0.325,-d*0.15,w*0.25,d*0.51,0.005,7.235,p.wood)
    form.screens[1] = {level=1,x=s*w*0.355,z=front-0.56,w=w*0.13,h=3.01}
end

function variants.pier(form,s,w,d,front,p)
    form[1] = box(0,-0.97,w-1.2,d-3.15)
    form[2] = box(-s*w*0.124,-1.69,w*0.6,d-5.3)
    form.blocks[1] = block(s*w*0.332,-1,w*0.18,d-2.22,0.01,10.07,p.stone)
    form.screens[1] = {level=2,x=-s*w*0.21,z=front-4.17,w=w*0.24,h=2.99}
    form.decks[2] = deck(0,front-2.32,w-1.51,2.02)
end

function variants.frame(form,_,w,d,front,p)
    form[1] = box(0,-1.32,w-1.46,d-4.07)
    for i=-1,1,2 do
        form.blocks[#form.blocks+1] = block(i*(w/2-0.42),0,0.44,d-0.32,0,6.7,p.trim)
    end
    form.pergola = true
end

local names = {"tower","gable","pier","frame"}

-- The seed decides which side the garage, the tower and the screens take.
function Form.of(b)
    if b.form then return b.form end
    local w,d = b.w,b.d
    local form = {name=names[b.variant],side=b.seed%2==1 and 1 or -1,blocks={},screens={},decks={},
        [0]=box(0,0,w-0.64,d-0.71)}
    form.decks[1] = deck(0,d/2-0.07,w-0.98,b.variant==2 and 0.68 or 2.45)
    variants[form.name](form,form.side,w,d,d/2,b.palette)
    b.form = form
    return form
end

return Form
