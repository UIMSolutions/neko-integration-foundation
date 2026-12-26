# Ecosystem baseline (2026-12-26)

GitHub default-branch README, manifests and latest published release endpoints were inspected. Relevant source trees and selected event, connectivity, transfer and identifier implementations were inspected.

| Component | Latest release | Ownership / reuse |
|---|---|---|
| uim-foundation | v0.2.0 | Typed identifiers, clocks, errors; pin core only |
| uim-framework | v26.12.3 | HTTP/service adapters, local Observer-backed dispatcher; do not recreate |
| uim-domains | v0.2.1 | Event mesh, topic/queue/message and connectivity domain models; do not recreate |
| uim-developer | no published latest | Development tooling, not runtime |
| neko-platform | v0.1.0 | Runtime, domain transfer policy, platform service registry |
| neko-erp | no published latest | Existing persisted outbox, EventWriter/Handler/Dispatcher; preserve |
| neko-data-foundation | no published latest | Data contracts, catalog, classification |
| neko-ai-foundation | no published latest | AI responsibilities documented, no runtime yet |
| neko-security-foundation | no published latest | No usable runtime API on inspected main; external mandatory policy port |
| neko-integration-foundation | no published latest | Integration coordination |
| neko-edge-foundation | no published latest | Connectivity lifecycle, synchronization coordination |
| neko-workspace | no published latest | Application, no foundation dependency |
| vibe-odata | v0.0.1 | OData protocol implementation; main is newer experimental scaffold |
| vibe-desktop | v0.0.2 | Desktop adapter, package currently vibe-webview |
| cloud-pfm | repository renamed/redirected | Not a runtime dependency; release not verified |

No Foundation depends on platform, ERP or a sibling. Later adapters may depend on released UIM Framework (26.12.3), vibe.d (0.10.7+ compatible series), vibe-odata and Neko Security/Integration when published and tested. Edge may depend on Integration, never the reverse. No speculative imports or duplicate protocols. The main sources and release APIs differ; revisit before selecting adapter versions.

## Subsequent ownership cross-check before merge

Additional active applications and legacy libraries inspected at repository/root-tree level:
- Neko Projects v0.1.0; Neko EAM, Neko Grundschutz, Neko Services (no latest release returned); Neko SME Manager root could not be retrieved. Applications remain consumers, not dependencies.
- Neko Services already has connectivity management, destination checks, health checks and an events service. Reuse those service APIs via adapters instead of introducing a second service implementation.
- UIM Adapters has a connectivity HTTP destination adapter; UIM Protocols v0.0.1 contains AMQP; UIM Infrastructure v0.0.1 contains Kafka and OData components; UIM PaaS has a messagequeue component; UIM Platform v0.0.5 has integration-suite/destination/event components. Review implementation maturity and current releases before selecting an adapter. No new protocol or broker implementation here.
- UIM Base v26.1.1 contains legacy events; the maintained Framework dispatcher and Foundation observer are preferred; UIM Business is in migration. Neither is a new dependency.
- UIM Connectors, UIM Net, UIM Clouds, UIM IaaS, UIM Virtual, UIM Middlewares, UIM Clients and UIM Crypto were also identified; none returned a published latest release in this check. They are potential adapter inputs, not dependencies.
- This is a targeted dependency/ownership inventory, not an exhaustive audit of every historical UIM source file. Do not treat missing releases as an assurance that no tags or code exist.
