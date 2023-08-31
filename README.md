# dsp-wrappers


## About

This repository contains a collection of DSP wrappers written in Verilog that inffer/instantiate DSP primitives to implement different arithmetic operations such as multiply, add, multiply and add over various field sizes such as 24/32/64 bits.


## Operations implemented

The main operations implemented are used as part of different Montogomery Modular Multipliers over the 
BLS12-381 curve.

All operations are implemented over 24/32/64 bits. The module files available in the design_sources folder
have intuitive names to show the bit size of the operations implemented.

The operations implemented are the following:
- [ ] addsub384 - Adder/Subtracter module that adds/subtracts two 384bit numbers(one input signal is used
to select the desired operation)
- [ ] add24/32 - Adder that adds two 24/32bit numbers. Carry in input is bypassed instead of registerd so
that the output can be recalculated in one extra cycle if carry in changes (in case of a cascaded adder)
- [ ] mult24x24/32x32/64x64 - Pipelined Multiplier that multiplies two numbers over 24/32/64 bits
- [ ] madd24/32/64 - Pipelined Multiply and Add module that executes S=AxB+C for numbers of sizes 24/32/64
- [ ] maddcarry24/32/64 - Pipelined Multiply and Add with Carry accumulator that executes {Carry, S}=AxB+C+Carry
for numbers of sizes 24/32/64. The current produced carry is registered and used in the following operation
- [ ] mult384x24/32/64 - Assymetric multiplier for a 384bit number and a 24/32/64 number. This is used to perform the parallel multiplication of a single row in a 384x384 multiplication over a single word digit.
- [ ] karatsuba32/64 - A classic karatsuba multiplier for 32/64 inputs used as refference for comparison.
We are using the use_dsp flag to let Vivado automatically implement the modules using DSPs.

