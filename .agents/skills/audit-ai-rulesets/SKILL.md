---
name: audit-ai-rulesets
description: >-
  Audit, verify, and update the Mihomo classical AI routing rulesets in this repository
  (`ruleset/AdditionalAIServices-Anthropic.list`, `ruleset/AdditionalAIServices-OpenAI.list`,
  `ruleset/AdditionalAIServices-Google.list`, or new AI provider lists). Use this skill
  whenever the user asks to periodically review, refresh, check for missing/stale/dead domains
  or IP/ASN ranges, or add a new AI service split-routing list.
---

# Audit & Update AI Routing Rulesets

Periodically audit and refresh `ruleset/AdditionalAIServices-*.list` using live DNS, HTTP/2,
gRPC, CSP, RDAP, and BGP verification combined with an independent read-only subagent review.

## Scope & Files

- Rulesets:
  - `ruleset/AdditionalAIServices-Anthropic.list`
  - `ruleset/AdditionalAIServices-OpenAI.list`
  - `ruleset/AdditionalAIServices-Google.list`
- Rule-chain & registration files (update only when adding/reordering a ruleset):
  - `src/catalog/rule-sets.ts`
  - `src/builders/rules.ts`
  - `tests/builders/rules.test.ts`
- Provider-specific baselines, ARIN entity handles, negative-control domains, and user policy
  preferences live in [provider-baselines.md](./references/provider-baselines.md). **Read it before
  starting an audit, but treat it as a starting hint only — never as ground truth that overrides
  live evidence.** Whenever official docs, CSP headers, RDAP/BGP records, or live probes contradict
  `provider-baselines.md`, trust the latest live evidence and flag the drift for update.

## Workflow

### Step 1: Load Rule-Chain Context

Read the target `.list` file(s), `src/builders/rules.ts`, and `src/catalog/rule-sets.ts`.
Confirm where `AdditionalAIServices-*` sits relative to `GEOSITE,category-ai-!cn`, `ADBlock`,
`StaticResources` / `CDNResources`, `GEOSITE,category-finance`, `GEOSITE,google`, and
`MATCH,FINAL`. Keep each `.list` self-contained so it works both as a supplement to
`category-ai-!cn` and if later split into its own proxy group.

### Step 2: Run Local Baseline Check

Run [check_ruleset.sh](./scripts/check_ruleset.sh) on each target `.list` file to verify syntax,
duplicates, and basic DNS reachability:

```bash
bash .agents/skills/audit-ai-rulesets/scripts/check_ruleset.sh ruleset/AdditionalAIServices-Anthropic.list
```

### Step 3: Dispatch Independent Read-Only Auditor Subagent(s)

To avoid confirmation bias, launch an independent read-only subagent (`invoke_subagent` with
`TypeName: "self"`, explicitly instructed **never to modify any files**) per provider being
audited. When auditing multiple providers at once, launch their subagents in parallel.

Require each subagent to execute all of the following checks:

1. **Multi-source intelligence search (`search_web`)**:
   - Official enterprise firewall / network allowlist / IP-range documentation and official CLI
     source repos (see [provider-baselines.md](./references/provider-baselines.md)).
   - Upstream rulesets: `v2fly/domain-list-community`, `MetaCubeX/meta-rules-dat`,
     `blackmatrix7/ios_rule_script`, `ruleset.skk.moe`.
   - Recent GitHub / X discussions on region locks, risk control, or newly launched domains.
2. **Production CSP & redirect inspection (`curl -sI`)**:
   - Inspect `Content-Security-Policy` (`connect-src`, `frame-src`, `script-src`, `media-src`,
     `report-uri`) and `301`/`302`/`307` redirect targets of flagship web pages.
3. **Hard verification against wildcard DNS false positives**:
   - **Never** treat `dig` returning an IP as proof that a subdomain is active.
   - Always test a random **negative-control** subdomain (`nxtest9f8e7d.<parent>`) and compare
     DNS, HTTP/2 status, `server:` header (`ESF` / `envoy` / `scaffolding` vs bare 404),
     `grpc-status` (HTTP/2 `content-type: application/grpc`), or `$discovery/rest` responses.
   - Verify domain ownership via RDAP / authoritative NS before adding any root domain so parked
     or third-party squatted domains (e.g., Namecheap parking, unrelated companies) are rejected.
