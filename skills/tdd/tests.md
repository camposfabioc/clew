# Good and bad tests

Examples for [SKILL.md](SKILL.md). They are written as plain pseudocode because `tdd` names no language: read each one as "what is set up, what is called, what is checked".

## A good test

It runs the real code through the interface a caller uses and checks what the caller can see.

```text
test "a user can check out a cart that has items":
    cart = new cart
    cart.add(book, quantity 2)
    result = checkout(cart, a valid payment method)
    check result.status is "confirmed"
```

What makes it good:

*   It states a behavior, in the words of the domain.
*   It uses only the public interface, so a rewrite of `checkout` that keeps the behavior leaves the test alone.
*   It checks one thing. When it fails, the name says what is broken.

## A bad test: coupled to internals

```text
test "checkout calls the payment service":
    payment = a recording stand-in for the payment service
    checkout(cart, payment)
    check payment.charge was called once with cart.total
```

It checks how the work is done, not what comes out. Rename `charge` or batch two calls into one and it fails while the behavior is unchanged. Other signs of the same fault:

*   a stand-in for the unit's own collaborator, not for something outside the system;
*   a call to a private function;
*   an assertion on how many times, or in what order, something was called;
*   a name that says how, not what.

## A bad test: bypasses the interface to check

```text
test "creating a user saves a row":
    create_user(name "Alice")
    row = run the query "select * from users where name = 'Alice'"
    check row exists
```

It breaks if the storage changes, even when users still work. Check through the interface instead:

```text
test "a created user can be fetched":
    user = create_user(name "Alice")
    check get_user(user.id).name is "Alice"
```

## A bad test: tautological

```text
test "the total is the sum of the line items":
    items = [price 10, price 5]
    expected = sum of the prices in items       # the same computation as the code
    check calculate_total(items) is expected
```

The expected value is derived the way the code derives it, so the test passes whatever the code does. Use a value that comes from outside the code:

```text
test "the total is the sum of the line items":
    check calculate_total([price 10, price 5]) is 15
```

## A bad test: it cannot fail

```text
test "the report is generated":
    report = generate_report(data)
    check report is not empty or is empty     # true for every result
```

Ask of every test: which change to the code would turn this red? If none comes to mind, the test checks nothing.
