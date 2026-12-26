module neko.integration.ports.dispatch;
import neko.integration.domain.dispatch;

/// Adapter to the existing authoritative policy service; absence is denial.
interface DispatchPolicy {
    bool permits(TrustedContext context, DispatchRequest request) @safe;
}
/// Trusted adapter resolves a configured service; validates transport and scope,
/// enforces authorization at destination, and never treats a request ID as proof.
interface DeliveryPort {
    /// True only when the adapter has positively confirmed acceptance.
    bool deliver(DispatchRequest request) @safe;
}
