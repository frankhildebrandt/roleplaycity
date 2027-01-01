local Panel = require("games.linden.ui.panel")
local Layout = {}

local function rect(x,y,w,h)
    return {x=x, y=y, w=w, h=h, cx=x+w/2, cy=y+h/2}
end

local function fit(w, h, top)
    local wide = math.min(w, h*16/9)
    return rect((w-wide)/2, (top or 0)+(h-wide*9/16)/2, wide, wide*9/16)
end

-- Keep the camera frame separate from the controls, including on 16:10 laptops.
function Layout.new()
    local w,h = window.size()
    local compact = w < 850 or h < 570
    local pad, size, gap = compact and 10 or 22, compact and 32 or 40, compact and 6 or 10
    local footer = h-pad-size
    local mid = w/2
    local width = math.min(w - pad*2, 720)
    local x = mid - width/2
    local top = pad + size + gap
    local l = {w=w, h=h, small=compact, pad=pad, gap=gap, frame=fit(w,h),
               close=rect(w-pad-74,pad,74,size), last=rect(w-pad-74-gap-119,pad,119,size),
               title=rect(pad,pad,compact and 126 or 167,size),
               finder=rect(x,footer-14,width,size+24),
               review=fit(w-2*pad, footer-top-2*gap-size, top),
               redo=rect(x,footer,compact and 126 or 162,size),
               share=rect(mid+width/2-(compact and 160 or 216),footer,compact and 160 or 216,size),
               back=rect(mid+width/2-(compact and 126 or 162),footer,compact and 126 or 162,size),
               save=rect(x+(compact and 132 or 176),footer,compact and width-298 or 314,size),
               post=rect(x,footer,compact and 205 or 250,size)}
    l.review.x, l.review.cx = l.review.x+pad, mid
    local span = (width/2-2*gap-41)
    local start = x+gap
    for i=1,3 do l[i] = rect(start+(i-1)*span/3,footer-2,span/3,size) end
    l.shutter = rect(mid-30,l.finder.cy-30,60,60)
    l.ultra = rect(mid+41+gap,footer-2,span*0.49,size)
    l.hide = rect(l.ultra.x+l.ultra.w,footer-2,span*0.51,size)
    local left = l.title.x+l.title.w+gap
    local available = l.last.x-left-gap
    local half = math.min(compact and 94 or 123,(available-gap)/2)
    l.factor = rect(left,pad,half,size)
    l.reset = rect(left+half+gap,pad,half,size)
    local room = available-2*half-2*gap
    if room >= 226 then
        l.lens = rect(l.reset.x+half+gap,pad,math.min(370,room),size)
    else
        l.lens = rect(mid-125,top,250,27)
    end
    return l
end

function Layout.click(mode, x, y)
    local l = Layout.new()
    local actions = mode=="finder" and {1,2,3,"shutter","ultra","hide","last","close","factor","reset"}
                 or mode=="confirm" and {"back","post","close"}
                 or {"redo","save","share","close"}
    for _, action in ipairs(actions) do if Panel.hit(l[action],x,y) then return action end end
end

return Layout
