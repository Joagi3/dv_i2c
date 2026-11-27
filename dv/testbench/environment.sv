`ifndef _ENVIRONMENT
`define _ENVIRONMENT

`include "agent_i2c.sv"

class environment extends uvm_env;
  `uvm_component_utils(environment)

  i2c_agent      i2c_agt;
  cfg_i2c        i2c_cfg;
  virtual dut_if dut_vif;

  function new(string name = "environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(cfg_i2c)::get(this, "", "i2c_cfg", i2c_cfg)) begin
      i2c_cfg = cfg_i2c::type_id::create("i2c_cfg");
    end
    uvm_config_db#(cfg_i2c)::set(this, "i2c_agt*", "i2c_cfg", i2c_cfg);

    i2c_agt = i2c_agent::type_id::create("i2c_agt", this);
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get virtual interface 'dut_if' from uvm_config_db")
    end
  endfunction : connect_phase

endclass : environment

`endif // _ENVIRONMENT
