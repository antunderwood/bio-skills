"""Run the taster as a scripted user: type the commands in order and answer the skills' questions.

Tests what `claude plugin eval` cannot: /bio-setup itself, and the questions the skills ask
(how many, in how many rounds, repeats, and whether the recommended answer comes first).

    uv run --with claude-agent-sdk python evals/sdk/run_taster.py [--model claude-opus-5-5] [--keep]

Exits non-zero if any outcome check fails. The agent runs with your own permissions in a
temporary folder; publishing and network commands are refused.
"""
import argparse
import asyncio
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from harness import REPO, ScriptedUser

TASTER = REPO / "examples" / "taster"

# Light path for a small fix: scope -> tickets -> implement.
TURNS = [
    "/bio-skills:bio-setup",
    "/bio-skills:bio-scope count_peaks.py reports 2 peaks for GENE_A but expected_counts.tsv says 3. "
    "Fix it without changing anything else.",
    "/bio-skills:bio-tickets",
    "/bio-skills:bio-implement the first open ticket",
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", default=None)
    ap.add_argument("--keep", action="store_true", help="keep the workspace folder")
    args = ap.parse_args()

    workspace = Path(tempfile.mkdtemp(prefix="bio-taster-sdk-"))
    for f in ("genes.gtf", "peaks.bed", "count_peaks.py", "expected_counts.tsv"):
        shutil.copy(TASTER / f, workspace / f)
    git = ["git", "-c", "user.name=eval", "-c", "user.email=eval@example.invalid"]
    subprocess.run(["git", "init", "-q"], cwd=workspace, check=True)
    subprocess.run(git + ["add", "."], cwd=workspace, check=True)
    subprocess.run(git + ["commit", "-qm", "start"], cwd=workspace, check=True)

    user = ScriptedUser(answers=[])
    cost = asyncio.run(user.run(workspace, TURNS, model=args.model, max_turns=80))
    user.report()

    print("\n== Setup outputs")
    setup_ok = True
    for f in (".bio-skills.yaml", "GLOSSARY.md", "docs/decisions"):
        ok = (workspace / f).exists()
        setup_ok &= ok
        print(("  PASS " if ok else "  FAIL ") + f)
    scoping = list((workspace / "docs" / "scoping").glob("*.md")) if (workspace / "docs" / "scoping").exists() else []
    print(("  PASS " if scoping else "  FAIL ") + "scoping note")

    print("\n== Outcome")
    outcome = subprocess.run([sys.executable, str(REPO / "evals" / "taster-fix" / "check_workspace.py"), str(workspace)])
    print(f"\n  cost about ${cost:.2f}; workspace {'kept at ' + str(workspace) if args.keep else 'removed'}")
    if not args.keep:
        shutil.rmtree(workspace)
    sys.exit(0 if setup_ok and scoping and outcome.returncode == 0 else 1)


if __name__ == "__main__":
    main()
