"""Write docs/figures/skill-flow-light.svg and skill-flow-dark.svg (same drawing, two themes).

Run: python docs/figures/make_flow.py
"""
from pathlib import Path

THEMES = {
    "light": dict(text="#1f2328", muted="#59636e", line="#8c959f", card="#ffffff", band="#f6f8fa",
                  border="#d0d7de", gate="#ddf4ff", build="#0072B2", analyse="#C26A00", figure="#008060"),
    "dark": dict(text="#e6edf3", muted="#9198a1", line="#6e7681", card="#161b22", band="#0d1117",
                 border="#30363d", gate="#0c2d4a", build="#56B4E9", analyse="#E69F00", figure="#3ECFA0"),
}
W, H = 1200, 600
MONO = "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
SANS = "-apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"


def node(x, y, label, c, colour, w=160, h=44):
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="22" fill="{c["card"]}" stroke="{colour}" stroke-width="2"/>'
            f'<text x="{x + w / 2}" y="{y + h / 2 + 5}" text-anchor="middle" font-family="{MONO}" font-size="15" '
            f'font-weight="600" fill="{c["text"]}">{label}</text>')


def arrow(x1, y1, x2, y2, c, dashed=False, colour=None):
    dash = ' stroke-dasharray="5 5"' if dashed else ""
    return (f'<path d="M{x1},{y1} C{(x1 + x2) / 2},{y1} {(x1 + x2) / 2},{y2} {x2},{y2}" fill="none" '
            f'stroke="{colour or c["line"]}" stroke-width="2"{dash} marker-end="url(#a)"/>')


def lane(y, title, sub, colour, c):
    return (f'<rect x="400" y="{y}" width="410" height="112" rx="16" fill="{c["band"]}" stroke="{c["border"]}"/>'
            f'<rect x="400" y="{y + 14}" width="4" height="84" rx="2" fill="{colour}"/>'
            f'<text x="420" y="{y + 26}" font-family="{SANS}" font-size="14" font-weight="700" fill="{colour}">{title}</text>'
            f'<text x="420" y="{y + 44}" font-family="{SANS}" font-size="12" fill="{c["muted"]}">{sub}</text>')


def chip(x, y, label, c):
    w = 8 * len(label) + 24
    return (f'<rect x="{x}" y="{y}" width="{w}" height="28" rx="14" fill="none" stroke="{c["border"]}" stroke-width="1.5"/>'
            f'<text x="{x + w / 2}" y="{y + 19}" text-anchor="middle" font-family="{MONO}" font-size="13" '
            f'fill="{c["muted"]}">{label}</text>'), w


def draw(c):
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" role="img" '
           f'aria-label="Skill flow: /bio-setup, then /bio-scope, then one of three routes that end in tested, reviewed code or a checked figure">',
           f'<defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
           f'<path d="M0,0 L10,5 L0,10 z" fill="{c["line"]}"/></marker></defs>',
           f'<text x="40" y="48" font-family="{SANS}" font-size="24" font-weight="700" fill="{c["text"]}">'
           f'Every piece of work ends in tested, reviewed code or a checked figure</text>',
           f'<text x="40" y="74" font-family="{SANS}" font-size="14" fill="{c["muted"]}">'
           f'You type the commands (pills); /bio-scope picks the route; each command suggests the next but never runs it.</text>']
    # lanes
    out += [lane(100, "Build or change code", "package, Rust tool, pipeline, maintenance, web app", c["build"], c),
            lane(232, "Answer a question or reproduce a paper", "analysis, reproduction", c["analyse"], c),
            lane(364, "Make a figure", "from a claim, often a key result of /bio-explore", c["figure"], c)]
    # entry
    out += [node(40, 254, "/bio-setup", c, c["line"], w=150), node(220, 254, "/bio-scope", c, c["text"], w=150),
            f'<text x="115" y="318" text-anchor="middle" font-family="{SANS}" font-size="12" fill="{c["muted"]}">once per repo</text>',
            f'<text x="295" y="318" text-anchor="middle" font-family="{SANS}" font-size="12" fill="{c["muted"]}">interview, light or full</text>',
            arrow(190, 276, 218, 276, c),
            arrow(370, 276, 418, 174, c), arrow(370, 276, 418, 306, c), arrow(370, 276, 418, 438, c)]
    # lane nodes
    out += [node(420, 152, "/bio-spec", c, c["build"]), node(630, 152, "/bio-tickets", c, c["build"]),
            arrow(580, 174, 628, 174, c),
            node(420, 284, "/bio-explore", c, c["analyse"]), node(630, 284, "/bio-formalise", c, c["analyse"]),
            arrow(580, 306, 628, 306, c),
            node(420, 416, "/bio-figure", c, c["figure"]),
            f'<rect x="630" y="416" width="160" height="44" rx="10" fill="none" stroke="{c["figure"]}" stroke-width="1.5" stroke-dasharray="4 3"/>'
            f'<text x="710" y="443" text-anchor="middle" font-family="{SANS}" font-size="13" fill="{c["text"]}">PDF + source data</text>',
            arrow(580, 438, 628, 438, c)]
    # quality gate
    out += [f'<rect x="850" y="120" width="300" height="236" rx="18" fill="{c["gate"]}" stroke="{c["build"]}" stroke-width="2"/>',
            f'<text x="870" y="150" font-family="{SANS}" font-size="12" font-weight="700" letter-spacing="1" fill="{c["build"]}">QUALITY GATE</text>',
            node(870, 164, "/bio-implement", c, c["build"], w=260),
            f'<text x="870" y="240" font-family="{SANS}" font-size="13" fill="{c["text"]}">1. Failing test, make it pass, tidy</text>',
            f'<text x="870" y="266" font-family="{SANS}" font-size="13" fill="{c["text"]}">2. Expected values from an independent check</text>',
            f'<text x="870" y="292" font-family="{SANS}" font-size="13" fill="{c["text"]}">3. Review: engineering, spec, science</text>',
            f'<text x="870" y="330" font-family="{SANS}" font-size="12" fill="{c["muted"]}">/bio-formalise runs the same gate itself</text>',
            arrow(790, 174, 868, 186, c, colour=c["build"]), arrow(790, 306, 868, 206, c, colour=c["analyse"])]
    # applied throughout
    out += [f'<text x="40" y="520" font-family="{SANS}" font-size="13" font-weight="700" fill="{c["text"]}">Applied by the agent throughout (you never type these)</text>']
    x = 40
    for label in ["bio-data-policy", "bio-inspect-data", "bio-conventions", "bio-test-files",
                  "bio-diagnose", "bio-repro", "bio-module-design", "stack skill"]:
        s, w = chip(x, 536, label, c)
        out.append(s)
        x += w + 10
    out.append("</svg>")
    return "\n".join(out)


here = Path(__file__).parent
for name, theme in THEMES.items():
    (here / f"skill-flow-{name}.svg").write_text(draw(theme) + "\n")
