# Provider Baselines & Verification Reference

Reference data for auditing `ruleset/AdditionalAIServices-{Anthropic,OpenAI,Google}.list`.
Keep this file updated when official handles, doc URLs, or repository policies change.

---

## 1. Repository Conventions & User Preferences

- **Target branch**: `personal` (`centpourcent/override-rules@personal`).
- **Rule order in `builders/rules.ts`**:
  `GEOIP,private` → `PersonalServices` → `AdditionalAIServices-Anthropic` (`AI服务-Anthropic`) →
  `AdditionalAIServices-OpenAI` (`AI服务-OpenAI`) → `AdditionalAIServices-Google`
  (`AI服务-Google`) → `GEOSITE,category-ai-!cn` (`AI服务`) → `AIServices` (`AI服务`) →
  `TrackerProxy` / `TrackerDirect` → `ADBlock` → `StaticResources` / `CDNResources` →
  `CRYPTO` / `FINANCE` → … → `GEOSITE,google` → `GFWList` → `GEOIP,cn` → `MATCH,FINAL`.
- **Self-contained lists**: Each provider `.list` must be complete enough to work standalone if
  split into an independent proxy group later.
- **Confirmed user policy choices**:
  - **Empty / forward-looking first-party domains**: Keep them as long as authoritative NS /
    RDAP confirms ownership by the provider (e.g., Anthropic's `ant.dev`, `anthropic.team`,
    `claudemcpclient.com`, `chatbotclaude.com`).
  - **Historical / compatibility domains**: Keep alive low-frequency or redirect domains in a
    dedicated `# 历史 / 兼容...` section; delete confirmed dead links (`403`/`404`/`502`),
    wrong-owner domains, and wildcard-DNS false positives.
  - **Payment & anti-fraud suites (Anthropic & OpenAI)**: Include the full Stripe suite
    (`stripe.com`, `stripe.network`, `stripecdn.com`) in both Anthropic and OpenAI lists so each
    list works standalone without splitting checkout/fingerprinting across proxy groups (user
    switches nodes temporarily when paying on unrelated sites). Keep Sift (`siftscience.com`,
    `sift.com`) in Anthropic.
  - **Telemetry**: Include tenant-exclusive Sentry org domains (`o1158394` for Anthropic,
    `o33249` & `o207216` for OpenAI) and provider-used Datadog intake endpoints (US5 for
    Anthropic Claude Code CLI; US1 `browser-intake-datadoghq.com` / `rum.` / `quota.` for
    OpenAI).
  - **Do NOT include**: `challenges.cloudflare.com`, `hcaptcha.com`, `withpersona.com`,
    `intercom.io`, `statsigapi.net`, `storage.googleapis.com`, generic Google auth/telemetry/CDN
    domains (`accounts.google.com`, `oauth2.googleapis.com`, `play.googleapis.com`,
    `edgedl.me.gvt1.com`, `open-vsx.org`), or retiring services (Firebase Studio / IDX).

---

## 2. Anthropic (`AdditionalAIServices-Anthropic.list`)

- **Primary official sources**:
  - Claude Code Enterprise Network Config: `https://code.claude.com/docs/en/network-config`
  - Claude API IP Addresses: `https://platform.claude.com/docs/en/api/ip-addresses`
  - Upstream rules: `v2fly/domain-list-community` (`data/anthropic`)
- **ARIN RDAP Entity**: `AP-2440` (`https://rdap.arin.net/registry/entity/AP-2440`) — Anthropic, PBC
  - Known allocations: `160.79.104.0/21`, `153.61.0.0/16`, `2607:6bc0::/32`, `AS399358`
  - Note: Check RIPEstat BGP for AWS/GCP BYOIP announcements under `153.61.0.0/16` and
    `2607:6bc0::/32`, and ignore `AS60808` (`209.249.57.0/24` Zayo, not user-facing Claude).
- **Ownership markers**: Cloudflare NS `isla/randy.ns.cloudflare.com` or `gemma/nico.ns.cloudflare.com`,
  registrar `MarkMonitor Inc.`, edge IP `160.79.104.10` / `2607:6bc0::10`.
- **Known tenant-exclusive IDs**:
  - Auth0: `anthropic.us.auth0.com` (`/.well-known/openid-configuration` → `HTTP 200`; **not**
    `anthropic.auth0.com`, which is wildcard 404).
  - Sentry: `o1158394.ingest.us.sentry.io`, `o1158394.ingest.sentry.io`.
  - Datadog US5 (Claude Code CLI): `http-intake.logs.us5.datadoghq.com`,
    `browser-intake-us5-datadoghq.com`.
- **Known wildcard / dead-link traps**:
  - `*.b-cdn.net` (`servd-anthropic-website.b-cdn.net` → 403 suspended)
  - `*.auth0.com` (`anthropic.auth0.com` → 404 Unknown host)
  - `*.ghost.io` (`anthropic-com.ghost.io` → 404 Domain error)
  - `*.cdn.cloudflare.net` (Anthropic uses CF Full Setup, no CNAME chain)
  - `statsig.anthropic.com` (NXDOMAIN; feature flags moved to `api.anthropic.com`)

---

