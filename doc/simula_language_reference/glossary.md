# Appendix B. Glossary

*Simula 67 Language Reference* · [Contents](README.md) · [Index](index.md)

**Activation.** One execution of a block or procedure, with its own local quantities. Two recursive calls have different activations.

**Actual parameter.** An expression, variable or other quantity supplied at a call. Its interpretation depends on the corresponding formal specification.

**Attribute.** A quantity declared at a class level and belonging to an object. Parameters of the class are included.

**Block.** A declaration environment and the statements executed within that environment.

**Class image.** A Simula library member containing declarations to be bound when a client is translated. Distinguish this use of image from a file image.

**Component.** An execution unit participating in quasi-parallel sequencing. A change of component can preserve a suspended chain of procedure calls.

**Connection.** The association established by INSPECT through which an object's attributes can be denoted directly.

**Designational expression.** An expression selecting a transfer destination, for example a label or a switch element.

**Event notice.** A scheduled occurrence of a process at a particular simulated time. The notice determines where the process stands in the sequencing set.

**Formal parameter.** A name in a procedure or class heading representing a quantity supplied by the caller.

**Frame, text.** The backing sequence of characters. Regions in the same frame can overlap. A text descriptor carries a cursor independently of other descriptors.

**Image, file.** The character region used to prepare an output record or examine an input record.

**Member.** A named unit of a Simula library. In this implementation a member is stored in a file with suffix `.smi`.

**Operation rule.** The sequence of statements associated with an object, including contributions of its prefix levels.

**Prefix.** The class whose declarations and operation rule are incorporated in a more specific class or a prefixed block.

**Qualification.** The class through which the attributes of an object reference are identified.

**Reference.** A value denoting an object or text region. Copying an object reference does not copy the object.

**Remote identifier.** An attribute selected through a reference, for example `order.pages`.

**RXAS.** The symbolic assembly language emitted by the compiler for the cREXX virtual machine.

**RXBIN.** An assembled bytecode image accepted by the cREXX runtime.

**Sequencing set.** The ordered event notices of a simulation, including the current process.

**Virtual match.** The applicable implementation of a virtual quantity for a particular object. Its selection can differ from ordinary attribute identification.

---

[Previous](limits.md) · [Contents](README.md) · [Next — Appendix C. The Common Base Language and crx-simula](comparison.md)
