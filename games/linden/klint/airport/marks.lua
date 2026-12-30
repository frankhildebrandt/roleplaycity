local Marks = {}
local coral, dark, card = 0xff7a5c, 0x182a33, 0xfff4e2

-- A server list replaces the previous one. Without a team role there is no list at all.
function Marks.receive(inbox, data)
    if data == "off" then inbox.marks = nil return end
    if not data:match("^[%d %-]+$") then return end
    inbox.marks = {}
    for id in data:gmatch("%d+") do inbox.marks[tonumber(id)] = true end
end

-- An identity card, struck through.
local function badge(x, y, r)
    overlay.push(x, y, r/16)
    overlay.circle(0, 0, 16, coral)
    overlay.circle(0, 0, 13.4, dark)
    overlay.rect(-8.5, -6, 17, 12, 2, card)
    overlay.circle(-4, -1.6, 2, dark)
    overlay.rect(-7, 1.4, 6, 2.6, 1.3, dark)
    overlay.rect(1, -3, 5.6, 1.7, 0.8, dark)
    overlay.rect(1, 0.6, 5.6, 1.7, 0.8, dark)
    overlay.line(-9.4, 9.4, 9.4, -9.4, 5.2, dark)
    overlay.line(-9.4, 9.4, 9.4, -9.4, 2.6, coral)
    overlay.pop()
end

-- Farthest first, so the nearest badge stays on top in a crowd.
function Marks.draw(view)
    local marks = view.inbox and view.inbox.marks
    if not marks or not next(marks) or not view.renderer or not view.avatars then return end
    local w, h = window.size()
    local list = {}
    for id in pairs(marks) do
        local avatar = view.avatars[id]
        local motion = avatar and avatar.motion
        if motion and not (id == view.me.id and view.camera.first) then
            local x, y, depth = view.renderer:project(motion.x, motion.ground + (motion.eyeY or 1.6) + 0.52, motion.z)
            if depth > 0.3 and x > -20 and y > -20 and x < w+20 and y < h+20 then
                list[#list+1] = {x=x, y=y, depth=depth}
            end
        end
    end
    table.sort(list, function(a,b) return a.depth > b.depth end)
    for _,p in ipairs(list) do badge(p.x, p.y, math.max(8, math.min(17, 0.13*h/p.depth))) end
end

return Marks
