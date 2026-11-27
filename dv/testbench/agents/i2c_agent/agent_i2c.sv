`ifndef _I2C_AGT
`define _I2C_AGT

`include "cfg_i2c.sv"
`include "transaction_i2c.sv"
`include "monitor_i2c.sv"
`include "driver_i2c.sv"

class i2c_agent extends uvm_agent;
  `uvm_component_utils(i2c_agent)

  cfg_i2c                        cfg;
  i2c_driver                     drv;
  i2c_monitor                    mon;
  uvm_sequencer #(i2c_basic_tr)  seqr;

  function new(string name = "i2c_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(cfg_i2c)::get(this, "", "i2c_cfg", cfg)) begin
      cfg = cfg_i2c::type_id::create("cfg");
      uvm_config_db#(cfg_i2c)::set(this, "*", "i2c_cfg", cfg);
    end

    mon = i2c_monitor::type_id::create("mon", this);

    if (cfg.is_active == UVM_ACTIVE) begin
      drv  = i2c_driver::type_id::create("drv", this);
      seqr = uvm_sequencer#(i2c_basic_tr)::type_id::create("seqr", this);
    end
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
    end
  endfunction : connect_phase

  virtual task run_phase(uvm_phase phase);
  endtask : run_phase

endclass : i2c_agent

`endif // _I2C_AGT
