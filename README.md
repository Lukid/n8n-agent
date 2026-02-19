# n8n Workflow Agent

Agente Claude Code per creare, leggere e modificare workflow sull'istanza n8n di staging di Net7.

## Cosa fa

Parli con Claude Code in linguaggio naturale e lui crea i workflow direttamente su n8n:

```
Tu:     "Crea un workflow che riceve un webhook, filtra per status=error e invia su Slack"
Agente: crea il workflow → ti restituisce la URL → tu aggiungi le credenziali Slack
```

## Prerequisiti

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installato
- [Node.js](https://nodejs.org) >= 18
- API key n8n (la generi da https://n8n.netseven.work/settings/api)

## Setup

```bash
git clone <repo-url>
cd n8n-agent
./setup.sh
```

Lo script:
1. Verifica Node.js e npx
2. Crea `.mcp.json` dal template
3. Ti chiede la API key n8n
4. Testa la connessione

### Setup manuale

Se preferisci non usare lo script:

```bash
cp .mcp.json.example .mcp.json
# Apri .mcp.json e sostituisci YOUR_API_KEY_HERE con la tua API key
```

## Uso

```bash
cd n8n-agent
claude
```

### Esempi di richieste

| Richiesta | Cosa succede |
|-----------|-------------|
| "Elenca tutti i workflow" | Lista i workflow presenti su n8n |
| "Crea un workflow webhook → Slack" | Crea il workflow e restituisce la URL |
| "Mostra il workflow con ID abc123" | Mostra struttura e nodi del workflow |
| "Aggiungi un nodo HTTP al workflow X" | Modifica il workflow esistente |
| "Cerca un template per inviare email" | Cerca tra 2700+ template n8n |

Dopo ogni creazione/modifica, l'agente restituisce:
- URL diretta al workflow su n8n
- Lista dei nodi che richiedono credenziali
- Eventuali azioni manuali necessarie

## Struttura progetto

```
n8n-agent/
├── CLAUDE.md              # Istruzioni per l'agente (letto automaticamente)
├── .mcp.json.example      # Template configurazione MCP (committato)
├── .mcp.json              # Config con API key reale (NON committato)
├── .gitignore
├── setup.sh               # Script di setup
├── README.md
└── skills/                # Guide esperte n8n (7 skill)
    ├── n8n-mcp-tools-expert/
    ├── n8n-workflow-patterns/
    ├── n8n-node-configuration/
    ├── n8n-validation-expert/
    ├── n8n-expression-syntax/
    ├── n8n-code-javascript/
    └── n8n-code-python/
```

## Sicurezza

- `.mcp.json` contiene la API key ed e in `.gitignore` — **non viene committato**
- Ogni membro del team usa la propria API key personale
- L'agente non attiva mai i workflow automaticamente
- L'agente non elimina workflow senza conferma esplicita
- I workflow creati dall'agente sono prefissati con `[Agent]`

## Come funziona

```
Claude Code ──stdio──> n8n-mcp (locale, npx) ──HTTPS──> n8n.netseven.work
```

Il server MCP gira in locale come sottoprocesso di Claude Code. Si avvia e si ferma automaticamente — non resta in background. Fa da ponte tra Claude Code e l'API REST di n8n.

## Crediti

- MCP Server: [czlonkowski/n8n-mcp](https://github.com/czlonkowski/n8n-mcp)
- Skills: [czlonkowski/n8n-skills](https://github.com/czlonkowski/n8n-skills)
