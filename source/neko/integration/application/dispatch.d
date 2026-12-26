module neko.integration.application.dispatch;
import neko.integration.domain.dispatch;
import neko.integration.ports.dispatch;

/// Single-owner coordinator. Cross-domain traffic is intentionally unsupported.
final class DispatchCoordinator {
    private Scope localScope;
    private DispatchPolicy policy;
    private DeliveryPort delivery;

    this(Scope scope_, DispatchPolicy policy, DeliveryPort delivery) @safe {
        this.localScope = scope_;
        this.policy = policy;
        this.delivery = delivery;
    }

    DispatchOutcome dispatch(TrustedContext caller, DispatchRequest request) @safe {
        if (!localScope.valid || !validRequest(request) || caller.principal.length == 0)
            return DispatchOutcome.invalid;
        if (caller.tenant != localScope.tenant || request.tenant != localScope.tenant ||
            caller.securityDomain != localScope.securityDomain ||
            request.securityDomain != localScope.securityDomain)
            return DispatchOutcome.scopeMismatch;
        if (policy is null) return DispatchOutcome.denied;
        try {
            if (!policy.permits(caller, request)) return DispatchOutcome.denied;
        } catch (Exception) {
            return DispatchOutcome.denied;
        }
        if (delivery is null) return DispatchOutcome.unavailable;
        try {
            return delivery.deliver(request) ? DispatchOutcome.accepted : DispatchOutcome.indeterminate;
        } catch (Exception) {
            // A timeout/failure does not establish that no remote effect occurred.
            return DispatchOutcome.indeterminate;
        }
    }
}

version(unittest) {
    private final class TestPolicy : DispatchPolicy {
        bool allow;
        bool fail;
        bool permits(TrustedContext caller, DispatchRequest request) @safe {
            if (fail) throw new Exception("policy unavailable");
            return allow;
        }
    }
    private final class TestDelivery : DeliveryPort {
        int calls;
        bool confirm = true;
        bool fail;
        bool deliver(DispatchRequest request) @safe {
            ++calls;
            if (fail) throw new Exception("ambiguous response");
            return confirm;
        }
    }
}
unittest {
    auto policy = new TestPolicy;
    auto delivery = new TestDelivery;
    auto scope_ = Scope("tenant-a", "restricted");
    auto service = new DispatchCoordinator(scope_, policy, delivery);
    auto caller = TrustedContext("alice", "tenant-a", "restricted");
    auto request = DispatchRequest(RequestId.fromValue("0001"), Transport.rest,
        "tenant-a", "restricted", "catalog", "read", "");
    assert(service.dispatch(caller, request) == DispatchOutcome.denied);
    policy.allow = true;
    policy.fail = true;
    assert(service.dispatch(caller, request) == DispatchOutcome.denied);
    policy.fail = false;
    assert(new DispatchCoordinator(scope_, null, delivery).dispatch(caller, request) == DispatchOutcome.denied);
    auto wrong = request;
    wrong.securityDomain = "open";
    assert(service.dispatch(caller, wrong) == DispatchOutcome.scopeMismatch);
    wrong = request;
    wrong.tenant = "tenant-b";
    assert(service.dispatch(caller, wrong) == DispatchOutcome.scopeMismatch);
    wrong = request;
    wrong.transport = cast(Transport) 99;
    assert(service.dispatch(caller, wrong) == DispatchOutcome.invalid);
    assert(service.dispatch(TrustedContext.init, request) == DispatchOutcome.invalid);
    assert(service.dispatch(caller, DispatchRequest.init) == DispatchOutcome.invalid);
    assert(delivery.calls == 0);
    foreach (transport; [Transport.rest, Transport.eventBus, Transport.odata]) {
        request.transport = transport;
        assert(service.dispatch(caller, request) == DispatchOutcome.accepted);
    }
    assert(delivery.calls == 3);
    delivery.confirm = false;
    assert(service.dispatch(caller, request) == DispatchOutcome.indeterminate);
    delivery.fail = true;
    assert(service.dispatch(caller, request) == DispatchOutcome.indeterminate);
    assert(new DispatchCoordinator(scope_, policy, null).dispatch(caller, request) == DispatchOutcome.unavailable);
}
