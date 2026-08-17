# Runbook: host a dark factory in Hermes Agent with Ollama Cloud

This runbook assumes the target product repo already has, or is receiving, the normal
`build-dark-factory` files:

- `MISSION.md`
- `FACTORY_RULES.md`
- agent conventions file (`.hermes.md`, `AGENTS.md`, or `CLAUDE.md`)
- `factory/`
- validation harness
- deployment path

## 1. Prepare the host

Use a machine that stays on. For unattended work, prefer a remote Linux host or a Docker
backend on a stable workstation over a laptop that sleeps.

Install Hermes:

```bash
curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
```

Install Ollama if you want Hermes to reach Ollama Cloud through the local Ollama daemon:

```bash
ollama signin
ollama pull gpt-oss:120b-cloud
```

For direct Ollama Cloud API access, create an Ollama API key and keep it outside the repo.
Use this path only if your Hermes install supports Ollama's direct API or you provide an
OpenAI-compatible bridge:

```bash
export OLLAMA_API_KEY=...
```

## 2. Configure Hermes

Start with the template:

```bash
mkdir -p ~/.hermes
cp .claude/skills/build-dark-factory/extensions/hermes-ollama-cloud/templates/hermes/config.yaml ~/.hermes/config.yaml
```

Edit these values:

- `terminal.cwd`: absolute path to the target repo or workspace.
- `terminal.backend`: `local`, `docker`, or `ssh`; choose the place where factory commands
  should execute.
- `model.default`: the Ollama Cloud model.
- `model.base_url`: `http://127.0.0.1:11434/v1` when using the local Ollama daemon. For
  direct Ollama Cloud, point Hermes at a verified OpenAI-compatible provider or bridge.
- `model.api_key`: leave empty for local Ollama daemon; otherwise use an environment
  reference or Hermes-supported secret mechanism rather than committing a key.

Run Hermes setup once to verify the endpoint:

```bash
hermes model
```

## 3. Add Hermes project context to the target repo

Copy the project context template into the target product repo:

```bash
cp .claude/skills/build-dark-factory/extensions/hermes-ollama-cloud/templates/hermes/.hermes.md <target-repo>/.hermes.md
```

Then edit it so it points at the target repo's real commands and validation harness.
Hermes gives `.hermes.md` priority over `AGENTS.md` and `CLAUDE.md`, so do not duplicate
large rule files. Link to them and keep one source of truth.

## 4. Add the Hermes factory operating note

Copy the optional operating note beside the base factory governance files:

```bash
cp .claude/skills/build-dark-factory/extensions/hermes-ollama-cloud/templates/factory/HERMES_FACTORY.md <target-repo>/HERMES_FACTORY.md
cp .claude/skills/build-dark-factory/extensions/hermes-ollama-cloud/templates/factory/config.hermes.example.sh <target-repo>/factory/config.hermes.example.sh
```

Merge the values from `config.hermes.example.sh` into `factory/config.sh` only after the
base runner exists.

## 5. Prove a manual lap through Hermes

From the target repo:

```bash
hermes chat
```

Ask Hermes to run the factory at level 0:

```text
Read .hermes.md, FACTORY.md, FACTORY_RULES.md, and factory/config.sh.
Run: python factory/state.py next
Then run one explicit factory workflow for the next eligible target.
Do not raise FACTORY_AUTONOMY.
```

The lap is not proven until the validation harness has produced its required marker and
the PR path has been exercised without the scheduler.

## 6. Arm the trigger last

Only after a watched level-0 lap:

```bash
FACTORY_AUTONOMY=1 bash factory/orchestrator.sh
```

Use one invocation first. Put the trigger in cron, systemd, Task Scheduler, or Hermes
gateway automation only after levels 1 and 2 have each completed a watched lap.

## 7. Failure rules

- If Hermes cannot read the stop state, stop.
- If `OLLAMA_API_KEY` is missing for direct cloud access, stop.
- If model context is below the minimum the Hermes install accepts, stop.
- If the validator returns no positive marker, stop.
- If a run produces no PR, no commit, and no state transition, treat it as failed even
  when the agent process exits 0.
