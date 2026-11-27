`ifndef _BASE_TEST
`define _BASE_TEST

`include "environment.sv"

class base_test extends uvm_test;
  `uvm_component_utils(base_test)

  environment env;

  function new(string name = "base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = environment::type_id::create("env", this);
  endfunction : build_phase

  // Wait until active-low chip reset is released
  virtual task wait_unreset();
    if (env.dut_vif == null) begin
      `uvm_fatal(get_type_name(), "env.dut_vif is null in wait_unreset()")
    end
    wait (env.dut_vif.reset_n === 1'b1);
    @(posedge env.dut_vif.clk);
    `uvm_info(get_type_name(), "Chip reset released (reset_n == 1)", UVM_MEDIUM)
  endtask : wait_unreset

endclass : base_test

`endif // _BASE_TEST
