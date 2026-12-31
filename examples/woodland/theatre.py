"""Farnbogen. A covered timber stage with a tied-back velvet curtain and an open crossover."""

from dataclasses import replace
from functools import cache
from math import cos, pi, sin

import greenware as gw
import numpy as np
from PIL import ImageDraw

from examples.gaengeviertel.surfaces import grain, tile
from examples.inselleben.finishes import wood
from examples.restaurant.model import take_face
from examples.woodland.boards import board_field, siding, wall
from examples.woodland.coating import BRASS, coat, planar
from examples.woodland.materials import (
    CEDAR, CREAM, GOLD, IRON, OAK, TEAL, beam, panel, placard, printwork,
)

WINE, RED = "#882034", "#B32739"


def arch(m):
    """Segment the barrel roof more coarsely at distance while keeping the open proscenium."""
    n = (16, 10, 6)[m.lod]
    curve = [(7.82*cos(i*pi/n), 4.77+2.86*sin(i*pi/n)) for i in range(n+1)]
    for a, b in zip(curve, curve[1:]):
        beam(m, TEAL, a, b, 3.63, 8.44, .236, .145)
        beam(m, CEDAR, a, b, -.611, .282, .394)
        if m.near:
            beam(m, GOLD, a, b, -.764, .057, .104)
            beam(m, OAK, a, b, 7.72, .284, .373)
            if m.fine:
                m.disc(CREAM, (a[0], -.809, a[1]), .086, .071, "+y", 10)
    m.solid("canopy", (0, 3.63, 5.364), (15.56, 8.44, .34))
    m.box(CEDAR, (0, .13, 5.394), (15.039, .272, .364))
    if m.near:
        for x in (-5.965, 0, 5.965):
            m.box(CEDAR, (x, -.242, 5.548), (.119, .761, .154))
        for i in range(1, n, 2):
            x, z = curve[i]
            m.box(OAK, (x, 3.63, z-.168), (.162, 8.401, .157))
        for x in (-5.89, -2.99, 0, 2.99, 5.89):
            h = 2.86*(1-(x/7.82)**2)**.5-.742
            m.box(OAK, (x, .12, 5.421+h/2), (.159, .215, h))
    placard(m, (0, -.827, 6.257), (5.412, .174, 1.218),
            printwork("Farnbogen", "W A L D T H E A T E R", TEAL, CREAM, style="italic"), BRASS)
    for x in (-2.32, 2.32):
        m.box(OAK, (x, -.309, 6.427), (.112, .951, .091))
        if m.near:
            m.disc(GOLD, (x, -.936, 6.26), .166, .068, "+y", 7)


def swag(m, centre, width):
    """Pleated scallops are double-sided so the cast can also see them from backstage."""
    n = (28, 12, 6)[m.lod]
    points, faces, hem = [], [], []
    for i in range(n+1):
        a = i/n
        x, y = centre + width*(a-.5), -.256 + (i%2)*.097
        z = 4.955-.812*sin(pi*a)
        points.extend([(x, y, z), (x, y, 5.496)])
        hem.append((x, y-.048, z))
        if i:
            j = i*2
            faces.extend(((j-2, j, j+1), (j-2, j+1, j-1)))
    m.put(RED, gw.mesh(points, faces, two_sided=True, crease_deg=28))
    if m.near:
        m.rail(GOLD, hem, .038, sides=6)
        if m.fine:
            m.disc(BRASS, (centre, -.251, 3.989), .045, .289, sides=7)
            m.oval(GOLD, (centre, -.251, 3.847), (.09, .09, .13), sides=7)


@cache
def backdrop():
    """Pin 187 mm boards to the five rails with paired, recessed nail heads."""
    boards = siding(np.random.default_rng(820), (320, 960), [115, 73, 48], 10, 74)
    return coat(tile(boards).convert("RGB"), .74, depth=.85)


