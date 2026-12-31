// SPDX-License-Identifier: Apache-2.0
// Adapted from uim-infrastructure Kafka consumer groups, Ozan Nurettin Süel.
module neko.integration.domain.offsets;

import neko.integration.domain.dispatch : Scope;

@safe:

/// Keep each field separate when persisting this key, including the broker ID.
struct ConsumerPartition {
    Scope owner;
    string broker;
    string group;
    string topic;
    uint partition;

    bool valid() const {
        return owner.valid && broker.length && group.length && topic.length;
    }
}

/// Positions refer to the next record. Unknown positions are never reported as zero lag.
struct ConsumerProgress {
    ConsumerPartition key;
    long committed = -1;
    long logEnd = -1;

    bool tryLag(const Scope expected, out long lag) const {
        lag = -1;
        if (!key.valid || key.owner != expected || committed < 0 || logEnd < committed)
            return false;
        lag = logEnd - committed;
        return true;
    }

    /// Check a proposed commit against a trusted snapshot after processing.
    /// The caller still authorizes, fences stale workers and commits atomically.
    bool canAdvance(const ConsumerPartition target, long next) const {
        return key.valid && key == target && committed >= 0 &&
            next > committed && next <= logEnd;
    }
}

unittest {
    auto owner = Scope("tenant", "zone");
    auto key = ConsumerPartition(owner, "cluster", "a|b", "c", 2);
    auto snapshot = ConsumerProgress(key);
    long lag;
    assert(!snapshot.tryLag(owner, lag) && lag == -1);
    snapshot.committed = 4;
    assert(!snapshot.tryLag(owner, lag));
    snapshot.logEnd = 9;
    assert(snapshot.tryLag(owner, lag) && lag == 5);
    assert(snapshot.canAdvance(key, 9));
    foreach (n; [-1L, 3L, 4L, 10L])
        assert(!snapshot.canAdvance(key, n));
    auto other = ConsumerPartition(owner, "cluster", "a", "b|c", 2);
    assert(!snapshot.canAdvance(other, 5));
    other = key;
    other.partition++;
    assert(!snapshot.canAdvance(other, 5));
    foreach (foreign; [Scope("other", "zone"), Scope("tenant", "other"), Scope.init]) {
        other = key;
        other.owner = foreign;
        assert(!snapshot.tryLag(foreign, lag) && lag == -1);
        assert(!snapshot.canAdvance(other, 5));
    }
    snapshot.logEnd = 3;
    assert(!snapshot.tryLag(owner, lag));
    snapshot.logEnd = 4;
    assert(snapshot.tryLag(owner, lag) && lag == 0);
    snapshot.committed = 0;
    snapshot.logEnd = long.max;
    assert(snapshot.tryLag(owner, lag) && lag == long.max);
}
