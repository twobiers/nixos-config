# Inject PIA_API_KEY (procyde providers) into the opencode process tree only,
# instead of exporting it to every shell. OPENCODE_BIN is set by default.nix.

if [[ -z "${PIA_API_KEY:-}" ]]; then
  PIA_API_KEY="$(pass-cli item view "pass://PROCYDE/PIA API Key/API Key" 2>/dev/null | tr -d '\n')" || true
fi

if [[ -n "${PIA_API_KEY:-}" ]]; then
  export PIA_API_KEY
  # The background service resolves provider keys from its own environment;
  # restart it if it was started without the key.
  for pid in $(pgrep -u "$UID" -f "opencode serve --service" || true); do
    if ! tr '\0' '\n' <"/proc/$pid/environ" 2>/dev/null | grep -q '^PIA_API_KEY='; then
      "$OPENCODE_BIN" service restart >/dev/null 2>&1 || true
      break
    fi
  done
else
  echo "opencode: could not load PIA_API_KEY from Proton Pass, the procyde providers will not work" >&2
fi

exec "$OPENCODE_BIN" "$@"
