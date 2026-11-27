`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"

`include "dut_if.sv"
`include "lib_test.sv"
//`include "adc_dms_model.sv"

module top;
  // DUT interface instance
  dut_if dut_if_i();

  // DUT instance (full digital_top including i2c_slave + reg_block + fsm + datapath)
  digital_top dut (
    .reset_n     (dut_if_i.reset_n),
    .clk         (dut_if_i.clk),
    .sclk        (dut_if_i.sclk),
    .sdata       (dut_if_i.sdata),
    .adc_convert (dut_if_i.adc_convert),
    .adc_ready   (dut_if_i.adc_ready),
    .adc_q       (dut_if_i.adc_q)
  );

  // System clock generation: 2 ns period (500 MHz) per PracticasDUT.pdf
  initial begin
    dut_if_i.clk = 1'b0;
    forever #1ns dut_if_i.clk = ~dut_if_i.clk;
  end

  // Reset sequence (active-low) and idle default inputs
  initial begin
    dut_if_i.reset_n   = 1'b0;
    dut_if_i.adc_ready = 1'b0;
    dut_if_i.adc_q     = 8'h00;
    dut_if_i.sda_drive = 1'b0;
    dut_if_i.scl_drive = 1'b0;
    dut_if_i.sda_val   = 1'b1;
    dut_if_i.scl_val   = 1'b1;

    #20ns;
    dut_if_i.reset_n   = 1'b1;
  end

  // Waveform dump, UVM config_db registration, and UVM entry point
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
    $shm_open("waves.shm");
    $shm_probe("ASM");

    uvm_config_db#(virtual dut_if)::set(null, "*", "dut_if", dut_if_i);
    run_test(); // +UVM_TESTNAME=test_dummy
  end

endmodule : top
