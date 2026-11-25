"""Shared scripted-user harness: type Bio Skills commands in order and answer the skills' questions.

Used by run_taster.py and run_try_it.py. Needs the claude-agent-sdk package
(`uv run --with claude-agent-sdk ...`).
"""
import re
from pathlib import Path

from claude_agent_sdk import AssistantMessage, ClaudeAgentOptions, ClaudeSDKClient, ResultMessage, TextBlock
from claude_agent_sdk.types import HookMatcher, PermissionResultAllow, PermissionResultDeny

REPO = Path(__file__).resolve().parents[2]

# Scripted answers: (pattern in the question text, preferred option labels in order). First match wins.
# ponytail: keyword matching is brittle; a miss takes the option marked (Recommended), else the first, and is reported.
BASE_ANSWERS = [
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

# Never allowed, whatever the scenario: anything that publishes or writes to a remote.
FORBIDDEN = r"\bgit push\b|\bgh (pr|issue|release|repo) (create|comment|edit|close|delete|merge)\b|\bnpm publish\b|\bdocker push\b"
NO_NETWORK = r"\bcurl\b|\bwget\b|\bgh \b"
FINISH = "Continue: wait for any work still running (for example the reviewers), act on what it finds, and finish this step."
WAITING = r"running in parallel|in the background|I'll wait|I will wait|waiting for|no results yet"


class ScriptedUser:
    def __init__(self, answers, allow_network=False):
        self.answers = answers + BASE_ANSWERS
        self.allow_network = allow_network
        self.asked = []  # (round, question, first option label, chosen label, matched?)
        self.rounds = 0

    def pick(self, question):
        text = question["question"].lower()
        labels = [o["label"] for o in question["options"]]
        for pattern, prefs in self.answers:
            if re.search(pattern, text):
                for pref in prefs:
                    for label in labels:
                        if pref in label.lower():
                            return label, True
        recommended = [l for l in labels if "recommended" in l.lower()]
        return (recommended or labels)[0], False

    async def can_use_tool(self, tool_name, input_data, context):
        if tool_name == "AskUserQuestion":
            self.rounds += 1
            answers = {}
            for q in input_data.get("questions", []):
                label, matched = self.pick(q)
                answers[q["question"]] = label
                self.asked.append((self.rounds, q["question"], q["options"][0]["label"], label, matched))
            return PermissionResultAllow(updated_input={"questions": input_data.get("questions", []), "answers": answers})
        command = input_data.get("command", "") if tool_name == "Bash" else ""
        if re.search(FORBIDDEN, command) or (not self.allow_network and re.search(NO_NETWORK, command)):
            return PermissionResultDeny(message="The scripted user does not allow this command (publishing, or network in this scenario).")
        return PermissionResultAllow(updated_input=input_data)

    async def run(self, workspace, turns, model=None, budget_usd=None, max_turns=120):
        async def keep_stream_open(input_data, tool_use_id, context):
            # The SDK docs require a PreToolUse hook so can_use_tool keeps working in streaming mode.
            return {"continue_": True}

        options = ClaudeAgentOptions(
            cwd=str(workspace),
            plugins=[{"type": "local", "path": str(REPO)}],
            setting_sources=[],  # ignore the user's own settings, skills and CLAUDE.md
            can_use_tool=self.can_use_tool,
            hooks={"PreToolUse": [HookMatcher(matcher=None, hooks=[keep_stream_open])]},
            max_turns=max_turns,
            max_budget_usd=budget_usd,
            model=model,
        )
        cost, last_text = 0.0, ""
        self.usage_limited = False
        # After the last command, nudge up to twice so background work (such as bio-review's reviewers) finishes.
        turns = list(turns) + [FINISH] * 2
        async with ClaudeSDKClient(options=options) as client:
            for i, turn in enumerate(turns):
                if turn == FINISH and not re.search(WAITING, last_text, flags=re.I):
                    break
                print(f"\n>>> {turn}", flush=True)
                await client.query(turn)
                async for message in client.receive_response():
                    if isinstance(message, AssistantMessage):
                        for block in message.content:
                            if isinstance(block, TextBlock):
                                last_text = block.text
                    if isinstance(message, ResultMessage):
                        cost = message.total_cost_usd or cost  # cumulative across turns
                        if message.subtype != "success":
                            print(f"    stopped: {message.subtype}", flush=True)
                print(f"    last reply: {last_text[:400]}", flush=True)
                if re.search(r"hit your .*limit", last_text):
                    self.usage_limited = True
                    print("    usage limit reached: stopping this run", flush=True)
                    break
        return cost

    def report(self):
        print("\n== Questions")
        seen = {}
        for rnd, text, first, chosen, matched in self.asked:
            seen[text.lower()] = seen.get(text.lower(), 0) + 1
            tag = "" if matched else "  [FALLBACK: took the recommended (or first) option]"
            print(f"  round {rnd}: {text}\n    -> {chosen}{tag}")
        repeats = sum(1 for n in seen.values() if n > 1)
        not_first = sum(1 for a in self.asked if "recommended" not in a[2].lower())
        print(f"\n  {len(self.asked)} questions in {self.rounds} rounds; {repeats} asked more than once; "
              f"{not_first} without '(Recommended)' on the first option; "
              f"{sum(1 for a in self.asked if not a[4])} fallbacks")
