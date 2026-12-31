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
  - **Empty / forward-looking first-party domains & ASNs**: Keep them as long as authoritative NS /
    RDAP confirms ownership by the provider (e.g., Anthropic's `anthropic.team`,
    `claudemcpclient.com`, `chatbotclaude.com`, and unannounced ARIN `AP-2440` ASNs; OpenAI's
    `AS401864`; Google's `antigravity-unleash.goog`).
  - **Historical / compatibility / dormant owned domains**: Keep alive low-frequency, redirect, or
    confirmed-owned dormant domains in a dedicated `# 历史 / 兼容...` section; delete confirmed
    dead third-party links (`403`/`404`/`502`), corp-locked endpoints (e.g., UberProxy lockdown),
    wrong-owner domains, and wildcard-DNS false positives.
  - **Payment & anti-fraud suites (Anthropic & OpenAI)**: Include the full Stripe suite
    (`stripe.com`, `stripe.network`, `stripecdn.com`) in both Anthropic and OpenAI lists so each
    list works standalone without splitting checkout/fingerprinting across proxy groups (note:
    since Anthropic precedes OpenAI in `builders/rules.ts`, Stripe traffic hits `AI服务-Anthropic`;
    keep exit nodes aligned or switch nodes temporarily when paying on OpenAI or unrelated sites).
    Keep Sift (`siftscience.com`, `sift.com`) in Anthropic.
  - **Telemetry**: Include tenant-exclusive Sentry org domains (`o1158394` for Anthropic,
    `o33249` & `o207216` for OpenAI) and provider-used Datadog intake endpoints (US5 for
    Anthropic Claude Code CLI & `auth.claude.com`; US1 `browser-intake-datadoghq.com` / `rum.` /
    `quota.` for OpenAI).
  - **Cloud-managed & enterprise AI endpoints**: Include Anthropic's official GCP/AWS managed
    gateways (`claude.googleapis.com`, `aws-external-anthropic.{region}.api.aws`) in Anthropic,
    and Google's Gemini Enterprise / Discovery Engine endpoints (`gemini.admin.google.com`,
    `{,us-,eu-}discoveryengine.clients6.google.com`, `content-{,us-,eu-}discoveryengine.googleapis.com`,
    `gemini.app.google`, `scf.usercontent.goog`) in Google.
  - **Do NOT include**: `challenges.cloudflare.com`, `hcaptcha.com`, `withpersona.com`,
    `intercom.io`, `api.workos.com`, `statsigapi.net`, `storage.googleapis.com`, low-frequency
    third-party marketing/gift-card/demo embeds (`openai.launchgiftcards.com`,
    `504-swe-347.mktoweb.com`, `gpt5-coding-examples.vercel.app`), generic Google
    auth/telemetry/CDN domains (`accounts.google.com`, `oauth2.googleapis.com`,
    `play.googleapis.com`, `edgedl.me.gvt1.com`, `open-vsx.org`), or retiring services
    (Firebase Studio / IDX).

---

## 2. Anthropic (`AdditionalAIServices-Anthropic.list`)

- **Primary official sources**:
  - Claude Code Enterprise Network Config: `https://code.claude.com/docs/en/network-config`
  - Claude Desktop Network Access Requirements:
    `https://code.claude.com/docs/en/desktop.md#network-access-requirements`
  - Enterprise Admin Console / SSO:
    `https://claude.com/docs/third-party/claude-desktop/admin-console-claude-code.md`
    (lists shared `api.workos.com` for Enterprise SSO — exclude by default)
  - Claude API IP Addresses & Cloud Platforms:
    `https://platform.claude.com/docs/en/api/ip-addresses` (documents Inbound `160.79.104.0/23`,
    `153.61.224.0/22`, `2607:6bc0::/48`, Outbound `160.79.104.0/21`, `153.61.208.0/20`, and
    Cloud-platform gateways `claude.googleapis.com` & `aws-external-anthropic.{region}.api.aws`)
  - Upstream rules: `v2fly/domain-list-community` (`data/anthropic`)
