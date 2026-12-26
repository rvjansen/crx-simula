# System requirements

## Computer model

The 360/370 IBM Simula can be used on a 360 or 370[^models], with full
instruction set. The core storage should be less than 16,340 K bytes, and greater than
or equal to 128 K.

[^models]: And all subsequent models having the IBM Mainframe Instruction Set Architecture, like S370-XA, ESA/370, ESA/390 and Z/Architecture.

## Operating system

The system operates under any of the following operating systems: OS
(MFT, MVT, MVT with TSO) and their VS (VS1/VS2[^os]) counterparts, CMS, VM,
MTS, GUTS, MVS and TSS, and other operating systems that are compatible
with one of these. The system cannot operate under DOS or DOS/VSE.

[^os]: And MVS/SP, MVS/XA, MVS/ESA, OS/390, z/OS.

## Secondary storage

The compiler uses secondary storage for intermediate tables and
partially translated code. It will not need more direct access
secondary storage than three times the size of the source program.
