# Hermes factory host

This file records the Hermes-specific hosting layer for the factory. It supplements
`FACTORY.md`; it does not replace it.

## Host

- Hermes profile: `<profile-name-or-path>`
- Hermes home: `<HERMES_HOME or ~/.hermes>`
- Terminal backend: `<local | docker | ssh | modal | daytona | vercel_sandbox | singularity>`
- Working directory: `<absolute path from terminal.cwd>`
- Gateway: `<none | Telegram | Discord | Slack | WhatsApp | Signal | Email>`
- Stop button: `<local kill file and remote label>`

## Model routing

- Primary provider: Ollama Cloud through Hermes `custom` provider.
- Primary model: `<model>`
- Planning model: `<model>`
- Implementation model: `<model>`
- Validation/review model: `<model>`
- Required context length: `<tokens>`

Keep API keys in the Hermes host environment or secret store. Do not put them in this
repo, `.factory/`, issue bodies, PR bodies, or logs.

## Trigger

The scheduler is armed only after watched manual laps.

| Level | Trigger location | Last watched lap |
|---|---|---|
| 1 | `<manual invocation / cron / systemd / gateway automation>` | `<YYYY-MM-DD>` |
| 2 | `<manual invocation / cron / systemd / gateway automation>` | `<YYYY-MM-DD>` |
| 3 | `<manual invocation / cron / systemd / gateway automation>` | `<YYYY-MM-DD>` |

## Required host checks

Run before any workflow that can commit:

```bash
gh auth status
hermes model
git check-ignore -v .env secrets.json credentials.json
bash factory/orchestrator.sh --dry-run
```

For direct Ollama Cloud access, also check:

```bash
test -n "$OLLAMA_API_KEY"
```

For local-daemon Ollama Cloud access, also check:

```bash
ollama list
curl -fsS http://127.0.0.1:11434/v1/models >/dev/null
```

## Incident notes

Append host-specific incidents here only when they change the Hermes/Ollama operating
procedure. Product and factory-rule incidents belong in `FACTORY.md`.