- **ARIN RDAP Entity**: `AP-2440` (`https://rdap.arin.net/registry/entity/AP-2440`) — Anthropic, PBC
  - Known direct allocations & ASNs: `160.79.104.0/21`, `153.61.0.0/16`, `2607:6bc0::/32`,
    `AS399358` (active BGP), plus forward-looking `AS400243` (`ANTHROPIC-2`), `AS401551`
    (`ANTHROPIC-3`), `AS4167` (`AP-2440-4167`) (pre-added; check RIPEstat for future BGP activation).
  - Note: Check RIPEstat BGP for AWS/GCP BYOIP announcements under `153.61.0.0/16` and
    `2607:6bc0::/32`. Ignore `AS60808` (`209.249.57.0/24` Zayo corporate link) and
    `216.73.216.0/22` (`AWS-ANTHROPIC`, `ASSIGNMENT` under `AMAZO-4` / `AS16509` outbound crawler).
- **Ownership markers**: Cloudflare NS `isla/randy.ns.cloudflare.com` or `gemma/nico.ns.cloudflare.com`,
  registrar `MarkMonitor Inc.`, edge IP `160.79.104.10` / `2607:6bc0::10`.
  - Note: `ant.dev` has active subdomains (`taiga.ant.dev`, `secure.taiga.ant.dev`) referenced in
    `repl.claudeusercontent.com` CSP; `claudestudio.com` is MarkMonitor + CF owned but origin
    returns `522` (kept in `# 历史 / 兼容`).
- **Known tenant-exclusive IDs**:
  - Auth0: `anthropic.us.auth0.com` (`/.well-known/openid-configuration` → `HTTP 200`; **not**
    `anthropic.auth0.com`, which is wildcard 404).
  - Sentry: `o1158394.ingest.us.sentry.io`, `o1158394.ingest.sentry.io` (Claude Code CLI v2.1.198+
    migrated error reporting to Datadog US5, but Desktop / Claude Science / legacy CLI still use
    org `o1158394`).
  - Datadog US5: `http-intake.logs.us5.datadoghq.com` (Claude Code CLI telemetry),
    `browser-intake-us5-datadoghq.com` (Claude Code CLI error reporting & `auth.claude.com` CSP).
- **Known wildcard / dead-link / squatted traps**:
  - `anthropic.com.cn` (present in `VPSDance/ai-proxy-rules`; squatted by individual `陈志全` on
    Alibaba/HiChina DNS, NOT Anthropic)
  - `anthropic.swoogo.com` (in `www.anthropic.com` CSP; wildcard 404 identical to `nxtest9f8e7d.swoogo.com`)
  - `*.b-cdn.net` (`servd-anthropic-website.b-cdn.net` → 403 suspended)
  - `*.auth0.com` (`anthropic.auth0.com` → 404 Unknown host)
  - `*.ghost.io` (`anthropic-com.ghost.io` → 404 Domain error)
  - `*.cdn.cloudflare.net` (Anthropic uses CF Full Setup, no CNAME chain)
  - `statsig.anthropic.com` (NXDOMAIN; feature flags moved to `api.anthropic.com`)

---

## 3. OpenAI (`AdditionalAIServices-OpenAI.list`)

- **Primary official sources**:
  - OpenAI Help Center firewall / IT allowlist (ChatGPT & Codex)
  - Codex CLI source repo: `https://github.com/openai/codex` (`codex-rs/otel` now sends OTLP to
    `ab.chatgpt.com/otlp/v1/metrics`, `codex-rs/backend-client` bootstraps Statsig via
    `/wham/statsig/bootstrap`, `codex-rs/feedback` still hardcodes `o33249.ingest.us.sentry.io`)
  - Flagship CSP inspection targets: `https://chatgpt.com/`, `https://platform.openai.com/`,
    `https://auth.openai.com/`, `https://openai.com/`
  - Upstream rules: `v2fly/domain-list-community` (`data/openai`)
