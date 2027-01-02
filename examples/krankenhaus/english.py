"""English prints for the East Cut Medical Center in Klint."""

from prints import chart, keyboard, newspaper, reception, vitals
from signs import MILK, intake

NAME, CORAL = "East Cut Medical Center", "#d95643"
KEYS = ("1234567890-", "QWERTYUIOP[", "ASDFGHJKL;'", "ZXCVBNM,./")


def cross(d, x, y, radius, ink=MILK):
    """The bright cross of the medical center above its coral line."""
    arm, half = radius * .28, radius * .76
    d.rectangle((x - arm, y - radius, x + arm, y + half - arm), ink)
    d.rectangle((x - half - arm / 2, y - arm * 1.5, x + half + arm / 2, y + arm / 2), ink)
    d.rectangle((x - half - arm / 2, y + half, x + half + arm / 2, y + radius), CORAL)


def generate(folder):
    for name, sheet in {
        "vitals": vitals("EAST CUT", "ECG"), "checkin": reception(NAME, "Check-in", cross),
        "admission": intake("Admission", NAME, cross), "progress": chart("Progress", cross),
        "keys": keyboard(KEYS),
        "ledger": newspaper("Ledger", "K L I N T    /    0 7", "Summer at sea", "#462e32"),
    }.items():
        sheet.save(folder / (name + ".png"))
