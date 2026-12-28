# About This Book

*Simula 67 Programming Guide* · [Contents](README.md) · [Index](index.md)

This book is for a programmer preparing, running and maintaining Simula 67 programs with **crx-simula**. You need to know how to save a text file and issue a command. You can learn the Simula notation from the examples. No prior knowledge of cREXX assembly or job control language is assumed.

## Reading alongside the examples

When you reach the printer queue, compare the way an order waits for service with the processes described by [Dahl and Nygaard (1966)](bibliography.md#dahl1966). If you are converting a card deck, use the guide by [Norsk Regnesentral (1983)](bibliography.md#nr1983) to identify which statements controlled the original job. The migration examples here show how to supply the same data to crx-simula.

## How to use this book

For a first reading, work through Parts One and Two in order. A print shop has three orders and one printer. You will first total the work, then find out how long the customers wait. The distinction matters. Two shops can print the same number of pages and give very different service.

For a program brought from an IBM installation, start with [Preparing a program](running.md) and [Converting a card program](migration.md). For an existing library, turn to [Combining separately compiled programs](libraries.md). For a wrong answer or a failed run, use [Problem determination](diagnosis.md).

For operating instructions, turn to Part Four. Start with [the compiler command](driver.md) or [option selection](options.md). To install a library, choose [Simula class images](members.md), [cREXX classes](sdk.md) or [a program combining both](integration.md). The [command summary](commands.md) provides a quick lookup.

The companion [Language Reference](../simula_language_reference/README.md) states the rules of the implementation. Links from the discussion lead to the relevant entries. The reference also distinguishes compatibility options from extensions.

## Conventions

A listing headed by a filename is a complete source file. Save it as UTF-8 without a byte order mark. The names given to files are suggestions unless the program opens a file by name. Commands assume the [installation and working directory](installation.md#the-shop-directory) described in Chapter 0. The compiler is on `PATH` and the current directory is `shop`.

For supplied programs, copy the required `.sim` files from the installation’s `examples` and `examples/guide` directories directly into `shop`. You can also save the listings there as you go. Some advanced examples use additional files from the [source repository](https://github.com/rvjansen/crx-simula). For commands that name files under `tests` or `examples/crexx`, copy those folders into `shop` with the same relative paths.

Examples use ordinary line input and native arithmetic unless an option is shown. Spaces in printed numeric fields are significant. A block marked as output shows what the program writes, without a shell prompt. Exercises have [worked answers](answers.md).

## The example problem

Three customers submit orders of four, two and one pages at times 0, 1 and 2. One page takes one minute. There is one printer. It finishes an order before starting the next and always takes the earliest waiting order. The clock initially reads zero.

Write down the three completion times before running the model. Keep this calculation. A result obtained independently of the program is one of the most useful aids in checking a simulation.

---

[Contents](README.md) · [Next — Chapter 0. Installing crx-Simula 67](installation.md)
