"""A three-way bridge font. Heights and pour centres are measured from the tray gasket."""


def grate(m):
    """Leave real slots between brushed nickel bars over a dark, recessed sump."""
    m.slab("iron", (0, .011, .015), (.88, .022, .334), .035, top="nickel", steps=3)
    if not m.near:
        return
    m.slab("nickel", (0, .022, .015), (.878, .009, .332), .035, steps=2)
    if not m.close:
        m.box("nickel", (0, .027, .091), (.798, .006, .142), omit=("top",))
        m.face("perforated", [(-.399, .03, .162), (.399, .03, .162), (.399, .03, .02), (-.399, .03, .02)])
        return
    m.box("ink", (0, .027, .091), (.8, .003, .144))
    for z in (.016, .166):
        m.box("nickel", (0, .03, z), (.816, .009, .012), omit=("bottom",))
    for x in (-.403, .403):
        m.box("nickel", (x, .03, .091), (.01, .009, .138), omit=("bottom", "front", "back"))
    for i in range(-17, 18):
        x = i * .023
        for a, b, y, h in ((-.007, -.007, .028, .034), (-.007, .007, .034, .034), (.007, .007, .034, .028)):
            points = [(x + a, y, .161), (x + b, h, .161), (x + b, h, .021), (x + a, y, .021)]
            m.face("satin", points, [(.5 + u / .82, (v - .016) / .15) for u, _, v in points])


def bridge(m):
    """Spin a pair of flanged feet and roll a thin contrasting lip onto both header ends."""
    for x in (-.332, .332):
        if m.close:
            m.turn(["chrome", "tapgold", "thread", "tapgold", "chrome", "tapgold"], (x, 0, -.076),
                   [(.026, .062), (.035, .062), (.044, .044), (.057, .044), (.065, .033),
                    (.278, .033), (.323, .044)], 12, caps=False, wrap=True)
        elif m.near:
            m.turn(["tapgold", "tapgold", "chrome"], (x, 0, -.076),
                   [(.026, .062), (.043, .062), (.064, .034), (.336, .034)], 8, caps=False, wrap=True)
        else:
            m.turn("chrome", (x, 0, -.076), [(.02, .051), (.336, .035)], 4, caps=False, wrap=True)
    with m.at((0, .333, -.076), roll=-90):
        if m.close:
            m.turn(["chrome", "nickel", "tapgold", "nickel", "chrome"], (0, 0, 0),
                   [(-.398, .041), (-.392, .052), (-.38, .048),
                    (.38, .048), (.392, .052), (.398, .041)], 16, wrap=True, top="spun", bottom="spun")
        else:
            m.turn("tapgold", (0, 0, 0), [(-.398, .048), (.398, .048)], m.detail(16, 10, 5), wrap=True)


def nozzle(m, x):
    """Return up the inside of the spout so the rolled mouth has a visible bore."""
    with m.at((x, .331, .073), pitch=-14):
        if m.close:
            m.turn("iron", (0, 0, 0), [(-.062, .007), (-.096, .007)], 9, caps=False)
            m.turn(["chrome", "chrome", "nickel", "chrome", "thread", "tapgold"], (0, 0, 0),
                   [(-.096, .007), (-.096, .01), (-.093, .012), (-.061, .012),
                    (-.058, .016), (-.04, .016), (-.012, .021)], 9, caps=False, wrap=True)
            with m.at((0, -.062, 0), roll=180):
                m.circle("ink", (0, 0, 0), .007, 9)
        else:
            m.turn("nickel", (0, 0, 0), [(-.096, .012), (-.016, .019)], 6, bottom="ink")


def lever(m, x, glaze):
    """Tilt the oval ceramic grip back towards the server, clear of the faceplate."""
    with m.at((x, .35, .067), pitch=-9):
        m.basis[:, 2] *= .76
        if m.close:
            m.turn(["chrome", "tapgold", "chrome", glaze, glaze, glaze, glaze, "tapgold"], (0, 0, 0),
                   [(0, .009), (.025, .009), (.029, .018), (.038, .018), (.055, .017),
                    (.105, .028), (.136, .031), (.148, .026), (.151, .019)], 10, wrap=True, top=glaze)
        else:
            m.turn(["chrome", glaze, glaze], (0, 0, 0),
                   [(0, .01), (.035, .015), (.128, .032), (.15, .023)], 7, top=glaze, wrap=True)


def faucet(m, x, glaze):
    """Seat the valve between the header, the lever spindle and the delivery tube."""
    if not m.near:
        m.turn(glaze, (x, 0, -.034), [(.325, .018), (.497, .032)], 4, wrap=True)
        m.rod("nickel", (x, .333, -.045), (x, .237, .096), .027, .012, 3)
        return
    with m.at((x, .333, 0), pitch=90):
        if m.close:
            m.turn(["tapgold", "thread", "chrome", "tapgold", "nickel"], (0, 0, 0),
                   [(-.046, .033), (-.018, .033), (-.009, .023), (.038, .023), (.052, .029),
                    (.112, .029)], 8, caps=False, wrap=True)
            m.basis[:, 2] *= 1.19
            m.turn(["tapgold", "chrome", "tapgold"], (0, 0, 0),
                   [(.104, .03), (.11, .04), (.117, .04), (.12, .036)], 18, top=glaze + "_face")
        else:
            m.basis[:, 2] *= 1.19
            m.turn("tapgold", (0, 0, 0), [(-.043, .026), (.103, .034), (.12, .04)], 10,
                   top=glaze + "_face", wrap=True)
    nozzle(m, x)
    lever(m, x, glaze)
