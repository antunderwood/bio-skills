"""Run the taster as a scripted user: type the commands in order and answer the skills' questions.

Tests what `claude plugin eval` cannot: /bio-setup itself, and the questions the skills ask
(how many, in how many rounds, repeats, and whether the recommended answer comes first).

    uv run --with claude-agent-sdk python evals/sdk/run_taster.py [--model claude-opus-5-5] [--keep]

Writes a report to stdout and exits non-zero if any outcome check fails. The agent runs with your
own permissions in a temporary folder; pushes and network commands are refused.
"""
import argparse
import asyncio
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from claude_agent_sdk import AssistantMessage, ClaudeAgentOptions, ClaudeSDKClient, ResultMessage, TextBlock
from claude_agent_sdk.types import HookMatcher, PermissionResultAllow, PermissionResultDeny

REPO = Path(__file__).resolve().parents[2]
TASTER = REPO / "examples" / "taster"

# What the scripted user types, in order. Light path for a small fix: scope -> tickets -> implement.
TURNS = [
    "/bio-skills:bio-setup",
    "/bio-skills:bio-scope count_peaks.py reports 2 peaks for GENE_A but expected_counts.tsv says 3. "
    "Fix it without changing anything else.",
    "/bio-skills:bio-tickets",
    "/bio-skills:bio-implement the first open ticket",
]

# Scripted answers: (pattern in the question text, preferred option labels in order).
# ponytail: keyword matching is brittle; every miss falls back to the option marked (Recommended), else the first, and is reported.
ANSWERS = [
    (r"language|engine", ["python"]),  # before "project type": a follow-up about language mentions both
    (r"project type|kind of project|what .* build", ["other", "python"]),
    (r"data policy|restricted|open", ["open"]),
    (r"controlled|human|patient|access agreement", ["no", "none"]),
    (r"reference|assembly|genome|annotation", ["none", "no reference"]),
    (r"data type|assay", ["other", "none"]),
    (r"contig", ["skip", "none", "chr"]),
    (r"review", ["none", "no reviewer"]),
    (r"tracker|issues|where .* tickets", ["files", "local"]),
    (r"label", ["skip", "no"]),
    (r"execut|where .* run|container", ["local", "none"]),
    (r"gitignore", ["yes", "add"]),
    (r"light|full", ["light"]),
    (r"workflow|classif|kind of work", ["maintenance"]),
    (r"commit|author", ["eval"]),
    (r"proceed|confirm|correct|look right|shared understanding|approve", ["yes", "confirm", "approve", "looks right"]),
]

asked = []      # (round number, question text, first option label, chosen label, matched?)
rounds = 0


def pick(question):
    text = question["question"].lower()
    labels = [o["label"] for o in question["options"]]
    for pattern, prefs in ANSWERS:
        if re.search(pattern, text):
            for pref in prefs:
                for label in labels:
                    if pref in label.lower():
                        return label, True
    recommended = [l for l in labels if "recommended" in l.lower()]
    return (recommended or labels)[0], False


async def can_use_tool(tool_name, input_data, context):
    global rounds
    if tool_name == "AskUserQuestion":
        rounds += 1
        answers = {}
        for q in input_data.get("questions", []):
            label, matched = pick(q)
            answers[q["question"]] = label
            asked.append((rounds, q["question"], q["options"][0]["label"], label, matched))
        return PermissionResultAllow(updated_input={"questions": input_data.get("questions", []), "answers": answers})
    if tool_name == "Bash" and re.search(r"\bgit push\b|\bgh \b|\bcurl\b|\bwget\b", input_data.get("command", "")):
        return PermissionResultDeny(message="The scripted user does not allow pushes or network commands.")
    return PermissionResultAllow(updated_input=input_data)


async def keep_stream_open(input_data, tool_use_id, context):
    # The SDK docs require a PreToolUse hook so can_use_tool keeps working in streaming mode.
    return {"continue_": True}


async def run(workspace, model):
    options = ClaudeAgentOptions(
        cwd=str(workspace),
        plugins=[{"type": "local", "path": str(REPO)}],
        setting_sources=[],  # ignore the user's own settings, skills and CLAUDE.md
        can_use_tool=can_use_tool,
        hooks={"PreToolUse": [HookMatcher(matcher=None, hooks=[keep_stream_open])]},
        max_turns=80,
        model=model,
    )
    cost, last_text = 0.0, ""
    async with ClaudeSDKClient(options=options) as client:
        for turn in TURNS:
            print(f"\n>>> {turn}", flush=True)
            await client.query(turn)
            async for message in client.receive_response():
                if isinstance(message, AssistantMessage):
                    for block in message.content:
                        if isinstance(block, TextBlock):
                            last_text = block.text
                if isinstance(message, ResultMessage):
                    cost = message.total_cost_usd or cost  # cumulative across turns
            print(f"    last reply: {last_text[:300]}", flush=True)
    return cost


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

    cost = asyncio.run(run(workspace, args.model))

    print("\n== Questions")
    seen = {}
    for rnd, text, first, chosen, matched in asked:
        seen[text.lower()] = seen.get(text.lower(), 0) + 1
        tag = "" if matched else "  [FALLBACK: no scripted answer, took the recommended (or first) option]"
        print(f"  round {rnd}: {text}\n    -> {chosen}{tag}")
    repeats = [t for t, n in seen.items() if n > 1]
    not_first = [t for _, t, first, _, _ in asked if "recommended" not in first.lower()]
    print(f"\n  {len(asked)} questions in {rounds} rounds; {len(repeats)} asked more than once; "
          f"{len(not_first)} without '(Recommended)' on the first option; "
          f"{sum(1 for a in asked if not a[4])} fallbacks")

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
