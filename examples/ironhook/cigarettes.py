"""Coin-operated pull-knob cabinet. The pivot sits at the centre of its plinth."""

from random import Random

from PIL import Image, ImageDraw

from examples.glow import screen
from examples.ironhook.fixtures import BLACK, BRASS, STEEL
from examples.ironhook.prints import DISPLAY, PAPER, SERIF, stock, type_at

WINE, TRIM, RECESS = "#752F2E", "#BEAEA0", "#141818"


def fascia():
    image = Image.new("RGB", (768, 384), "#221F1D")
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 768, 121), WINE)
    type_at(d, (384, 67), "CIGARETTES", 96, PAPER, DISPLAY)
    for x in (20, 574):
        for i in range(3):
            inset = abs(i - 1) * 22
            d.rectangle((x+inset, 47+i*13, x+174-inset, 52+i*13), "#D7AE72")
    d.rectangle((0, 121, 768, 128), TRIM)
    labels = [("SLATE", "#34576A"), ("RUBY", "#A42D27"), ("MIST", "#337666"),
              ("CROWN", "#956426"), ("CUT", "#313644"), ("SPINDLE", "#753C30")]
    for i, (name, colour) in enumerate(labels):
        x = i * 128 + 64
        d.rectangle((x-47, 150, x+47, 305), "#E5D6B2")
        d.rectangle((x-47, 150, x+47, 174), colour)
        d.polygon([(x-47, 178), (x, 205), (x+47, 178), (x+47, 214), (x, 241), (x-47, 214)], colour)
        d.ellipse((x-10, 206, x+10, 226), "#D9A650", outline=PAPER, width=2)
        type_at(d, (x, 262), name, 16, colour, SERIF)
        d.rectangle((x-43, 281, x+43, 300), colour)
        d.rectangle((x-48, 320, x+48, 363), "#DBCFAC")
        type_at(d, (x, 343), f"0{i+1}", 30, BLACK, DISPLAY)
    return stock(image)


def panel():
    """Scuffed enamel, stamped instructions and the lower ventilation grille."""
    image = Image.new("RGB", (512, 640), WINE)
    d = ImageDraw.Draw(image)
    rng = Random(82)
    for _ in range(2200):
        x = rng.randint(0, 511)
        y = int(639 * (1-rng.random()**3))
        d.line((x, y, x+rng.randint(1, 7), y+1), rng.choice(("#522925", "#995049", "#73423B")))
    for i in range(7):
        y = 491 + 13*i
        for x in (63, 269):
            d.rectangle((x, y, x+180, y+6), "#4A1F1A")
            d.line((x, y+7, x+180, y+7), "#B26D57", 2)
    type_at(d, (144, 106), "INSERT COINS", 25, PAPER, DISPLAY)
    type_at(d, (144, 137), "PULL KNOB", 25, PAPER, DISPLAY)
    type_at(d, (387, 106), "COIN RETURN", 23, PAPER, DISPLAY)
    d.rectangle((79, 228, 433, 271), "#DFCA9C")
    type_at(d, (256, 251), "SMOKING KILLS", 27, BLACK)
    return stock(image)


def cabinet(m):
    m.box(BLACK, (0, 0, 0.079), (0.778, 0.46, 0.158), 0.016)
    m.box(WINE, (0, 0, 0.926), (0.84, 0.49, 1.592), 0.038)
    m.framed(STEEL, (0, -0.251, 1.442), (0.8, 0.063, 0.418), screen(fascia), (0.756, 0.378), 0.009)
    m.framed(WINE, (0, -0.244, 0.645), (0.798, 0.026, 0.982), panel, (0.76, 0.95))
    m.box(BLACK, (0, -0.278, 1.178), (0.79, 0.082, 0.109), 0.012)
    m.box(STEEL, (0, -0.271, 0.57), (0.634, 0.052, 0.182), 0.011)
    m.box(RECESS, (0, -0.3, 0.57), (0.58, 0.012, 0.136))
    m.box(STEEL, (0, -0.322, 0.49), (0.62, 0.13, 0.035), 0.007)
    if m.near:
        for x in (-0.399, 0.399):
            m.box(STEEL, (x, -0.237, 0.891), (0.023, 0.034, 1.454))
        for h in (0.179, 1.66):
            m.box(TRIM, (0, 0, h), (0.845, 0.494, 0.029), 0.008)
        for i in range(6):
            x = (i-2.5)*0.126
            m.disc(STEEL, (x, -0.347, 1.178), 0.017, 0.065, "+y", 16 if m.fine else 10)
            if m.fine:
                m.lathe(TRIM, (x, -.37, 1.178), [(.03, 0), (.037, .007), (.037, .04),
                                                (.034, .046), (.028, .048)], 20, (90, 0, 0))
                m.disc(BLACK, (x, -0.418, 1.178), 0.028, 0.006, "+y", 20)
            else:
                m.disc(TRIM, (x, -0.394, 1.178), 0.037, 0.047, "+y", 12)
        m.box(STEEL, (0, -0.273, 0.964), (0.126, 0.04, 0.211), 0.008)
        m.box(RECESS, (0, -0.294, 1.017), (0.079, 0.009, 0.012))
        m.box(BLACK, (0, -0.298, 0.916), (0.079, 0.011, 0.065))
        m.disc(BRASS, (0.202, -0.28, 0.894), 0.035, 0.05, "+y", 12)
    if m.fine:
        for x in (-0.292, 0.292):
            m.box(STEEL, (x, -0.332, 0.54), (0.018, 0.098, 0.084))
        m.disc(BRASS, (-0.325, -0.266, 0.911), 0.021, 0.021, "+y", 12)
        m.box(BLACK, (-0.325, -0.278, 0.911), (0.004, 0.007, 0.025))
    m.solid("cabinet", (0, -0.057, 0.861), (0.84, 0.606, 1.722))