@cache
def stage_boards():
    """Follow the players from both wing entrances to centre stage and the microphone."""
    rng = np.random.default_rng(411)
    deck = board_field(rng, (912, 464), 16, [155, 98, 56]).swapaxes(0, 1)
    x, y = np.meshgrid(np.linspace(-7.464, 7.464, 912), np.linspace(7.595, -.039, 464))
    route = np.exp(-((y-1.96-.075*x*x)/.84)**2)
    centre = np.exp(-(x/1.57)**2-((y-2)/1.24)**2)
    mic = np.exp(-((x-2.95)/.64)**2-((y-1.63)/.54)**2)
    scuff = .19*grain(rng, x.shape, 8) + .09*grain(rng, x.shape, 2)
    wear = np.clip((.57*route+.75*centre+.82*mic)*(1+scuff), 0, 1)
    deck += wear[..., None]*[49, 48, 41]
    image = tile(deck).convert("RGB")
    draw = ImageDraw.Draw(image, "RGBA")
    for x, y in rng.integers((10, 10), (902, 454), size=(420, 2)):
        if wear[y, x] > .4:
            angle = int(rng.integers(360))
            draw.arc((x-7, y-6, x+7, y+6), angle, angle+72, (71, 37, 24, 93))
    for y in range(0, 464, 16):
        for x in range(int(rng.integers(40, 260)), 900, 272):
            draw.line((x, y+1, x, y+15), "#68432D")
            for dx in (-3, 3):
                for dy in (4, 12):
                    draw.point((x+dx, y+dy), "#50372A")
    return coat(image, .71-.29*wear, depth=.62)


def stage(m):
    """Keep the velvet pleats sharp at the hem where the near curtain doubles back."""
    floor = m.box(CEDAR, (0, 3.778, .012), (14.928, 7.634, .024))
    m.top(floor, stage_boards())
    wall(m, backdrop(), (0, 7.486, 2.47), (14.98, .211, 4.94))
    for side in (-1, 1):
        x = side*7.236
        for y in (.16, 4.91, 7.294):
            panel(m, OAK, (x, y, 2.536), (.412, .411, 5.072))
            if m.near:
                for z in (.235, 4.553):
                    m.box(TEAL, (x, y, z), (.538, .537, .288))
        wall(m, backdrop(), (x, 2.547, 2.397), (.248, 4.458, 4.794), (14.98, 4.94), side*4.494)
        m.box(TEAL, (x, 3.68, 4.924), (.513, 8.38, .346))
        m.solid(f"wing_{'r' if side > 0 else 'l'}", (side*6.166, .614, 2.51), (1.847, .811, 5.022))
        with m.frame((side*6.21, .528, 0)):
            m.drape(WINE, [(.037, 1.039, .482), (.46, .971, .44), (1.987, .614, .31, side*.266),
                           (2.095, .579, .301, side*.26), (3.381, .934, .44),
                           (5.403, 1.409, .489, -side*.31)], 28, pleats=.19)
            if m.fine:
                paint, cloth = m.parts.pop()
                m.put(paint, gw.mesh(cloth.positions, cloth.indices, uv0=cloth.uv0, crease_deg=65))
            if m.near:
                m.drape(GOLD, [(1.908, .664, .355, side*.26), (2.13, .664, .365, side*.26)], 18)
    arch(m)
    for x in (-4.238, 0, 4.238):
        swag(m, x, 4.242)


@cache
def seat_oak():
    """Run the rubbed finish over the front arris and onto the seat at each guest's position."""
    rng = np.random.default_rng(92)
    oak = np.asarray(wood("#AD6C3D", 4).resize((320, 96)), float)
    v, u = np.indices(oak.shape[:2])
    x, depth = 1.948*(u/319-.5), .603*v/95-.082
    guests = np.exp(-((abs(x)-.485)/.266)**4)
    lip = np.exp(-(depth/.039)**2)
    seat = np.exp(-((depth-.2375)/.172)**2)
    chips = grain(rng, x.shape, 4)
    wear = (lip*(.37+.65*guests)+.49*seat*guests) * (1+.14*chips)
    oak += wear[..., None]*[66, 75, 58]
    oak -= (abs(abs(depth-.2605)-.088) < .005)[..., None]*[49, 36, 25]
    return coat(tile(oak).convert("RGB"), .68-.39*np.clip(wear, 0, 1), depth=.27)


