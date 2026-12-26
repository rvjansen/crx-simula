# StringTreeMap in Simula

[The class library](../examples/stringtreemap.sim) stores TEXT keys
and values in an AVL tree. It works independently of cREXX classlib.
Build it once for the arithmetic mode and identifier rules of your client.

```sh
make
./simc --module examples/stringtreemap.sim build/treemap.smi
./simc --lib build --run tests/crexxmap.sim build/map.rxbin
```

The [comparison program](../tests/crexxmap.sim) imports both libraries.
For a Simula-only client, use just the ordinary class import.

```simula
external class StringTreeMap=treemap;
begin
    ref(StringTreeMap) m;
    ref(MapKeys) it;
    m :- new StringTreeMap;
    m.put("b","two");
    m.put("a","one");
    it :- m.iterator;
    while it.hasNext = 1 do begin
        outtext(m.get(it.next));
        outimage
    end
end
```

## Operations

| Call | Result |
| --- | --- |
| `put(key,item)` | 0 for an insertion or change, 4 for an unchanged entry |
| `get(key)` | A copy of the value, or NOTEXT when absent |
| `containsKey(key)` | 1 when present, 0 otherwise. Use this to distinguish an empty value from an absent key. |
| `remove(key)` | 0 on removal, 4 when absent |
| `size` | Number of entries |
| `firstKey`, `lastKey` | Copy of the smallest or largest key, or NOTEXT for an empty map |
| `toString` | Entries in key order, for example `{a=one, b=two}` |
| `iterator` | A snapshot of the keys in ascending order |
| `free` | Drops the tree and returns 0. The map can be reused. |

The iterator's `hasNext` returns 1 or 0. Its `next` returns a copy of
the next key or NOTEXT at the end. Calling `close` advances to the end
and returns 0. Changes to the map leave existing snapshots intact.

Insertion copies the caller's TEXT. Ordering uses Simula TEXT comparisons.
The library exports the helper classes `MapKeys` and `MapAVLNode` alongside
`StringTreeMap`. Treat the tree nodes and fields as implementation details.
The Simula API covers scalar operations and key iteration. SDK methods
that return arrays or sets are outside this implementation.

## Comparison

The test checks the two implementations side by side, including updates,
empty strings, copying, missing keys and iterator snapshots. It also
checks stored heights and the AVL balance condition after each of 97
shuffled insertions and deletions.

Run the benchmark with the cREXX SDK on PATH and GNU Make installed.
Peak memory measurement uses macOS `/usr/bin/time -l` or GNU
`/usr/bin/time` on Linux (the `time` package).

```sh
tests/treemap-bench --count 10000 --runs 5
```

The [launcher](../tests/treemap-bench) builds the compiler and runner
and cleans up the temporary directory. The [cREXX runner](../tests/treemap-bench.crexx)
swaps only the import line in
[one workload](../tests/treemap-bench.sim). Each fresh RXVM process
inserts 10,000 ascending fixed-width keys, looks them up in reverse
order and removes the odd keys. The runner verifies the lookup count
and remaining size. It excludes compilation, warms up each program
once and alternates execution order.

| Implementation | Median elapsed | Median peak RSS |
| --- | ---: | ---: |
| Simula | 0.5819 s | 103.52 MiB |
| cREXX classlib | 0.1104 s | 29.81 MiB |

These are five-run medians on macOS arm64 with native arithmetic.
Elapsed time includes the timing command and VM startup. Peak resident memory covers the
whole process, including the VM, code, TEXT storage and collector.
These figures describe this workload and do not isolate per-node costs.
