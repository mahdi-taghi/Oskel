# std.collections.LinkedHashMap

`std.collections.LinkedHashMap` is a class module: one file, one public
class. The PascalCase file name is what makes
`import std.collections.LinkedHashMap;` bind the class itself instead of
the module table (docs/language.md §18.6).

A hash map that guarantees insertion order.

  import std.collections.LinkedHashMap;

  let m = LinkedHashMap();
  m.put("b", 2).put("a", 1).put("c", 3);
  m.keys()       // ["b", "a", "c"]

It has the `HashMap` surface: type-tagged scalar keys, `put`, `get`,
`getOr`, `has`, `remove`, `putIfAbsent`, `replace`, `putAll`, `keys`,
`values`, `entries`, `size`, `isEmpty`, `clear` and `each`.

## Classes

### `LinkedHashMap`

A hash map with guaranteed insertion order.

**Methods**

#### `init(): void`

Creates an empty map.

#### `put(key: any, value: any): LinkedHashMap`

Stores `value` under `key` and returns the map, for chaining.

#### `putIfAbsent(key: any, value: any): bool`

Inserts only when `key` is absent; answers whether it inserted.

#### `replace(key: any, value: any): bool`

Replaces an existing key; answers whether the key was present.

#### `putAll(other: any): LinkedHashMap`

Copies every entry of `other` into this map and returns the map.

#### `get(key: any): any`

Returns the value under `key`, or `nil` when absent.

#### `getOr(key: any, fallback: any): any`

Returns the value under `key`, or `fallback` when absent.

#### `has(key: any): bool`

True when `key` is present.

#### `containsKey(key: any): bool`

Alias of `has`, for callers used to `Map.containsKey`.

#### `containsValue(value: any): bool`

True when some entry holds `value`.

#### `remove(key: any): bool`

Removes `key`; returns whether it was present.

#### `keys(): array`

Returns a copy of the keys in insertion order.

#### `values(): array`

Returns a copy of the values in insertion order.

#### `entries(): array`

Returns a copy of the `[key, value]` entries in insertion order.

#### `each(f: function): LinkedHashMap`

Calls `f(key, value)` for every entry in insertion order.

#### `size(): int`

Returns how many entries the map holds.

#### `isEmpty(): bool`

True when the map holds no entries.

#### `clear(): LinkedHashMap`

Empties the map and returns it.

