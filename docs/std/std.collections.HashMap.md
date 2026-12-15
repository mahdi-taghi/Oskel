# std.collections.HashMap

`std.collections.HashMap` is a class module: one file, one public class.
The PascalCase file name is what makes `import std.collections.HashMap;`
bind the class itself instead of the module table (docs/language.md §18.6).

A hash map from scalar keys to arbitrary values.

  import std.collections.HashMap;

  let m = HashMap();
  m.put("b", 2).put("a", 1);
  m.get("a")     // 1
  m.has("b")     // true

Keys are type-tagged through `std.collections.key`, so `1` and `"1"` are
different keys. Only scalar keys are accepted; a container or class instance
raises a runtime error. Values may be any value, including `nil`.

The index is a native map from the encoded key to its slot. Removed slots
become tombstones and are compacted when they outnumber the live entries, so
a long-lived map does not grow without bound. Iteration follows insertion
order as an implementation detail; `LinkedHashMap` is the class that
guarantees it.

## Classes

### `HashMap`

A hash map with type-tagged scalar keys.

**Methods**

#### `init(): void`

Creates an empty map.

#### `put(key: any, value: any): HashMap`

Stores `value` under `key` and returns the map, for chaining.

#### `putIfAbsent(key: any, value: any): bool`

Inserts only when `key` is absent; answers whether it inserted.

#### `replace(key: any, value: any): bool`

Replaces an existing key; answers whether the key was present.

#### `putAll(other: any): HashMap`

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

Returns a copy of the keys in iteration order.

#### `values(): array`

Returns a copy of the values in key order.

#### `entries(): array`

Returns a copy of the `[key, value]` entries in key order.

#### `each(f: function): HashMap`

Calls `f(key, value)` for every entry.

#### `size(): int`

Returns how many entries the map holds.

#### `isEmpty(): bool`

True when the map holds no entries.

#### `clear(): HashMap`

Empties the map and returns it.

