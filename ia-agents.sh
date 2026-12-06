#!/usr/bin/env bash
set -euo pipefail

# === Setting npm to global ===
NPM_GLOBAL="$HOME/.npm-global"
mkdir -p "$NPM_GLOBAL"
npm config set prefix "$NPM_GLOBAL"

# === PATH on .bashrc ===
if ! grep -q 'npm-global' ~/.bashrc 2>/dev/null; then
    echo 'export PATH="$HOME/.npm-global/bin:$PATH"' >> ~/.bashrc
fi
export PATH="$NPM_GLOBAL/bin:$PATH"

# === Agents list ===
AGENTS=(
    "@google/gemini-cli"
    "@anthropic-ai/claude-code"
    "@openai/codex"
)

# === Scripts nativos permitidos ===
ALLOW_SCRIPTS="node-pty,@github/keytar"

# === Installing ===
for pkg in "${AGENTS[@]}"; do
    name=$(echo "$pkg" | sed 's/@[^/]*\///')
    echo "→ Instalando $name..."
    npm install -g "$pkg" --allow-scripts=$ALLOW_SCRIPTS 2>/dev/null
done

# === Aliases ===
ALIASES=(
    "alias ai='claude'"
    "alias ai-gemini='gemini'"
    "alias ai-codex='codex'"
)

for alias_line in "${ALIASES[@]}"; do
    if ! grep -qF "$alias_line" ~/.bashrc 2>/dev/null; then
        echo "$alias_line" >> ~/.bashrc
    fi
done

echo ""
echo "✓ Ready, open a new terminal or execute:"
echo "  source ~/.bashrc"
echo ""
echo "Comand to use the IAs:"
echo "  gemini    → Gemini CLI"
echo "  claude    → Claude Code"
echo "  codex     → OpenAI Codex"
echo ""
echo "Every one of them will require an API key to connect to the CLI."   