- **ARIN RDAP Entity**: `OOL-15` (`https://rdap.arin.net/registry/entity/OOL-15`) — OpenAI OpCo, LLC
  - Known allocations: `199.47.142.0/23`, `48.100.0.0/15`, `64.205.229.0/24` (`OPENAI-SG4-GTT`),
    `2604:f20::/28`, `AS232`, `AS401518`, `AS401864`.
  - **Never add**: `AS20473` (Vultr/Choopa mistake in old lists), tiny ISP/Equinix SWIP customer
    reassignments, stale DigitalOcean `/32`s in `blackmatrix7`, or crawler/egress JSON pools
    (`gptbot.json`, `searchbot.json`, `chatgpt-user.json`, `chatgpt-voice.json` Azure `/32`s).
- **Ownership markers**: Registrar `MarkMonitor Inc.`, Azure DNS (`ns1-*.azure-dns.com`) or
  Cloudflare NS (`coraline/pranab`, `seth/wally`, etc.). Confirmed first-party domains include
  `openaifoundation.org` (`200`) and `searchgpt.com` (`302 -> chatgpt.com/search`).
- **Known tenant-exclusive IDs & verification quirks**:
  - Sentry: `o33249.ingest.sentry.io`, `o33249.ingest.us.sentry.io` (used by `platform.openai.com`
    & `openai/codex`), `o207216.ingest.sentry.io`, `o207216.ingest.us.sentry.io`.
    - *Verification pitfall*: `/api/*/envelope/` returns `401` for **any** `o<digits>` subdomain
      (even bogus `o999999999`). Always verify org IDs from CSP, source code, or official docs.
  - Qualtrics redirect pair: `openai.qualtrics.com` → `302 /login` → `307 https://q.surveyfeedbackresponse.com/login`
    (follow `/login` two-hop redirect; `surveyfeedbackresponse.com` is MarkMonitor + Azure DNS owned by OpenAI).
  - Cloudflare Partial Setup CNAME: `openai.com.cdn.cloudflare.net` (`DOMAIN-SUFFIX`, covers
    `auth.` / `auth0.` / `chat.` / `help.` / `platform.` / `sentinel.` / `www.openai.com.cdn.cloudflare.net`).
    `cdn.openai.com` CNAMEs to `openaiassets.azureedge.net`.
- **Known traps**:
  - `openaistatus.com` — **NOT OpenAI** (Namecheap parked domain; real status is `status.openai.com`).
  - `ai.com` — **NOT exclusively OpenAI**.
  - `openaicom-api-bdcpf8c6d2e9atf6.z01.azurefd.net` — dead (`502 DNSNameNotResolved`).
  - `status.openai.com` CSP hosts `o494704.ingest.sentry.io` and
    `status-page-kvmlvhzru-incident-io-team.vercel.app` belong to **incident.io**, not OpenAI.
  - `auth.openai.com` CSP hosts `beyondwickedmapping.org` (Statsig rotating domain, blocked by
    `adrules.top`) and `mi.dnlsrv.com` (Danal/Boku Silent Network Auth) — shared third-party, do not add.
  - `*.imgix.net` — root `/` is a wildcard `200` trap; probe a non-existent path (`/nonexistent.png`:
    active returns `404`, nonexistent subdomain returns `410 Gone`).
  - `*.livekit.cloud` — full wildcard across DNS/TLS/`/` (`200`)/`/rtc/validate` (`401`);
    `host.livekit.cloud` is `NXDOMAIN`; `turn.livekit.cloud` is shared. Modern voice uses
    `realtime.chatgpt.com` / `transceiver.api.openai.{com,org}`.

---

## 4. Google AI / Gemini / Antigravity (`AdditionalAIServices-Google.list`)

- **Primary official sources**:
  - Antigravity Network / Firewall Allowlist:
    `https://antigravity.google/docs/business/networking/` (moved from `/docs/enterprise/`, which
    is now the Gemini Enterprise plans overview page)
  - Gemini CLI source repo: `https://github.com/google-gemini/gemini-cli` (Enterprise / API-key
    maintained; consumer Gemini CLI / Code Assist for Individuals transitioned to Antigravity CLI
    in mid-2026, `codeassist.google` now `301`s to deprecation docs)
  - Upstream rules: `v2fly/domain-list-community` (`data/google-deepmind`), `ruleset.skk.moe`,
    `VPSDance/ai-proxy-rules`
