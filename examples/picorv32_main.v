// Example top for a NEW implementation of upstream PicoRV32.
// Uses upstream default parameters; configure these for your SoC.
// Compile together with upstream picorv32.v, preserving its license header.
`timescale 1ns / 1ps
module picorv32_main(clk, resetn, trap, mem_valid, mem_instr,
     mem_ready, mem_addr, mem_wdata, mem_wstrb, mem_rdata, mem_la_read,
     mem_la_write, mem_la_addr, mem_la_wdata, mem_la_wstrb, pcpi_valid,
     pcpi_insn, pcpi_rs1, pcpi_rs2, pcpi_wr, pcpi_rd, pcpi_wait,
     pcpi_ready, irq, eoi, trace_valid, trace_data);
  input clk, resetn, mem_ready, pcpi_wr, pcpi_wait, pcpi_ready;
  input [31:0] mem_rdata, pcpi_rd, irq;
  output trap, mem_valid, mem_instr, mem_la_read, mem_la_write,
       pcpi_valid, trace_valid;
  output [31:0] mem_addr, mem_wdata, mem_la_addr, mem_la_wdata,
       pcpi_insn, pcpi_rs1, pcpi_rs2, eoi;
  output [3:0] mem_wstrb, mem_la_wstrb;
  output [35:0] trace_data;

  picorv32 core (
    .clk(clk),
    .resetn(resetn),
    .trap(trap),
    .mem_valid(mem_valid),
    .mem_instr(mem_instr),
    .mem_ready(mem_ready),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_wstrb(mem_wstrb),
    .mem_rdata(mem_rdata),
    .mem_la_read(mem_la_read),
    .mem_la_write(mem_la_write),
    .mem_la_addr(mem_la_addr),
    .mem_la_wdata(mem_la_wdata),
    .mem_la_wstrb(mem_la_wstrb),
    .pcpi_valid(pcpi_valid),
    .pcpi_insn(pcpi_insn),
    .pcpi_rs1(pcpi_rs1),
    .pcpi_rs2(pcpi_rs2),
    .pcpi_wr(pcpi_wr),
    .pcpi_rd(pcpi_rd),
    .pcpi_wait(pcpi_wait),
    .pcpi_ready(pcpi_ready),
    .irq(irq),
    .eoi(eoi),
    .trace_valid(trace_valid),
    .trace_data(trace_data)
  );
endmodule
