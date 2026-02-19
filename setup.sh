#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== n8n Agent — Setup ==="
echo ""

# 1. Verifica prerequisiti
if ! command -v node &> /dev/null; then
    echo "❌ Node.js non trovato. Installalo: https://nodejs.org"
    exit 1
fi
echo "✅ Node.js $(node -v)"

if ! command -v npx &> /dev/null; then
    echo "❌ npx non trovato. Aggiorna Node.js o: npm install -g npx"
    exit 1
fi
echo "✅ npx disponibile"

# 2. Crea .mcp.json dalla template se non esiste
echo ""
if [ -f "$SCRIPT_DIR/.mcp.json" ]; then
    echo "✅ .mcp.json già presente"
else
    cp "$SCRIPT_DIR/.mcp.json.example" "$SCRIPT_DIR/.mcp.json"
    echo "📄 .mcp.json creato da template"
fi

# 3. Configura API key se necessario
if grep -q 'YOUR_API_KEY_HERE' "$SCRIPT_DIR/.mcp.json" 2>/dev/null; then
    echo ""
    echo "⚠️  API key n8n non configurata."
    echo "   Per generarla: https://n8n.netseven.work/settings/api"
    echo ""
    read -p "   Incolla la tua n8n API key (o Invio per saltare): " API_KEY
    if [ -n "$API_KEY" ]; then
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s|YOUR_API_KEY_HERE|$API_KEY|g" "$SCRIPT_DIR/.mcp.json"
        else
            sed -i "s|YOUR_API_KEY_HERE|$API_KEY|g" "$SCRIPT_DIR/.mcp.json"
        fi
        echo "   ✅ API key configurata"
    else
        echo "   ⏭️  Saltato. Modifica .mcp.json manualmente prima di usare l'agente."
    fi
else
    echo "✅ API key già configurata"
fi

# 4. Test connessione n8n
echo ""
echo "🔌 Test connessione a n8n..."
N8N_KEY=$(python3 -c 'import json; print(json.load(open("'"$SCRIPT_DIR/.mcp.json"'"))["mcpServers"]["n8n-mcp"]["env"]["N8N_API_KEY"])' 2>/dev/null || echo "")

if [ -z "$N8N_KEY" ] || [ "$N8N_KEY" = "YOUR_API_KEY_HERE" ]; then
    echo "⏭️  Test saltato — API key non configurata"
else
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -H "X-N8N-API-KEY: $N8N_KEY" "https://n8n.netseven.work/api/v1/workflows?limit=1" 2>/dev/null || echo "000")
    if [ "$HTTP_CODE" = "200" ]; then
        echo "✅ Connessione a n8n.netseven.work riuscita (HTTP 200)"
    else
        echo "❌ Connessione fallita (HTTP $HTTP_CODE). Verifica URL e API key in .mcp.json"
    fi
fi

# 5. Riepilogo
echo ""
echo "=== Setup completato ==="
echo ""
echo "🚀 Per usare l'agente:"
echo "   cd $SCRIPT_DIR"
echo "   claude"
echo ""
echo "   Esempi:"
echo '   "Elenca tutti i workflow presenti su n8n"'
echo '   "Crea un workflow che riceve un webhook e invia una notifica Slack"'
echo '   "Mostrami la struttura del workflow con ID 42"'
echo ""
