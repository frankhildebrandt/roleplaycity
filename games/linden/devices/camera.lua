-- The camera is the photo mode of the game. It needs both hands and a free view, so the phone gives way to it.
return {
    title = "Nash Lens", kind = "Kamera", icon = "camera", color = 0x263e40, ink = 0xd6c6ab,
    launch = function(_, hud)
        hud:dismiss()
        hud.dispatch("photo")
    end,
}
