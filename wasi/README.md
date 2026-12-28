# Simula 67 for WebAssembly

Open **simula.html** directly in a modern browser. Choose an example, edit
the source and select **Compile & run**. Processing stays in a local worker.
Use **Stop** to interrupt it. **New** starts a blank program. **Open file**
loads a local UTF-8 Simula source. Edit the filename and choose **Download**
(⌘S or Ctrl+S) to save a .sim copy. Download before reloading or closing
the page. The editor keeps changes in memory only.
The browser limits output from each stage to 32 MiB.

## Command line

With Wasmtime installed, run this from the extracted directory in Windows
Command Prompt or a POSIX shell. Use a fresh output filename.

```sh
wasmtime simc.wasm < examples/recursive.sim > program.rxas && wasmtime simrun.wasm < program.rxas
```

Expected output is `5040/7`. The first command compiles Simula to RXAS.
It writes diagnostics to the same stream on failure. The second command
assembles RXAS in memory and executes it using cREXX rxlean and the bundled
standard library. Neither module needs directory access.

This edition supports self-contained programs. Standard input carries the
source or assembly, so no additional input is available to the running
program. External files, cREXX imports, native plugins, external libraries,
card conversion and native linking require the native distribution.
