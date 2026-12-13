# Collections

`std.collections` has two halves:

- **Free functions** over arrays and maps (`map`, `filter`, `groupBy`,
  `sortBy`, ...). They return a new value and never mutate their input. They
  are described in `docs/language.md` §10 and in the module's own comments.
- **Stateful collection classes** that keep their contents between calls. They
  live in their own PascalCase class modules (§18.6), so a program can import
  one class without loading the others:

  ```oskel
  import std.collections.Stack;       // Stack(...)
  import std.collections.Set;         // Set(...)
  import std.collections.*;           // every class and free function
  ```

  The grouped facade `std.collections` re-exports `Stack`, `Queue`, `Deque`,
  `PriorityQueue` and `Set`, so `import std.collections.*;` also makes them
  available unqualified.

Everything here is plain Oskel over arrays and maps. There is no new runtime
type, opcode or builtin, so the VM, a native binary (`oskel build`) and a
WebAssembly module behave identically. The shared fixture
`tests/native_build_collections_stateful.oskl` compares the three engines.

## `Stack`

Last-in, first-out.

| Method | Result |
| --- | --- |
| `push(value)` | Adds on top and returns the stack, so calls chain. |
| `pop()` | Removes and returns the top element; raises when empty. |
| `peek()` | Returns the top element without removing it; raises when empty. |
| `isEmpty()` | `true` when the stack holds no element. |
| `size()` | The number of elements. |
| `clear()` | Removes every element. |
| `toArray()` | A shallow copy, bottom first. |

```oskel
let s = Stack();
s.push(1).push(2);
s.pop();    // 2
s.peek();   // 1
```

## `Queue`

First-in, first-out. The consumed prefix is compacted once it passes half the
backing array, so a long-lived queue does not keep removed elements alive.

| Method | Result |
| --- | --- |
| `enqueue(value)` | Appends and returns the queue. |
| `dequeue()` | Removes and returns the front element; raises when empty. |
| `peek()` | Returns the front element without removing it; raises when empty. |
| `isEmpty()`, `size()`, `clear()` | The same shape as `Stack`. |
| `toArray()` | A shallow copy of the live elements, front first. |

## `Deque`

A double-ended queue. `pushFront`/`popFront` work at the front and
`pushBack`/`popBack` at the back, so one class is a stack or a queue.

| Method | Result |
| --- | --- |
| `pushFront(value)`, `pushBack(value)` | Insert at that end and return the deque. |
| `popFront()`, `popBack()` | Remove and return that end; raise when empty. |
| `peekFront()`, `peekBack()` | Read that end without removing it. |
| `isEmpty()`, `size()`, `clear()` | The same shape as `Stack`. |
| `toArray()` | A shallow copy, front first. |

## `PriorityQueue`

A binary heap ordered by a caller-supplied comparator. `less(a, b)` must answer
`true` when `a` should leave the queue before `b`:

```oskel
let minHeap = PriorityQueue((a, b) => a < b);
let maxHeap = PriorityQueue((a, b) => a > b);
```

| Method | Result |
| --- | --- |
| `push(value)` | Inserts and returns the queue. |
| `pop()` | Removes and returns the highest-priority element; raises when empty. |
| `peek()` | Returns the highest-priority element without removing it. |
| `isEmpty()`, `size()`, `clear()` | The same shape as `Stack`. |
| `toArray()` | A shallow copy in heap order; `pop` is the ordered consumer. |

## `Set`

A set over typed map keys. `1`, `"1"`, `true`, `nil` and `1.5` are five
different members, and iteration follows insertion order. The backing map is
the same typed-key map described in `docs/language.md` §10.

| Method | Result |
| --- | --- |
| `add(value)` | Adds and returns the set. |
| `has(value)` | `true` when the value is a member. |
| `remove(value)` | Removes and answers whether it was a member. |
| `size()`, `isEmpty()`, `clear()` | The same shape as `Stack`. |
| `toArray()` | The members in insertion order. |
| `union(other)` | A new set with the members of both. |
| `intersection(other)` | A new set with the common members. |
| `difference(other)` | A new set with the members of this set that `other` lacks. |
| `isSubsetOf(other)` | `true` when every member is also in `other`. |

```oskel
let seen = Set();
seen.add(1).add("1").add(true);
seen.size();        // 3
seen.has("1");      // true
seen.toArray();     // [1, "1", true]
```

## Choosing between a class and a free function

Use a free function (`map`, `filter`, `groupBy`, ...) for a one-shot
transformation of an existing array or map. Use a class when the collection is
a piece of program state that grows and shrinks over time -- a work queue, a
depth-first stack, a priority scheduler or a membership set.