@cache
def back_oak():
    """Darken the wood compressed by the four brass fixings and bleach the exposed upper edge."""
    oak = np.asarray(wood(OAK, 2).resize((384, 96)), float)
    z, x = np.indices(oak.shape[:2])
    x, z = 1.948*(x/383-.5), .4325+.5*z/95
    bolt = np.hypot(abs(x)-.738, abs(z-.7625)-.0895)
    rain = grain(np.random.default_rng(413), x.shape, 4)
    oak += ((22+5*rain)*np.exp((z-.9325)/.027))[..., None]
    oak -= (np.exp(-(bolt/.045)**2)*(59+11*rain))[..., None]
    oak[bolt < .018] = [202, 145, 49]
    oak[abs(z-.7625) < .009] *= .44
    return coat(tile(oak).convert("RGB"), .64, depth=.32)


@cache
def end_grain():
    """Expose the growth rings cut through the ends of the slats."""
    rng = np.random.default_rng(676)
    z, y = np.indices((112, 112))
    radius = np.hypot(y-36, z+28)+1.4*grain(rng, y.shape, 8)
    shade = 9*np.sin(1.9*radius)+5*grain(rng, y.shape, 4)+rng.normal(0, 3, y.shape)
    return coat(tile([137, 83, 47]+shade[..., None]).convert("RGB"), .76, depth=.38)


def cap_pair(m, board, axis, image, uv):
    """Keep the texture changes off the bevel between adjacent flat faces."""
    for sign in (-1, 1):
        face = take_face(board, axis, sign)
        m.parts.append((image, replace(board, indices=face, uv0=uv.copy())))


def cut_ends(m, board, centre):
    """Project both end faces in YZ at 200 texels per metre, leaving the worn bevel intact."""
    uv = .5+(board.positions[:, 1:]-centre)/.56
    cap_pair(m, board, 0, end_grain(), uv)


def seat_boards(m):
    """Keep the rubbed bevel and the fastener marks aligned as seat and back slats merge on LOD2."""
    boards = [(-.215, .169), (-.039, .169), (.137, .169)] if m.near else [(-.039, .521)]
    for centre, depth in boards:
        board = m.box(seat_oak(), (0, centre, .437), (1.948, depth, .082), .009)
        edge = centre-depth/2
        u, v = planar(board, (0, edge, .478), (0, 1, 2)).T
        board.uv0 = np.column_stack((u/1.948+.5, (edge+v+.3815)/.603))
        cut_ends(m, board, (centre, .437))
    backs = [(.673, .161), (.852, .161)] if m.near else [(.679, .493)]
    for centre, height in backs:
        board = m.box(back_oak(), (0, .218, centre), (1.948, .077, height), .009)
        bottom = centre-height/2
        u, v = planar(board, (0, .1795, bottom), (0, 2, 1)).T
        board.uv0 = np.column_stack((u/1.948+.5, (bottom+v-.4325)/.5))
        x, y, _ = board.positions.T
        cap_pair(m, board, 2, back_oak(), np.column_stack((x/1.948+.5, (y-.163)/.5)))
        cut_ends(m, board, (.218, centre))


def bench(m):
    """Two places on a short tangent. The feet extend into the slope below the aisle."""
    m.solid("seats", (0, 0, .42), (1.939, .612, .84))
    for x in (-.738, .738):
        m.box(TEAL, (x, 0, .149), (.151, .457, .56))
        if m.near:
            m.box(TEAL, (x, .26, .602), (.113, .11, .691), turn=(-7, 0, 0))
            if m.fine:
                for z in (.673, .852):
                    m.disc(GOLD, (x, .171, z), .021, .034, "+y", 8)
    seat_boards(m)
    if m.fine:
        m.box(TEAL, (0, -.061, .197), (1.417, .091, .124))


def footlight(m):
    m.solid("foot", (0, 0, .183), (.512, .502, .366))
    m.box(IRON, (0, 0, .051), (.496, .487, .102), .018)
    m.box(TEAL, (0, 0, .196), (.472, .387, .224), .018)
    for x in (-.106, .106):
        m.disc(CREAM, (x, -.203, .199), .082, .049, "+y", 12)
        if m.near:
            m.disc(CREAM, (x, 0, .312), .084, .031, sides=12)
    if m.fine:
        for x in (-.178, .178):
            m.disc(GOLD, (x, 0, .326), .014, .03, sides=7)


models = {"wald_buehne": stage, "wald_rangbank": bench, "wald_rampe": footlight}
