# Optional overlay values for a factory hosted by Hermes Agent.
# Merge these into factory/config.sh after copying templates/runner/factory.

# Keep the agent command explicit so the factory is not coupled to an interactive shell
# alias. Adjust flags for the installed Hermes version.
FACTORY_AGENT_CMD="${FACTORY_AGENT_CMD:-hermes chat}"

# Ollama Cloud through the local Ollama daemon uses the daemon's OpenAI-compatible URL.
# Direct Ollama Cloud API access should go through a Hermes provider or bridge that exposes
# OpenAI-compatible /v1/chat/completions.
FACTORY_MODEL_PROVIDER="${FACTORY_MODEL_PROVIDER:-hermes-custom-ollama-cloud}"
FACTORY_MODEL_PLANNER="${FACTORY_MODEL_PLANNER:-gpt-oss:120b-cloud}"
FACTORY_MODEL_IMPLEMENTER="${FACTORY_MODEL_IMPLEMENTER:-gpt-oss:120b-cloud}"
FACTORY_MODEL_VALIDATOR="${FACTORY_MODEL_VALIDATOR:-gpt-oss:120b-cloud}"

# Fail fast before a run that would otherwise burn a full agent session and then discover
# missing credentials.
factory_hermes_preflight() {
  command -v hermes >/dev/null 2>&1 || {
    echo "PREFLIGHT: hermes command not found" >&2
    return 3
  }

  if [ "${FACTORY_OLLAMA_DIRECT:-0}" = "1" ] && [ -z "${OLLAMA_API_KEY:-}" ]; then
    echo "PREFLIGHT: OLLAMA_API_KEY is required for direct Ollama Cloud access" >&2
    return 3
  fi

  gh auth status >/dev/null 2>&1 || {
    echo "PREFLIGHT: gh is not authenticated" >&2
    return 3
  }
}
