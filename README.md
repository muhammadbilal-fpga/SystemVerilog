# SystemVerilog

## Run the ALU testbench

On Ubuntu with Vivado 2024.2, open a terminal in this repository and set up the Vivado environment (adjust the installation path):

```bash
source /path/to/Vivado/2024.2/settings64.sh
xvlog -sv simple_alu/src/simple_alu.sv simple_alu/tb/simple_alu_tb.sv
xelab simple_alu_tb -s simple_alu_sim
xsim simple_alu_sim -runall
```

A successful run prints `PASS: 12 checks completed`. Simulation output and logs are generated in the current directory.

For an explanation of the ALU and testbench, see [How to Build a Self-Checking SystemVerilog Testbench](https://muhammadbilal-fpga.github.io/blog/posts/self-checking-systemverilog-testbench/).