- **IP / ASN policy**:
  - **ZERO IP-CIDR / IP-ASN rules.** All Google AI & Antigravity endpoints share `AS15169` (GFE)
    and `AS396982` (GCP). Never add Google IP ranges or ASNs.
- **Critical wildcard negative controls** (MUST compare against random `nxtest9f8e7d.*` via
  HTTP/2 `curl -sI` + gRPC `content-type: application/grpc` + `/$discovery/rest`):
  - `nxtest9f8e7d.googleapis.com` & `nxtest9f8e7d.mtls.googleapis.com` — bare GFE `404 text/html`,
    no `server: ESF/scaffolding/envoy`, no `grpc-status`.
  - `nxtest9f8e7d.clients6.google.com` & `nxtest9f8e7d.clients.google.com` — same bare 404 check.
  - `nxtest9f8e7d.sandbox.googleapis.com` — UberProxy `302 -> login.corp.google.com` / `401` with
    `x-uberproxy-code: 4031`. Note: `daily-cloudcode-pa.sandbox.googleapis.com` is now also locked
    behind UberProxy (`4031`) and no longer usable by external public clients (removed).
  - `nxtest9f8e7d.us.rep.googleapis.com` — `NXDOMAIN` (real REP endpoints return `server: envoy`).
  - `nxtest9f8e7d.pa.googleapis.com` — `NXDOMAIN` (real `*.pa.googleapis.com` hosts like
    `labstailwind.pa.googleapis.com` & `appcatalyst.pa.googleapis.com` resolve explicitly).
  - `nxtest9f8e7d.static.usercontent.goog` — `302 -> https://www.google.com/` (`sffe`), whereas
    real static origins like `antigravity.static.usercontent.goog` return `404 server: sffe`.
  - `nxtest9f8e7d.us-central1.run.app` — `404 server: Google Frontend`, whereas real Antigravity
    updaters return `HTTP/2 200` with a version banner.
- **Known false positives & non-Google traps (never add)**:
  - `antigravity.googleapis.com`, `antigravity-pa.googleapis.com`,
    `autopush-cloudcode-pa.googleapis.com`, `notebooklm.googleapis.com` (wildcard 404 false positives).
  - All `*.clients.google.com` AI variants in upstream `v2fly` (`alkalicore-pa`, `alkalimakersuite-pa`,
    `alkalimakersuiteapplets.pa`, `webchannel-alkalimakersuite-pa`, `aicode`, `geminiweb-pa`,
    `appsgenaiserver-pa`) — bare GFE 404 false positives.
  - `us-content-discoveryengine.googleapis.com`, `eu-content-discoveryengine.googleapis.com` —
    bare GFE 404 false positives (real hosts are `content-us-discoveryengine.googleapis.com` and
    `content-eu-discoveryengine.googleapis.com`).
  - `bard.datacommons.org` (`NXDOMAIN`), `aistudio.usercontent.goog` (bare 404).
  - `gemini.com` (Gemini crypto exchange, NOT Google), `antigravity.dev`, `antigravity.codes`.
- **Known active Antigravity Cloud Run updaters (project `974169037036`)**:
  - `antigravity-auto-updater-974169037036.us-central1.run.app` (legacy, pinned at Fixed Version 2.0.6)
  - `antigravity-cli-auto-updater-974169037036.us-central1.run.app`
  - `antigravity-hub-auto-updater-974169037036.us-central1.run.app`
  - `antigravity-ide-auto-updater-974169037036.us-central1.run.app`
- **Notable non-Google-NS first-party AI domains**:
  - `flowmusic.app` (Google Flow Music / Lyria studio, acquired from ProducerAI/Riffusion in early
    2026; still on Cloudflare NS and not yet in `v2fly/google-deepmind`).
  - `gemma.ai` (Google LLC / MarkMonitor, hosted on GitHub Pages).
  - `geminicli.com` (Google LLC / MarkMonitor, Firebase Hosting).
