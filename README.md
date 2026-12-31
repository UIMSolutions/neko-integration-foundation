# Neko Integration Foundation

Transport-independent coordination for REST, event bus and OData V4. Initial 0.1.0 development baseline, not a released broker or secure transport.

```sh
dub build --compiler=ldc2
dub test --compiler=ldc2
python3 tools/check_architecture.py
```

DUB resolves UIM Foundation core 0.2.0; prepare a trusted dependency cache for disconnected builds. Runtime core does not use a network. The coordinator accepts a trusted ingress context, checks exact tenant/domain scope, requires explicit current authorization, and invokes an injected delivery adapter only on approval. Unknown outcomes are not automatically retried. IDs reuse UIM typed identifiers and preserve opaque text.

No executable or public listener is provided. A production adapter must authenticate ingress, validate payload/size and registered target/operation, enforce policy at destination, enforce TLS and replay/idempotency controls where required, and audit decisions. Do not construct trusted context from client headers or JSON. Cross-security-domain transfer remains exclusively with the existing approved platform transfer path; this library rejects mismatches. No security certification or exactly-once delivery is claimed.

See [ADR-001](docs/adr-001.md), [ecosystem baseline](docs/ecosystem-baseline.md), [NAF](naf.md) and [UML](uml.md).

## Consumer offsets

ConsumerProgress extracts the consumer offset model from
[uim-infrastructure Kafka](https://github.com/UIMSolutions/uim-infrastructure/tree/559581a8478a9d75052933589238490d9789b9ba/kafka).
Use a structured ConsumerPartition key, a trusted scope and independently
observed next positions. The old in-memory repository synthesized a log end
equal to the commit. Import such observations with unknown logEnd (-1)
until the adapter supplies a real value. Check the return value of tryLag.

canAdvance checks only monotonic position bounds on the same partition.
Initialization, resets, retention gaps, ordered processing, authorization,
worker fencing and durable atomic commits remain adapter responsibilities.
No delivery outcome triggers an automatic commit.
