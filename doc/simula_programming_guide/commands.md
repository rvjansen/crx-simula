# Appendix B. Compiler Command Summary

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

```text
simc [ options ] input-file [ output-file ]
simc --run [ options ] input-file [ output-file ] -- [ argument ... ]
```

Options precede the input. One or two leading hyphens are accepted. Use `--` before an input name beginning with a hyphen. With no output path, the driver normally uses the input directory and base name. Use explicit destinations in repeatable builds.

For the order of operations, output handling and completion status, see [Chapter 11](driver.md). For interactions between settings, see [Chapter 12](options.md). The two library interfaces are described in [Chapter 13](members.md) and [Chapter 14](sdk.md).

## Select one action

| Option | Product |
| --- | --- |
| `--rxas` or omitted | Assembly source with suffix `.rxas` |
| `--rxbin` | Assembled program with suffix `.rxbin` |
| `--run` | Assemble and execute. Append `--` after the filenames to [pass program arguments](running.md#pass-command-line-arguments). |
| `--native` | Host executable, with `.exe` on Windows |
| `--module` | Class or procedure member with suffix `.smi` |
| `--crexx` | [Export a Simula member](integration.md#call-simula-from-crexx) as a cREXX library with suffix `.rxbin` |
| `--relink` | Updated assembly from saved RXAS, normally `.linked.rxas` |
| `--help` | Installed driver's usage information |

## Select source and execution conventions

| Option | Use |
| --- | --- |
| `--lib directory` | Repeat for Simula members and application cREXX libraries. Search the working directory first, then these directories in order, then `SIMULA_PATH`. See [library search](members.md#search-several-libraries). |
| `--mode native` | Binary64 arithmetic, the default |
| `--mode decimal --digits n` | Decimal arithmetic with 1 to 1000 digits, default 34 |
| `--mode ibm370` | Experimental IBM hexadecimal arithmetic |
| `--charset unicode` or `--charset ebcdic` | Select CHARACTER operations |
| `--cards` | Keep the first 72 columns of source |
| `--sysin-cards` | Supply 80-column SYSIN images |
| `--ibm-scope` | Select IBM scope checks and lexical DETACH |
| `--ibm-labels` | Select IBM treatment of switch elements as default LABEL actuals |
| `--cim` | Enable long names and selected GNU Cim source conventions |

## Select [diagnostics](debugging.md)

| Option | Standard error output |
| --- | --- |
| `--trace` | Live event listing |
| `--trace=n` | Last n events on failure |
| `--trace=-n` | Live output after n assignments |
| `--symbdump` | Frames and object fields at exit |
| `--profile` | Execution counts by source site |

## Selected execution settings

| Setting | Effect |
| --- | --- |
| `SIMULA_GC_STATS=1` | Add the final storage report to standard output |
| `SIMULA_STORAGE_BYTES=n` | Set the budget for the BITS enquiry |
| `SIMULA_HOST_LINES=1` | Use physical line lengths and lookahead for plain named INFILE input |
| `SIMULA_PARM` | Supply fields for the optional PARM operation |

Set these in the environment of the running program. With `--run` the child inherits the driver's environment. In IBM mode the driver can [read in-stream source and GO data](migration.md#run-a-job-deck-directly) from a single deck. It does not execute JCL.

---

[Previous](answers.md) · [Contents](README.md) · [Next — Appendix C. Building, Testing and Distributing the Compiler](source.md)
