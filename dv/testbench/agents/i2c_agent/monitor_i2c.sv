`ifndef _I2C_MON
`define _I2C_MON

class i2c_monitor extends uvm_monitor;
  `uvm_component_utils(i2c_monitor)

  uvm_analysis_port #(i2c_basic_tr) port;
  virtual dut_if                    dut_vif;
  cfg_i2c                           cfg;

  function new(string name = "i2c_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    port = new("port", this);
    if (!uvm_config_db#(cfg_i2c)::get(this, "", "i2c_cfg", cfg)) begin
      cfg = cfg_i2c::type_id::create("cfg");
    end
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get virtual interface 'dut_if' from uvm_config_db")
    end
  endfunction : connect_phase

  virtual task run_phase(uvm_phase phase);
    // Phase 1 skeleton: Phase 2 will capture bus frames passively in fork...join_none
  endtask : run_phase

endclass : i2c_monitor

`endif // _I2C_MON
