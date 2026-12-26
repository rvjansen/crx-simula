# Programming Guide examples

Run from the repository root with a built simc. The [Programming Guide](../../doc/simula_programming_guide/README.md) includes the complete instructions in Part Four.

| Job | Inputs and build order |
| --- | --- |
| [Daily report](../../doc/simula_programming_guide/driver.md) | batch.sim reads an order count followed by that many page counts. |
| [Character order](../../doc/simula_programming_guide/options.md) | Compile selection.sim with the four option sets. |
| [Pricing](../../doc/simula_programming_guide/members.md) | Compile tariff.sim to prices.smi, then rush.sim to urgent.smi, then quote.sim. |
| [Ordered tickets](../../doc/simula_programming_guide/sdk.md) | tickets.sim imports the SDK map and iterator. |
| [Two maps](../../doc/simula_programming_guide/integration.md) | Compile ../stringtreemap.sim to treemap.smi before compiling both.sim. |
| [Counter service](../../doc/simula_programming_guide/integration.md) | Compile desk.sim to desk.smi, then front.sim with that library. |

Run `sh examples/guide/check.sh` from the repository root to compile the nine listings in a temporary directory and compare their reports with the book. This check uses the base tools and leaves the installed library unchanged.
