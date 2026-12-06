#!/usr/bin/env python3
"""AoC 2026 day 6 part 2: visualise the L1 and L-infinity "circles" used to locate a light.

For every anchor light (1, 2, 3 by default) we compute, straight from the wiring graph,
  d1   = BFS distance        (= Manhattan distance |dx|+|dy| on a grid)
  dinf = Chebyshev distance  (= max(|dx|,|dy|)), derived during the same BFS
and then draw, around the anchor's known coordinates,
  * the L1 circle   (a diamond) of radius d1,
  * the Linf circle (an axis-aligned square) of radius dinf.
The target light sits where all of those outlines meet.

Usage:
    python aoc2026_day6_plot.py                       # reads input.txt, writes day6_plot.png
    python aoc2026_day6_plot.py other.txt --target 7 \
        --anchor 1 11 20 --anchor 2 10 22 --anchor 3 12 20   # the puzzle example
    python aoc2026_day6_plot.py --show                # also open an interactive window
"""

import argparse
import re
from collections import deque

import matplotlib

# Defaults from the puzzle text for the real input.
DEFAULT_ANCHORS = {1: (47, 30), 2: (29, 59), 3: (56, 35)}
COLORS = ["#d95f02", "#1b9e77", "#7570b3", "#e7298a", "#66a61e"]


def parse(path):
    """Return an undirected adjacency dict {id: set(neighbour ids)}."""
    adj = {}
    with open(path) as f:
        for line in f:
            nums = [int(n) for n in re.findall(r"\d+", line)]
            if not nums:
                continue
            node, rest = nums[0], nums[1:]
            adj.setdefault(node, set())
            for other in rest:
                adj[node].add(other)
                adj.setdefault(other, set()).add(node)
    return adj


def distances(adj, start):
    """One BFS that yields BFS (L1) and Chebyshev (Linf) distance from start to every node."""
    d1 = {start: 0}
    dinf = {start: 0}
    queue = deque([start])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if v in d1:
                continue
            d1[v] = d1[u] + 1
            # Already-discovered neighbours of v are exactly the ones one BFS layer closer.
            lower = [dinf[w] for w in adj[v] if w in dinf]
            # one closer neighbour -> v lies on the start's row/column -> Linf grows by one;
            # two -> the larger of the two is already the right value.
            dinf[v] = lower[0] + 1 if len(lower) == 1 else max(lower)
            queue.append(v)
    return d1, dinf


def locate(anchor_pos, d1s, dinfs):
    """All integer points matching every anchor's (L1, Linf) distance pair."""
    ids = list(anchor_pos)
    ax, ay = anchor_pos[ids[0]]
    p = dinfs[ids[0]]
    q = d1s[ids[0]] - dinfs[ids[0]]
    cands = {
        (ax + sx * a, ay + sy * b)
        for a, b in ((p, q), (q, p))
        for sx in (-1, 1)
        for sy in (-1, 1)
    }

    def ok(x, y):
        for i in ids:
            cx, cy = anchor_pos[i]
            dx, dy = abs(x - cx), abs(y - cy)
            if dx + dy != d1s[i] or max(dx, dy) != dinfs[i]:
                return False
        return True

    return sorted(c for c in cands if ok(*c))


def main():
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("input", nargs="?", default="input.txt")
    ap.add_argument(
        "--target", type=int, default=2026, help="light to locate (default 2026)"
    )
    ap.add_argument(
        "--anchor",
        nargs=3,
        type=int,
        action="append",
        metavar=("ID", "X", "Y"),
        help="known light position; repeat for each anchor (default: puzzle's 1, 2, 3)",
    )
    ap.add_argument(
        "--out", default="day6_plot.png", help="output image (default day6_plot.png)"
    )
    ap.add_argument(
        "--show", action="store_true", help="open an interactive window as well"
    )
    args = ap.parse_args()

    if not args.show:
        matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import Polygon

    anchors = {i: (x, y) for i, x, y in args.anchor} if args.anchor else DEFAULT_ANCHORS

    adj = parse(args.input)
    missing = [n for n in [args.target, *anchors] if n not in adj]
    if missing:
        raise SystemExit(f"light(s) {missing} not found in {args.input}")

    d1s, dinfs = {}, {}
    for i in anchors:
        d1, dinf = distances(adj, i)
        d1s[i], dinfs[i] = d1[args.target], dinf[args.target]

    solutions = locate(anchors, d1s, dinfs)

    fig, ax = plt.subplots(figsize=(9, 9))
    lim = [10**9, -(10**9), 10**9, -(10**9)]  # xmin xmax ymin ymax

    for k, i in enumerate(anchors):
        (cx, cy), r1, ri = anchors[i], d1s[i], dinfs[i]
        col = COLORS[k % len(COLORS)]
        diamond = [(cx + r1, cy), (cx, cy + r1), (cx - r1, cy), (cx, cy - r1)]
        square = [
            (cx - ri, cy - ri),
            (cx + ri, cy - ri),
            (cx + ri, cy + ri),
            (cx - ri, cy + ri),
        ]
        ax.add_patch(
            Polygon(
                diamond,
                closed=True,
                fill=False,
                ec=col,
                lw=1.8,
                label=f"light {i}: L1 = {r1}",
            )
        )
        ax.add_patch(
            Polygon(
                square,
                closed=True,
                fill=False,
                ec=col,
                lw=1.8,
                ls="--",
                label=f"light {i}: L∞ = {ri}",
            )
        )
        ax.plot(cx, cy, "o", color=col, ms=8)
        ax.annotate(
            f"{i}\n({cx},{cy})",
            (cx, cy),
            textcoords="offset points",
            xytext=(6, 6),
            color=col,
            fontsize=9,
        )
        lim = [
            min(lim[0], cx - max(r1, ri)),
            max(lim[1], cx + max(r1, ri)),
            min(lim[2], cy - max(r1, ri)),
            max(lim[3], cy + max(r1, ri)),
        ]

    for x, y in solutions:
        ax.plot(x, y, "*", color="black", ms=18, zorder=5)
        ax.annotate(
            f"{args.target}: ({x},{y})",
            (x, y),
            textcoords="offset points",
            xytext=(10, -14),
            fontsize=11,
            fontweight="bold",
        )

    pad = 2
    ax.set_xlim(lim[0] - pad, lim[1] + pad)
    ax.set_ylim(lim[2] - pad, lim[3] + pad)
    ax.set_aspect("equal")
    ax.grid(alpha=0.25)
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    status = (
        f"{len(solutions)} solution(s)" if len(solutions) != 1 else "unique solution"
    )
    ax.set_title(
        f"Light {args.target}: L1 diamonds (solid) and L∞ squares (dashed) - {status}"
    )
    ax.legend(loc="upper left", fontsize=8, ncol=2)
    fig.tight_layout()
    fig.savefig(args.out, dpi=150)
    print(f"solutions: {solutions}  -> {args.out}")
    if args.show:
        plt.show()


if __name__ == "__main__":
    main()
