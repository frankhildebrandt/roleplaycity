-- Shapes that the boxes of a frame cannot give.
local Form = {}

function Form.quad(k,a,b,c,d,color)
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    k:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],color)
end

-- A plate whose outline is given as rows from the back to the front: z, left edge, right edge. Rise lifts its right side.
function Form.plate(k,rows,low,high,color,rise)
    local base = rows[1][2]
    local function at(x,y,z) return {x,y+(rise or 0)*(x-base),z} end
    for i=1,#rows-1 do
        local p,q = rows[i],rows[i+1]
        Form.quad(k,at(q[2],high,q[1]),at(q[3],high,q[1]),at(p[3],high,p[1]),at(p[2],high,p[1]),color)
        Form.quad(k,at(p[2],low,p[1]),at(p[3],low,p[1]),at(q[3],low,q[1]),at(q[2],low,q[1]),color)
        Form.quad(k,at(q[3],low,q[1]),at(p[3],low,p[1]),at(p[3],high,p[1]),at(q[3],high,q[1]),color)
        Form.quad(k,at(p[2],low,p[1]),at(q[2],low,q[1]),at(q[2],high,q[1]),at(p[2],high,p[1]),color)
    end
    local p,q = rows[1],rows[#rows]
    Form.quad(k,at(q[2],low,q[1]),at(q[3],low,q[1]),at(q[3],high,q[1]),at(q[2],high,q[1]),color)
    Form.quad(k,at(p[3],low,p[1]),at(p[2],low,p[1]),at(p[2],high,p[1]),at(p[3],high,p[1]),color)
end

-- A sloping slab across the frame: its front edge and its back edge, each as z and y.
function Form.slope(k,half,z1,y1,z2,y2,thick,color)
    Form.quad(k,{-half,y1,z1},{half,y1,z1},{half,y2,z2},{-half,y2,z2},color)
    Form.quad(k,{half,y1-thick,z1},{-half,y1-thick,z1},{-half,y2-thick,z2},{half,y2-thick,z2},color)
    Form.quad(k,{-half,y1-thick,z1},{half,y1-thick,z1},{half,y1,z1},{-half,y1,z1},color)
    Form.quad(k,{half,y2-thick,z2},{-half,y2-thick,z2},{-half,y2,z2},{half,y2,z2},color)
    for side=-1,1,2 do
        local x = side*half
        local a,b,c,d = {x,y1-thick,z1},{x,y2-thick,z2},{x,y2,z2},{x,y1,z1}
        if side>0 then Form.quad(k,a,b,c,d,color) else Form.quad(k,d,c,b,a,color) end
    end
end

return Form
