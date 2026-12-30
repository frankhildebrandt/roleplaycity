"""Give shorts their volume: hanging woven legs, folds, puffed cloth, gathers and a shaped front."""

import numpy as np

from complexion import fade
from corvane.shorts_cloth import smooth_max


def hang(flare=0, *, start=-15, folds=0, depth=0, fullness=6):
    """Let each leg fall straight from the fullest line of the hip. Flare widens it per 100 mm of length."""
    def shape(cloth):
        if folds:
            cloth.refine(560 / folds / 5, lambda c: start - 70 - c.y, upright=0.22)
        across, depth_ = cloth.axis()
        side, front, rear = cloth.thigh
        outer = 1000 * cloth.v["outer"]
        right, back = abs(outer[:, 0]) - across, outer[:, 2] - depth_
        radius, angle = np.hypot(right, back), np.arctan2(right, -back)
        low = np.maximum(0, start - 60 - cloth.y)
        wide, deep = side / 2 + fullness, (rear - front) / 2 + fullness
        tube = 1 / np.hypot(np.sin(angle) / wide, np.cos(angle) / deep) + flare * low / 100
        tube += depth * np.cos(folds * angle) * fade(0, 150, low)
        share = fade(start, start - 95, cloth.y)
        grown = radius + share * (smooth_max(radius + 3, tube) - radius)
        aside = across + right * grown / radius
        clear = 1.2 + 5 * fade(-110, -190, cloth.y)
        between = share * fade(-85, -120, cloth.y)
        aside += between * (np.maximum(aside, clear) - aside)
        cloth.v["outer"][:, 0] = 0.001 * np.where(cloth.x < 0, -aside, aside)
        cloth.v["outer"][:, 2] = 0.001 * (depth_ + back * grown / radius)
    return shape


def flare(start, width, *, folds=0, depth=0):
    """Widen a fitted leg evenly from the given height down to its hem."""
    def shape(cloth):
        across, depth_ = cloth.axis()
        outer = 1000 * cloth.v["outer"]
        right, back = abs(outer[:, 0]) - across, outer[:, 2] - depth_
        angle, radius = np.arctan2(right, -back), np.hypot(right, back)
        drop = np.clip((start - cloth.leg) / 300, 0, None)
        more = width * drop**1.2 + depth * np.cos(folds * angle) * fade(0, 0.8, drop)
        aside = np.maximum(across + right * (1 + more / radius), 3 * (drop > 0))
        cloth.v["outer"][:, 0] = 0.001 * np.where(cloth.x < 0, -aside, aside)
        cloth.v["outer"][:, 2] = 0.001 * (depth_ + back * (1 + more / radius))
    return shape


def puff(amount, *, folds=16, depth=4, cuff=14, reach=80, top=30, over=0):
    """Blow the leg up between waist and cuff and gather it into both. Over lets it sag across the cuff."""
    def shape(cloth):
        cloth.refine(520 / folds / 2.8, lambda c: 150 - c.v["hem"], upright=0.28)
        hem = cloth.v["hem"] - cuff
        inner = fade(6, 50, cloth.ax)
        share = fade(0, reach, hem) * fade(top, top - 110, cloth.y)
        gathers = depth * np.cos(np.radians(folds * cloth.turn)) * fade(150, 20, hem) * fade(0, 14, hem)
        cloth.raise_by((amount * share + gathers) * inner)
        sag = over * fade(0, 22, hem) * fade(95, 26, hem)
        cloth.v["outer"][:, 1] -= 0.001 * sag * inner
    return shape


def ruche(width=46, *, folds=52, depth=1.7, gap=0):
    """Gather the cloth into the waistband. Folds counts the ripples around the whole waist."""
    def shape(cloth):
        def near(c):
            return width - abs(c.v["rise"] - c.v["band"] - gap - width / 2) * 2
        cloth.refine(900 / folds / 2.6, near, upright=0.25)
        below = cloth.v["rise"] - cloth.v["band"] - gap
        wave = 1 + np.cos(np.radians(folds * cloth.girth))
        cloth.raise_by(depth * wave * fade(0, 6, below) * fade(width, 10, below))
    return shape


def pouch(cloth):
    """Shape the front panel a little rounder. The rig decides how much."""
    room = 7 if cloth.block.model.gender == "male" else 1.5
    height = np.where(cloth.y > -45, (cloth.y + 45) / 62, (cloth.y + 45) / 40)
    cloth.raise_by(room * np.exp(-(cloth.ax / 40)**2 - height**2) * (1 - cloth.back))


def crumple(field, along, *, reach=34, pitch=13, depth=2.4, within=None):
    """Gather the cloth on both sides of a seam, with folds that run away from it."""
    def shape(cloth):
        def near(c):
            inside = 1 if within is None else within(c)
            return np.minimum(reach + 4 - abs(field(c)), 400 * inside)
        cloth.refine(pitch / 2.6, near)
        share = fade(reach, 2, abs(field(cloth))) * (1 if within is None else np.clip(within(cloth), 0, 1))
        cloth.raise_by(depth * (1 + np.cos(2 * np.pi * along(cloth) / pitch)) * share)
    return shape
