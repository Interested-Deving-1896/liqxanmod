# ARTEX security-assurance integration

Liqxanmod remains the hybrid kernel flavour/build consumer. ARTEX is an optional,
out-of-process security-assessment provider; it is not a kernel source resolver,
patch composer, build engine, or runtime workload detector.

## Intended use

Use ARTEX only for separately authorized assessments of the exposed services
around the hybrid-kernel lifecycle: build/control APIs, artifact and package
registries, update endpoints, signing/metadata services, and isolated lab
interfaces. Kernel source and binary correctness remain established by LKFM
provenance/qualification and kernel-native tests (KUnit, kselftest, syzkaller,
static analysis, and architecture-specific runtime testing).

## Required evidence binding

Any future ARTEX result imported by LKFM must bind the exact Liqxanmod flavour,
source commit, XanMod/Liquorix/Zen patch-series digests and precedence, resolved
vanilla base, config/profile digest, architecture, toolchain/build identity,
artifact SHA-256, target profile, ARTEX immutable version/commit, assessment
task, authorized target allow-list digest, operator approval, timestamps,
coverage, findings, evidence digests, and retest lineage.

Raw ARTEX status is not a build pass. Missing, stale, partial, or mismatched
evidence is indeterminate; confirmed policy failures are blocked. LKFM alone
evaluates qualification. No runtime autodetection or ARTEX agent may silently
change source, patch, config, or build inputs.

## LKFM envelope contract

The shared transport contract is version 1.0.0 and is proposed in
[LKFM PR #30](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/pull/30)
at `schemas/lkfm/artex-assessment-envelope.schema.json`. The Liqxanmod adapter
must populate its exact flavour/source/patch/config/build identity rather than
accepting a generic kernel label. The LKFM validator can mark evidence eligible
for LKFM evaluation only; it does not qualify the kernel.

## Safety and license

Default to offline inventory, evidence-schema validation, and dry-run planning.
Live testing requires written authorization for each target and a per-task
allow-list, deny rules, bounded budgets, and human approval. Review scanner
output before ingestion; do not rely solely on scanner-provided scope metadata.
Do not scan public upstreams, third-party services, or production endpoints
without explicit written permission.

Keep ARTEX out-of-process and preserve its AGPL-3.0 boundary. No credentials,
signing keys, raw secrets, or unredacted traffic enter this repository. No
kernel installation, module loading, boot changes, release, or mirror operation
is authorized by this integration.

## Offline ARTEX export hand-off

The current ARTEX source provides an authenticated JSON findings export at
`GET /api/exploration/findings/export?scope=all&format=json`; a separate
`GET /api/traffic/export/har` produces supplementary HAR traffic, not a
complete security-assessment envelope. An operator can download the findings
JSON from an authorized ARTEX instance and pass it to the offline importer in
[LKFM PR #30](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/pull/30):
`tools/artex_contract/import_findings.py`.

The importer accepts a reviewed LKFM context envelope and a local JSON export;
it makes no ARTEX API calls and performs no scans. It intentionally sets
authentication to unverified, coverage to incomplete, and policy classification
to unknown because the export alone does not prove those facts. The resulting
transport disposition is therefore indeterminate until independent
authentication and complete scope/coverage/evidence verification are supplied.
No raw finding narrative, credentials, signing keys, or unredacted traffic are
copied into the kernel repository. ARTEX status is never a kernel qualification.


## Detached-signature validation hand-off

The standalone verifier proposal in [PR #35](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/pull/35) was superseded and closed unmerged; its replacement is stacked [PR #36](https://github.com/Interested-Deving-1896/Linux-Kernel-Framework-Manager/pull/36). PR #36 contains the offline Ed25519 verifier and wires it into the envelope validator. After the stacked PRs are reviewed and merged in dependency order, an operator can validate a normalized envelope with a detached
signature and an out-of-band trust store:

```bash
python -m pip install jsonschema==4.25.1 cryptography==44.0.3
python tools/artex_contract/validate.py assessment-envelope.json \
  --signature assessment-envelope.sig.b64 \
  --trust-store operator-trust-store.json \
  --verified-output verified-envelope.json
```

The signature covers the canonical normalized envelope, not ARTEX's raw
findings-export DTO. The current ARTEX findings export does not supply this
signature; an authorized operator or independent attestation service must sign
the completed envelope. The trust store is never embedded or fetched by LKFM.
Signature validity proves only that the payload matches an operator-trusted
key. It does not establish target authorization, complete coverage, evidence
sufficiency, or kernel qualification. In particular, signing an imported
findings-only envelope does not clear the importer's incomplete-coverage and
unknown-policy markers; the disposition remains indeterminate until those
independent checks are satisfied.


## ARTEX source and fork provenance snapshot

The source repositories are not currently equivalent. At the inspected snapshot
(2026-12-22), upstream `BaaRai/ARTEX` main was
`3657df562e14e4ff52ddc90b3838e0778dcaae74`; the local fork
`Interested-Deving-1896/ARTEX` main was
`2da648a86574281a769bf7016abb595cc202842f`. GitHub's fork comparison reports
the local fork as 154 commits behind upstream and zero commits ahead. A complete
recursive tracked-file tree comparison found 2,327 upstream files and 2,160
fork files: 167 upstream-only files, no fork-only files, and 475 common file
paths with differing blob contents. These are point-in-time branch snapshots,
not a permanent parity claim.

Treat BaaRai/ARTEX as the upstream source of record and the Interested-Deving-1896
repository as a stale downstream fork/continuation at the pinned commit above.
Do not merge the two codebases, vendor either tree, or assume the fork contains
the upstream security fixes. The LKFM adapter records the exact repository and
immutable commit used by an assessment. Any future fork synchronization or
source replacement is a separate change requiring a reviewed update plan and
its own authorization; this integration does not modify either ARTEX source
repository.
