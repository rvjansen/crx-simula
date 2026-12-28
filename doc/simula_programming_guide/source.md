# Appendix C. Building the Compiler from Source

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

Use this route if you plan to change the compiler. Install GNU Make, a C toolchain and a recent cREXX SDK. Put the SDK's binary directory on PATH. The build needs `rxc`, `rxas-boot`, `rxforge`, the static `rxfs` provider and `library.rxbin`. The [packaging workflow](../../.github/workflows/native.yml) identifies the SDKs used for testing.

```sh
git clone https://github.com/rvjansen/crx-simula.git
cd crx-simula
make
export PATH="$PWD:$PATH"
```

On Windows run these commands in Git Bash with the x64 Visual Studio tools configured. For the [installation check](installation.md#check-the-installation), return to `shop`. Keep the SDK on PATH when using a locally built driver. The [build notes](../../README.md#build-the-native-compiler-from-source) describe how to set SDK_BIN for a separate library directory.

---

[Previous](commands.md) · [Contents](README.md) · [Next — Index](index.md)
