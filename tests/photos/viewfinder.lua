-- Paint the marker before the shutter, then cover the entire window with a different HUD colour.
window.open(560, 420, "Sucher", true)
assert(not window.visible())
window.limit(0)
local camera, copy = overlay.Photo.new(), overlay.Photo.new()
local function colours(data, top, bottom)
    assert(#data == 12800)
    local function sample(row)
        local offset = (row * 40 + 20) * 8 + 1
        return data:byte(offset) + 256 * data:byte(offset + 1)
    end
    assert(sample(8) == top and sample(32) == bottom, "Wrong colour, orientation or stale viewfinder")
end
for i = 1, 8 do
    if i == 5 then window.resize(980, 620) end
    window.begin()
    local w, h = window.size()
    local odd = i % 2 == 1
    overlay.clear(odd and 0xff0000 or 0x0000ff)
    overlay.rect(0, h/2, w, h/2, 0, 0x00ff00)
    assert(not camera:frame(0) and not camera:frame(4))
    assert(camera:frame(odd and 1 or 2))
    overlay.rect(0, 0, w, h, 0, 0xff00ff)
    local bytes = camera:capture()
    colours(bytes, odd and 0xf800 or 0x001f, 0x07e0)
    local photo = overlay.Photo.new(bytes)
    assert(not photo:frame(1) and photo:capture() == "")
    overlay.push(w/2-h/4, h/4, 0.5)
    photo:draw(0, 0, h)
    overlay.pop()
    assert(copy:frame(2))
    colours(copy:capture(), odd and 0xf800 or 0x001f, 0x07e0)
    window.finish()
end
print("PASS viewfinder | hidden, square, HUD-free, scaled, resized, consecutive frames")