4. **IP / ASN verification (Anthropic & OpenAI only)**:
   - Query ARIN RDAP entity handles (`AP-2440` for Anthropic, `OOL-15` for OpenAI) and RIPEstat
     BGP announcements to catch supernet expansions, new IPv6 allocations, or newly transferred
     ASNs.
   - **Never** add shared hyperscaler ASNs/CIDRs (e.g., Google `AS15169`/`AS396982`, Vultr
     `AS20473`).
5. **Rule-chain & cross-site blast-radius analysis**:
   - For every candidate shared third-party domain, determine where it currently lands in
     `src/builders/rules.ts` (including whether `ADBlock` sources reject it or `StaticResources`
     splits it) and weigh cross-site impact.
   - Never add only a single piece of a multi-domain suite (e.g., `r.stripe.com` without
     `stripe.com` / `stripe.network` / `stripecdn.com`).
6. **Zero speculation & baseline-drift check**:
   - Do **not** recommend any domain solely by naming symmetry without official documentation,
     production CSP/source reference, or live non-wildcard verification.
   - Explicitly flag any drift found against [provider-baselines.md](./references/provider-baselines.md)
     (moved doc URLs, changed ARIN allocations/ASNs, rotated tenant IDs, newly discovered dead links
     or wildcard traps, or newly launched products).

### Step 4: Present Structured Report & Wait for User Confirmation

Before modifying any file, present a concise report to the user with five sections:

1. **Confirmed Missing Domains / IP / ASN**: split into **Strongly Recommended** (active,
   evidence-backed) and **Optional** (redirects, low-frequency, enterprise-only).
2. **Shared Third-Party Domains**: purpose, current routing fate in `src/builders/rules.ts`, and
   cross-site risk.
3. **Health Check of Existing Entries**: active / forward-looking empty-NS / historical redirect /
   confirmed dead or wildcard false positive / wrong ownership / cross-site split risk.
4. **Baseline Drift (`provider-baselines.md`)**: list any outdated facts in
   [provider-baselines.md](./references/provider-baselines.md) discovered during live verification
   (upstream doc URLs, ARIN allocations/ASNs, tenant IDs, newly caught traps, or changed user
   policy preferences) that should be refreshed.
5. **Decision Checklist**: explicitly list high-confidence edits vs items needing user sign-off.

### Step 5: Apply Approved Edits & Validate

After the user confirms:

1. Update the target `.list` file(s), keeping clean Chinese section comments (`# ...`) and clear
   separation between:
   - First-party core domains
   - Tenant-exclusive third-party domains (Auth / CDN / Sentry / APIs)
   - Historical / compatibility domains (if kept)
   - Shared telemetry / anti-fraud / payment suites (with clear comments)
   - First-party IP-CIDR / IP-CIDR6 / IP-ASN (Anthropic & OpenAI only)
2. **Sync [provider-baselines.md](./references/provider-baselines.md)**: if the audit uncovered
   any upstream drift (new/retired official doc URLs, updated ARIN IP/ASN ranges, changed tenant
   IDs, new wildcard/dead-link traps) or the user updated their routing preferences / rule order,
   update `references/provider-baselines.md` in the same pass so future audits start from accurate
   context.
3. If adding or reordering a ruleset, also update `src/catalog/rule-sets.ts`,
   `src/builders/rules.ts`, and `tests/builders/rules.test.ts` (following `.prettierrc`: 4 spaces,
   double quotes, semicolons, 100-char line width, LF).
4. Run validation:
   ```bash
   bash .agents/skills/audit-ai-rulesets/scripts/check_ruleset.sh ruleset/AdditionalAIServices-*.list
   ```
   And if `npm` is available in the environment and `.ts` files changed, run:
   ```bash
   npm run format:check && npm run lint && npm run typecheck && npm test
   ```
5. Check `git status` and `git diff`. Only commit and push (with English Conventional Commits on
   the active branch, never `dist` / `preview`, and never committing build artifacts) if the user
   asks to commit/push.
