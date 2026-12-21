# Tests that are known to fail on Firo are listed in known_failures.txt and
# marked xfail, so CI stays green and catches new regressions. Once a listed
# test passes it shows as XPASS and should be removed from the list.
import os

import pytest

_here = os.path.dirname(__file__)

# Format: one node id per line, optionally followed by "  # reason".
KNOWN_FAILURES = {}
with open(os.path.join(_here, 'known_failures.txt')) as f:
    for line in f:
        nodeid, _, reason = line.partition('#')
        if nodeid.strip():
            KNOWN_FAILURES[nodeid.strip()] = (
                reason.strip() or 'known failure')


def pytest_collection_modifyitems(items):
    for item in items:
        reason = KNOWN_FAILURES.get(item.nodeid.split('tests/', 1)[-1])
        if reason:
            item.add_marker(pytest.mark.xfail(reason=reason, strict=False))
