# Replacing a dependency in a test

Rules for [SKILL.md](SKILL.md). A **fake** is any stand-in for a dependency: a recording object, an in-memory version, a canned response. In a test, a fake goes only at a **seam** that the user has confirmed.

## Where a fake is allowed

Replace things that sit outside the system you are building and that a test cannot control:

*   a network service, such as a payment provider, a mail service or another team's API;
*   the clock and the random number generator;
*   a database, when a real one cannot run in the test (prefer a real test database when it can);
*   the file system, when a real temporary directory is not enough.

Do not replace things you own: your own modules, classes and functions, or anything that the unit calls as part of its own job. A test that fakes its own collaborators checks the wiring, not the behavior, and fails whenever the wiring changes (see the coupled-to-internals test in [tests.md](tests.md)).

## Keep a fake honest

A fake that drifts from the real thing makes a green test mean nothing. For each fake:

*   **Give it the real thing's behavior, not just its return value.** If the real service rejects an empty address, the fake rejects it too.
*   **Check it against the real thing once.** Run the same few calls against the fake and the real service, or against recorded real responses, and compare. Do this when the fake is written and again when the real interface changes.
*   **Fail loudly on what it does not support.** A fake that quietly accepts a call the real service would refuse hides the bug.
*   **Keep it small.** The more logic a fake holds, the more there is to get wrong. If a fake needs its own tests, use the real dependency or a simpler seam.

## Design the code so that a seam is easy to use

At a boundary, shape the interface so that a fake is simple.

**Pass the dependency in** instead of creating it inside the unit:

```text
# easy to replace in a test
function process_payment(order, payment_client):
    return payment_client.charge(order.total)

# hard to replace: the unit builds its own client and reads its own credentials
function process_payment(order):
    client = new payment client using the environment's secret key
    return client.charge(order.total)
```

**Prefer one function for each external operation** over one generic function that takes a path and options:

```text
# each fake returns one shape, with no branching in the test
api = { get_user(id), get_orders(user_id), create_order(data) }

# a fake of this has to branch on the path, so it grows a second implementation
api = { fetch(path, options) }
```

With one function per operation, a test shows at a glance which operations it uses, and each fake returns one kind of answer.
