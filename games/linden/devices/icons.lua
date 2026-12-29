local Icons = {}
local circle, line, rect, arc, tri = overlay.circle, overlay.line, overlay.rect, overlay.arc, overlay.triangle
local shapes = {}

function shapes.contacts(c)
    circle(0, -6, 5.7, c)
    arc(0, 10, 10, 10, 180, 360, c)
    rect(-10, 9, 20, 3, 1.5, c)
end

function shapes.messages(c)
    rect(-13, -10, 26, 19, 8, c)
    tri(-8, 5, 2, 6, -9, 13, c)
end

function shapes.business(c)
    rect(-6, -13, 12, 3, 1, c)
    for x = -6, 3, 9 do rect(x, -12, 3, 6, 1, c) end
    rect(-14, -8, 28, 8, 2, c)
    rect(-14, 2, 28, 10, 2, c)
    rect(-2, -2, 4, 6, 1, c)
end

function shapes.photos(c)
    rect(-6, -13, 12, 5, 2, c)
    for _, x in ipairs({-14, 11}) do rect(x, -9, 3, 20, 1.5, c) end
    for _, y in ipairs({-9, 8}) do rect(-13, y, 26, 3, 1.5, c) end
    arc(0, 1, 5.5, 2.5, 0, 360, c)
end

function shapes.housing(c)
    line(-13, -1, 0, -12, 3.2, c)
    line(0, -12, 13, -1, 3.2, c)
    rect(-9.5, -1.5, 6.5, 13.5, 1, c)
    rect(3, -1.5, 6.5, 13.5, 1, c)
    rect(-9.5, -1.5, 19, 5, 1, c)
    tri(-8, -1, 0, -8, 8, -1, c)
end

function shapes.groups(c)
    for x = -6, 6, 12 do
        circle(x, -6, 4.7, c)
        arc(x, 8, 7.5, 6, 180, 360, c)
        rect(x-7.5, 7, 15, 3, 1.5, c)
    end
end

function shapes.more(c)
    for x = -10, 10, 10 do circle(x, 0, 3, c) end
end

function shapes.map(c)
    for i = 0, 2 do
        local x, y = -13 + i * 9, i % 2 == 0 and -8 or -12
        local top = i % 2 == 0 and -12 or -8
        tri(x, y, x + 7, top, x, y + 20, c)
        tri(x, y + 20, x + 7, top, x + 7, top + 20, c)
    end
end

function shapes.audio(c)
    for i, size in ipairs({4, 8, 13, 6, 10, 4}) do
        rect(i * 5 - 19, -size, 3, size * 2, 1.5, c)
    end
end

function shapes.help(c)
    arc(0, -5, 7.6, 3.8, 192, 446, c)
    rect(-1.9, 0, 3.8, 5.9, 1.9, c)
    circle(0, 10.5, 2.3, c)
end

function shapes.editor(c)
    arc(0, 0, 15, 2, 0, 360, c)
    arc(0, -1, 8, 2.5, 20, 160, c)
    for x = -5, 5, 10 do circle(x, -4, 1.7, c) end
end

function shapes.pin(c)
    arc(0, -4, 10, 5.5, 0, 360, c)
    tri(-8.1, 2, 8.1, 2, 0, 14, c)
end

function shapes.send(c)
    tri(-12, -12, 14, 0, -8, -2, c)
    tri(-12, 12, 14, 0, -8, 2, c)
end

function shapes.back(c)
    line(5, -11, -6, 0, 3.2, c)
    line(-6, 0, 5, 11, 3.2, c)
    circle(-6, 0, 1.6, c)
end

function shapes.close(c)
    line(-8, -8, 8, 8, 2.6, c)
    line(8, -8, -8, 8, 2.6, c)
end

function shapes.call(c)
    arc(10, -10, 22, 5.8, 87, 181, c)
    line(-12, -9, -6, -4, 7, c)
    line(9, 12, 4, 6, 7, c)
    circle(-10, -10, 4.1, c)
    circle(10, 10, 4.1, c)
end

function shapes.hang(c)
    arc(0, 15, 21, 6, 226, 314, c)
    for x = -11, 11, 22 do rect(x - 5, -3, 10, 9, 3, c) end
end

function shapes.mic(c)
    rect(-4.6, -13, 9.2, 16, 5, c)
    arc(0, -1, 10, 2.6, 0, 180, c)
    rect(-1.5, 8, 3, 5, 1, c)
end

local function tile(c)
    for x = -12, 2, 14 do
        for y = -12, 2, 14 do rect(x, y, 10, 10, 3, c) end
    end
end

function Icons.draw(name, x, y, size, color)
    overlay.push(x, y, size / 32)
    local draw = shapes[name] or tile
    draw(color)
    overlay.pop()
end

function Icons.round(ui, id, icon, x, y, r, color, ink)
    local hover = ui:area(id, x - r - 2, y - r - 2, r * 2 + 4, r * 2 + 4)
    circle(x, y, r, color)
    if hover then circle(x, y, r, 0x22ffffff) end
    Icons.draw(icon, x, y, r * 1.14, ink or 0xffffff)
end

function Icons.badge(ui, count, x, y)
    if count <= 0 then return end
    circle(x, y, 11.5, 0xe55043)
    ui:text(count > 99 and "99+" or tostring(count), x, y, 15, 0xffffff, 18, "center", "bold")
end

return Icons
