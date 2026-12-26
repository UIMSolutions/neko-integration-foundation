# NAF v4-aligned initial architecture notes
- Capability: controlled application integration within one tenant and security domain.
- Logical: trusted ingress → dispatch coordinator → policy and transport ports.
- Service: REST, event bus and OData are route categories, not implemented endpoints.
- Physical: library embedded in independently deployed application; outer adapter supplies network/persistence.
- Security: external authoritative policy; default deny; no cross-domain path.
- Verification: LDC build, unit tests and dependency direction check. Not a complete NAF product or accreditation.
