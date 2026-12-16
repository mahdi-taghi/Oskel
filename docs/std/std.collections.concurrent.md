# std.collections.concurrent

`std.collections.concurrent` is the thread-safe collection facade.

  import std.collections.concurrent as concurrent;

  let m = concurrent.ConcurrentMap();
  let h = concurrent.ConcurrentHashMap();
  let q = concurrent.BlockingQueue(16);

It is deliberately separate from `std.collections`: these classes import
`std.thread`, so importing this facade makes the program a hosted one. A
program that only needs the portable collections keeps importing
`std.collections` and still builds freestanding and for WebAssembly.

## Constants and variables

### `ConcurrentMap`

let

A mutex-protected map.

### `ConcurrentHashMap`

let

The conventional `ConcurrentHashMap` spelling of `ConcurrentMap`.

### `BlockingQueue`

let

A blocking FIFO queue with an optional capacity.

