# Evals

Automated checks that the skills behave well on a small task, using `claude plugin eval` (Claude Code 2.1.332 or later). Each run calls the model and costs money: about $0.70 for the taster with and without the plugin.

## taster-fix

The agent fixes the planted off-by-one in [`examples/taster`](../examples/taster), starting from `/bio-skills:bio-scope`. The setup script copies the taster into the agent's empty folder and writes `.bio-skills.yaml`, because an agent cannot start the user-typed `/bio-setup`.

```bash
claude plugin eval . --case taster-fix --trust-plugin --scaffold \
  --allow-tools Bash Edit Write --max-cost-usd 10 --no-publish --keep-temp --json taster.json
python3 evals/taster-fix/check_workspace.py /private/tmp/e-XXXX   # a "kept" folder printed by the run
```

- **Graders** (in `graders/`): `bio-scope` fired, a scoping note and a test file exist, and a judge model confirms the cause is named.
- **`check_workspace.py`**: the fixed script gives `expected_counts.tsv`, and the agent's tests pass on its fix and fail on the original bug. Graders cannot run code, so this runs on the kept folder.
- **With and without:** by default the eval also runs without the plugin and reports the difference. One run per arm is a smoke test, not evidence; use `--runs 5` for that.

## Scripted user (Agent SDK)

`evals/sdk/run_taster.py` plays the user through the real command sequence (`/bio-setup`, `/bio-scope`, `/bio-tickets`, `/bio-implement`) on the taster, answering the skills' questions from a keyword table. It reports every question (how many, rounds, repeats, whether the first option is marked "(Recommended)", and which ones the table could not answer), checks that setup wrote its files, then runs `check_workspace.py`. About $0.45 per run.

```bash
uv run --with claude-agent-sdk python evals/sdk/run_taster.py --keep
```

Its first run found that `/bio-scope` recommended skipping the regression test for a "change nothing else" fix; the skills now forbid that.
