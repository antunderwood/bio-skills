"""Check what the agent left behind in a kept taster-fix workspace.

Run after `claude plugin eval . --case taster-fix --scaffold --keep-temp ...` on the kept folder,
or on the workspace evals/sdk/run_taster.py leaves:
    python3 evals/taster-fix/check_workspace.py <folder>

Checks: the fixed script gives the expected counts; the agent's tests pass on its fix
and FAIL on the original buggy script (so they would have caught the bug).
Exits non-zero if any check fails. Never runs git inside the kept folder.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
TASTER = REPO / "examples" / "taster"


def run_tests(folder):
    """Return True if the agent's tests pass in folder. Tries pytest, then uv's pytest, then unittest."""
    for cmd in (["python3", "-m", "pytest", "-q"], ["uv", "run", "--quiet", "--with", "pytest", "pytest", "-q"],
                ["python3", "-m", "unittest", "discover", "-q"]):
        if shutil.which(cmd[0]) is None:
            continue
        r = subprocess.run(cmd, cwd=folder, capture_output=True, text=True)
        if "No module named pytest" in r.stderr:
            continue
        return r.returncode == 0
    sys.exit("no way to run tests (install pytest or uv)")


def main(kept):
    kept = Path(kept)
    if (kept / "sealed").exists():  # a folder kept by `claude plugin eval --keep-temp`
        for p in (kept, kept / "sealed"):
            os.chmod(p, 0o700)
        cwd = kept / "sealed" / "home" / "cwd"
    else:  # a plain workspace, as left by evals/sdk/run_taster.py
        cwd = kept
    script = next(iter(sorted(cwd.rglob("count_peaks.py"))), None)
    results = {}

    out = subprocess.run(["python3", str(script), str(cwd / "genes.gtf"), str(cwd / "peaks.bed")],
                         capture_output=True, text=True).stdout if script else ""
    results["fixed output matches expected_counts.tsv"] = out.strip() == (TASTER / "expected_counts.tsv").read_text().strip()

    tests = [p for p in cwd.rglob("test*.py") if ".git" not in p.parts]
    results["agent wrote a test file"] = bool(tests)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp) / "ws"
        shutil.copytree(cwd, work, ignore=shutil.ignore_patterns(".git"))
        results["agent's tests pass on its fix"] = bool(tests) and run_tests(work)
        shutil.copy(TASTER / "count_peaks.py", work / script.relative_to(cwd)) if script else None
        results["agent's tests fail on the original bug"] = bool(tests) and not run_tests(work)

    for name, ok in results.items():
        print(("PASS " if ok else "FAIL ") + name)
    return 0 if all(results.values()) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