## 3. OpenAI (`AdditionalAIServices-OpenAI.list`)

- **Primary official sources**:
  - OpenAI Help Center firewall / IT allowlist (ChatGPT & Codex)
  - Codex CLI source repo: `https://github.com/openai/codex` (`codex-rs/otel`, `codex-rs/statsig`,
    `codex-rs/feedback`)
  - Flagship CSP inspection targets: `https://chatgpt.com/`, `https://platform.openai.com/`,
    `https://auth.openai.com/`, `https://openai.com/`
  - Upstream rules: `v2fly/domain-list-community` (`data/openai`)
- **ARIN RDAP Entity**: `OOL-15` (`https://rdap.arin.net/registry/entity/OOL-15`) — OpenAI OpCo, LLC
  - Known allocations: `199.47.142.0/23`, `48.100.0.0/15`, `64.205.229.0/24` (`OPENAI-SG4-GTT`),
    `2604:f20::/28`, `AS232`, `AS401518`, `AS401864`.
  - **Never add**: `AS20473` (Vultr/Choopa mistake in old lists), crawler/egress JSON pools
    (`gptbot.json`, `searchbot.json`, `chatgpt-user.json`, `chatgpt-voice.json` Azure `/32`s).
- **Ownership markers**: Registrar `MarkMonitor Inc.`, Azure DNS (`ns1-*.azure-dns.com`) or
  Cloudflare NS (`coraline/pranab`, `seth/wally`, etc.).
- **Known tenant-exclusive IDs**:
  - Sentry: `o33249.ingest.sentry.io`, `o33249.ingest.us.sentry.io` (used by `openai/codex`),
    `o207216.ingest.sentry.io`, `o207216.ingest.us.sentry.io`.
  - Qualtrics redirect pair: `openai.qualtrics.com` → `q.surveyfeedbackresponse.com`
    (`surveyfeedbackresponse.com` is MarkMonitor + Azure DNS owned by OpenAI).
  - Cloudflare Partial Setup CNAME: `openai.com.cdn.cloudflare.net` (`DOMAIN-SUFFIX`, covers
    `auth.` / `chat.` / `platform.` / `www.openai.com.cdn.cloudflare.net`).
- **Known traps**:
  - `openaistatus.com` — **NOT OpenAI** (Namecheap parked domain; real status is `status.openai.com`).
  - `ai.com` — **NOT exclusively OpenAI**.
  - `openaicom-api-bdcpf8c6d2e9atf6.z01.azurefd.net` — dead (`502 DNSNameNotResolved`).
  - Wildcard parents to verify with negative controls: `*.imgix.net`, `*.qualtrics.com`,
    `*.livekit.cloud`, `*.ingest.sentry.io`.

---

## 4. Google AI / Gemini / Antigravity (`AdditionalAIServices-Google.list`)

- **Primary official sources**:
  - Antigravity Enterprise allowlist: `https://antigravity.google/docs/enterprise/`
  - Gemini CLI source repo: `https://github.com/google-gemini/gemini-cli` (`oauth2.ts`, `setup.ts`)
  - Upstream rules: `v2fly/domain-list-community` (`data/google-deepmind`), `ruleset.skk.moe`
- **IP / ASN policy**:
  - **ZERO IP-CIDR / IP-ASN rules.** All Google AI & Antigravity endpoints share `AS15169` (GFE)
    and `AS396982` (GCP). Never add Google IP ranges or ASNs.
- **Critical wildcard negative controls** (MUST compare against random `nxtest9f8e7d.*` via
  HTTP/2 `curl -sI` + gRPC `content-type: application/grpc` + `/$discovery/rest`):
  - `nxtest9f8e7d.googleapis.com` — bare GFE `404 text/html`, no `server: ESF/scaffolding/envoy`,
    no `grpc-status`.
  - `nxtest9f8e7d.clients6.google.com` & `nxtest9f8e7d.clients.google.com` — same bare 404 check.
  - `nxtest9f8e7d.sandbox.googleapis.com` — UberProxy `302 -> login.corp.google.com` (real public
    sandbox endpoints like `daily-cloudcode-pa.sandbox.googleapis.com` return `server: ESF` +
    `grpc-status`, bypassing UberProxy).
  - `nxtest9f8e7d.us.rep.googleapis.com` — `NXDOMAIN` (real REP endpoints return `server: envoy`).
- **Known false positives & non-Google traps (never add)**:
  - `antigravity.googleapis.com`, `antigravity-pa.googleapis.com`,
    `autopush-cloudcode-pa.googleapis.com` (wildcard 404 false positives).
  - `notebooklm.googleapis.com`, `geminiweb-pa.clients.google.com`,
    `appsgenaiserver-pa.clients.google.com` (wildcard 404s present in upstream `v2fly`).
  - `gemini.com` (Gemini crypto exchange, NOT Google), `antigravity.dev`, `antigravity.codes`.
- **Known active Antigravity Cloud Run updaters (project `974169037036`)**:
  - `antigravity-auto-updater-974169037036.us-central1.run.app`
  - `antigravity-cli-auto-updater-974169037036.us-central1.run.app`
  - `antigravity-hub-auto-updater-974169037036.us-central1.run.app`
