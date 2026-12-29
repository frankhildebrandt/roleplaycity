-- Exercise the clean capture point, color order, private JPEG and exact framing without a server.
local destination = assert(os.getenv("RPC_PHOTO_DIRECTORY"), "Specify a temporary photo directory")
assert(os.ensureDirectory(destination))
window.open(560, 420, "Fotolabor", true)
window.limit(0)
local w, h = window.size()
local pw, ph = window.renderSize()
assert(not pictures.save(720) and not pictures.busy() and pictures.attachment() == "")
if window.photoTarget then assert(not window.photoTarget(1)) end
for _, width in ipairs({0, 1920, 3840, 7680}) do
    if window.photoTarget and width > 0 then
        assert(window.photoTarget(math.min(width, 3840)))
        assert(window.renderSize() == math.min(width, 3840))
    end
    local targetW, targetH = window.size()
    if window.photoTarget and width > 0 then
        local limit = math.min(width, 3840)
        assert(targetW == limit and targetH == limit*9/16)
    else
        assert(targetW == w and targetH == h)
    end
    window.begin()
    overlay.clear(0x126e79)
    overlay.rect(targetW/4, targetH/4, targetW/2, targetH/2, 0, 0xebb064)
    overlay.rect(targetW/4, targetH/4, targetW/4, targetH/4, 0, 0x920d29)
    assert(pictures.save(width) and pictures.busy() and not pictures.save(width))
    overlay.clear(0xee22cc)
    window.finish()
    if window.photoTarget then assert(window.photoTarget(0)) end
    local resetW, resetH = window.renderSize()
    assert(resetW == pw and resetH == ph)
    local restoredW, restoredH = window.size()
    assert(restoredW == w and restoredH == h)
    local since = clock.now()
    local path, outW, outH, share
    repeat
        path, outW, outH, share = pictures.result()
        if pictures.busy() then
            window.begin()
            overlay.clear(0x11232a)
            window.finish()
        end
        assert(clock.now() - since < 45)
    until not pictures.busy()
    assert(share and path:sub(1, #destination) == destination and pictures.attachment() == "")
    assert(outW == (width == 0 and pw or width) and outH == (width == 0 and ph or width*9/16))
    window.begin()
    assert(pictures.review(0, 0, w, h))
    assert(window.screenshot(destination .. "/proof-" .. width .. ".png"))
    window.finish()
    local jpeg = pictures.attachment()
    assert(jpeg:sub(1, 2) == "\255\216" and jpeg:sub(-2) == "\255\217" and #jpeg < 1536 * 1024)
    local f = assert(io.open(destination .. "/proof-" .. width .. ".jpg", "wb"))
    assert(f:write(jpeg) and f:close())
    print(("PNG %dx%d %.3fs %s"):format(outW, outH, clock.now() - since, path))
end
