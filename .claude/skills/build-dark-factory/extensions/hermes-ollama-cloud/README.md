# Hermes + Ollama Cloud dark factory extension

This extension adapts `build-dark-factory` for a factory whose unattended coding loop is
hosted by Hermes Agent and backed by Ollama Cloud models.

It is deliberately an extension, not a replacement for the core skill. Copy files from
this folder into the target product repo only when the user has chosen Hermes as the
factory host. Leave the base `build-dark-factory` skill and runner templates unchanged.

## Architecture

```text
GitHub issue / label
  -> factory/orchestrator.sh
  -> Hermes Agent terminal backend
  -> target repo worktree
  -> Ollama Cloud model endpoint
  -> validation harness
  -> PR / gate / merge / deploy
```

Hermes owns the agent runtime, skills, memory, terminal backend, gateway, and working
directory. Ollama Cloud owns inference, normally reached through the local Ollama daemon's
OpenAI-compatible `/v1` endpoint after `ollama signin`. GitHub remains the factory state
machine when the GitHub backend is selected.

## When to use this extension

Use this extension when:

- the factory must be reachable through Hermes Agent, Hermes Desktop, or a Hermes gateway;
- the model should run through Ollama Cloud instead of a local GPU;
- the target repo already follows, or will follow, the `build-dark-factory` five-component
  construction order.

Do not use it to skip the normal dark-factory prerequisites. A PRD, validation harness,
protected paths, stop button, deployment path, and manual level-0 lap are still required.

## Files

- `runbook.md` - operator path from empty host to first watched lap.
- `templates/hermes/config.yaml` - minimal Hermes profile config for a persistent factory host.
- `templates/hermes/.hermes.md` - project context file that tells Hermes how to load the
  factory.
- `templates/factory/HERMES_FACTORY.md` - factory operating note to copy beside
  `FACTORY.md` in the target repo.
- `templates/factory/config.hermes.example.sh` - environment overlay for `factory/config.sh`.

## Host model

Treat Hermes as a long-running operator process:

1. Install and authenticate Hermes on a machine that stays on.
2. Configure Hermes with a persistent terminal backend and `terminal.cwd` set to the target
   repo or parent workspace.
3. Configure Ollama Cloud as the model provider.
4. Copy the base runner template into the target repo.
5. Copy this extension's factory templates into the target repo.
6. Run the factory manually through Hermes before enabling any trigger.

The trigger still belongs last. A Hermes gateway makes the factory reachable; it does not
make it safe to run unattended.

## Source notes

Hermes can be configured with custom OpenAI-compatible endpoints and persistent terminal
backends. Ollama Cloud can be accessed through the Ollama local server after sign-in. The
direct Ollama Cloud API uses Ollama's `/api` surface; use it with Hermes only when the
installed Hermes version has a matching provider or you run an OpenAI-compatible bridge.
