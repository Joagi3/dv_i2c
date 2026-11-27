`ifndef _I2C_DRV
`define _I2C_DRV

class i2c_driver extends uvm_driver #(i2c_basic_tr);
  `uvm_component_utils(i2c_driver)

  virtual dut_if dut_vif;
  cfg_i2c        cfg;
  int unsigned   period_ns = 5000; // Half-period of SCL (updated from cfg_i2c)

  function new(string name = "i2c_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(cfg_i2c)::get(this, "", "i2c_cfg", cfg)) begin
      cfg = cfg_i2c::type_id::create("cfg");
    end
    period_ns = cfg.half_period_ns;
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif)) begin
      `uvm_fatal(get_type_name(), "Failed to get virtual interface 'dut_if' from uvm_config_db")
    end
  endfunction : connect_phase

  virtual task run_phase(uvm_phase phase);
    // Phase 1 skeleton: keep I2C lines released (bus idle = HIGH via pull-up)
    dut_vif.sda_drive = 1'b0;
    dut_vif.scl_drive = 1'b0;
    dut_vif.sda_val   = 1'b1;
    dut_vif.scl_val   = 1'b1;
    // Phase 2 will drive transactions received from seq_item_port
  endtask : run_phase

  // Phase 2 physical protocol primitives (compilable skeletons)
  local task set_start();
    dut_vif.scl_drive = 1'b1;
    dut_vif.sda_drive = 1'b1;
    dut_vif.scl_val   = 1'b1;
    dut_vif.sda_val   = 1'b0;
    #(period_ns * 1ns);
    dut_vif.scl_val   = 1'b0;
    #(period_ns * 1ns);
  endtask : set_start

  local task set_byte(logic [7:0] b);
    dut_vif.sda_drive = 1'b1;
    repeat (8) begin
      dut_vif.sda_val = b[7];
      b = b << 1;
      #(period_ns * 1ns);
    end
    dut_vif.sda_drive = 1'b0;
  endtask : set_byte

  local task get_byte(output logic [7:0] b);
    b = 8'h00;
  endtask : get_byte

  local task get_ack(output logic ack);
    ack = 1'b1;
  endtask : get_ack

  local task set_stop();
  endtask : set_stop

  local task set_ack(logic ack = 1'b1);
  endtask : set_ack

endclass : i2c_driver

`endif // _I2C_DRV
