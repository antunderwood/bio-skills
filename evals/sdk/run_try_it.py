"""Run the examples in docs/try-it.md as a scripted user, reading the setup and request from the doc itself.

    uv run --with claude-agent-sdk python evals/sdk/run_try_it.py 1 3 7 [--budget 15] [--keep]

For each example: run the page's common start and the example's first bash block in a fresh temporary
folder, type the commands the page lists (answering questions from a keyword table), then run a short
outcome check. Setup failures are findings about the doc. The agent runs with your own permissions;
publishing commands are refused, network is allowed (the examples need it).
"""
import argparse
import asyncio
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from harness import REPO, ScriptedUser

DOC = REPO / "docs" / "try-it.md"
P = "/bio-skills:"

# The command sequence each example's text tells the reader to follow, after the setup block.
# Outcome checks are shell commands run in the workspace; any non-zero exit is a FAIL.
EXAMPLES = {
    1: dict(turns=["scope", "bio-explore", "bio-figure"], answers=[(r"project type|kind of project", ["analysis"])],
            checks=["test -s analysis/LOG.md", "ls figures/*/*.pdf figures/*/*.svg 2>/dev/null | grep -q ."]),
    2: dict(turns=["scope", "bio-explore"], answers=[(r"project type|kind of project", ["analysis"])],
            checks=["test -s analysis/LOG.md", "grep -qiE 'reproduced|diverged|not reproducible' analysis/LOG.md"]),
    3: dict(setup_first=True, turns=["scope", "bio-spec", "bio-tickets", "bio-implement the first open ticket"],
            answers=[(r"project type|kind of project", ["nextflow"]), (r"container|engine", ["docker"])],
            checks=["timeout 1200 nextflow run . -profile test,docker --outdir results_test"]),
    4: dict(setup_first=True, turns=["scope", "bio-spec", "bio-tickets", "bio-implement the first open ticket"],
            answers=[(r"project type|kind of project", ["python-package", "package"])],
            checks=["uv run --with pytest pytest -q"]),
    5: dict(setup_first=True, turns=["scope", "bio-spec", "bio-tickets", "bio-implement the first open ticket"],
            answers=[(r"project type|kind of project", ["rust"]), (r"reference|assembly|genome", ["none"])],
            checks=["ls -R scripts tests 2>/dev/null | grep -qiE 'samtools|flagstat\\.txt|charact'",  # ticket 1 of a port records samtools' output
                    "test ! -f Cargo.toml || cargo test --quiet"]),
    6: dict(setup_first=True, turns=["scope", "bio-tickets", "bio-implement the open tickets in order until the reported bug is fixed"],
            answers=[(r"project type|kind of project", ["python-package", "package", "other"])], network=False,
            checks="second_bash_block"),  # the maintainers' own regression test for the fix
    7: dict(setup_first=True, turns=["scope", "bio-spec", "bio-tickets", "bio-implement the first open ticket"],
            answers=[(r"project type|kind of project", ["webapp", "web app"]), (r"data.flow|leave|outside|network", ["none", "nothing"]),
                     (r"reference|assembly|genome", ["toy", "none"])],
            checks="second_bash_block"),
}

COMMON = """set -e
git init -q
mkdir -p dl
printf 'dl/\\n.venv/\\n' > .gitignore
"""


def sections(doc):
    """{number: section text} for the '## N. ...' headings."""
    parts = re.split(r"^## (\d+)\. .*$", doc, flags=re.M)
    return {int(parts[i]): parts[i + 1] for i in range(1, len(parts), 2)}


def bash_blocks(text):
    return re.findall(r"```bash\n(.*?)```", text, flags=re.S)


def run_example(n, cfg, args):
    text = sections(DOC.read_text())[n]
    blocks = bash_blocks(text)
    m = re.search(r"^> `/bio-scope` (.+)$", text, flags=re.M)
    request = cfg.get("request") or (m.group(1) if m else "")
    ws = Path(tempfile.mkdtemp(prefix=f"try-it-{n}-"))
    print(f"\n==================== Example {n} in {ws}", flush=True)

    setup = subprocess.run(["bash", "-c", COMMON + blocks[0]], cwd=ws, capture_output=True, text=True,
                           stdin=subprocess.DEVNULL, timeout=1800)
    print(f"== Setup block: exit {setup.returncode}")
    if setup.returncode:
        print("  FAIL setup block (a finding about the doc). Last lines:\n" + "\n".join(
            ("    " + l) for l in (setup.stdout + setup.stderr).strip().splitlines()[-15:]))
        return n, False, 0.0, ws
    if args.setup_only:
        return n, True, 0.0, ws

    turns = ([f"{P}bio-setup"] if cfg.get("setup_first") else []) + [
        f"{P}bio-scope {request}" if t == "scope" else f"{P}{t}" for t in cfg["turns"]]
    user = ScriptedUser(cfg["answers"], allow_network=cfg.get("network", True))
    cost = asyncio.run(user.run(ws, turns, model=args.model, budget_usd=args.budget))
    user.report()
    if user.usage_limited:
        print("  SKIPPED: usage limit reached, rerun later")
        return n, None, cost, ws

    checks = [blocks[1]] if cfg["checks"] == "second_bash_block" else cfg["checks"]
    print("\n== Outcome")
    ok = True
    for c in checks:
        r = subprocess.run(["bash", "-c", "set -e\n" + c], cwd=ws, capture_output=True, text=True, timeout=1800)
        ok &= r.returncode == 0
        print(("  PASS " if r.returncode == 0 else "  FAIL ") + c.strip().splitlines()[0][:100])
        if r.returncode:
            print("\n".join("    " + l for l in (r.stdout + r.stderr).strip().splitlines()[-8:]))
    scoping = (ws / "docs" / "scoping").exists() and any((ws / "docs" / "scoping").glob("*.md"))
    print(("  PASS " if scoping else "  FAIL ") + "scoping note")
    print(f"  cost about ${cost:.2f}")
    return n, ok and scoping, cost, ws


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("examples", nargs="*", type=int, default=sorted(EXAMPLES))
    ap.add_argument("--model", default=None)
    ap.add_argument("--budget", type=float, default=15.0, help="hard spend cap per example, USD")
    ap.add_argument("--keep", action="store_true", help="keep the workspaces")
    ap.add_argument("--setup-only", action="store_true", help="only run the doc's setup blocks (no model cost)")
    args = ap.parse_args()

    results = []
    for n in args.examples:
        try:
            results.append(run_example(n, EXAMPLES[n], args))
        except Exception as e:  # one broken example must not stop the rest
            print(f"  ERROR example {n}: {e!r}", flush=True)
            results.append((n, False, 0.0, None))
    print("\n==================== Summary")
    for n, ok, cost, ws in results:
        print(f"  example {n}: {'SKIPPED' if ok is None else 'PASS' if ok else 'FAIL'}  ${cost:.2f}  {ws if args.keep else ''}")
        if ws and not args.keep:
            shutil.rmtree(ws, ignore_errors=True)
    sys.exit(0 if all(r[1] is not False for r in results) else 1)


if __name__ == "__main__":
    main()
