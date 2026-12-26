module neko.integration.domain.dispatch;

import uim.foundation.core.datatypes.identifiers.typed : StringId;

alias RequestId = StringId!"NekoIntegrationRequest";

/// No URL or network address is accepted. An adapter resolves registered targets.
enum Transport { unspecified, rest, eventBus, odata }
enum DispatchOutcome { invalid, scopeMismatch, denied, unavailable, accepted, indeterminate }

/// Supplied only by an authenticated, trusted ingress adapter; not request JSON.
struct TrustedContext {
    string principal;
    string tenant;
    string securityDomain;
}
struct DispatchRequest {
    RequestId id;
    Transport transport;
    string tenant;
    string securityDomain;
    string target;
    string operation;
    string payload;
}
struct Scope {
    string tenant;
    string securityDomain;
    bool valid() const @safe { return tenant.length != 0 && securityDomain.length != 0; }
}
bool validRequest(const DispatchRequest request) @safe {
    return request.id.isAssigned && request.tenant.length != 0 &&
        request.securityDomain.length != 0 && request.target.length != 0 &&
        request.operation.length != 0 &&
        (request.transport == Transport.rest || request.transport == Transport.eventBus ||
         request.transport == Transport.odata);
}
