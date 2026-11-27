`ifndef _I2C_CFG
`define _I2C_CFG

class cfg_i2c extends uvm_object;

  // Agent operating mode (UVM_ACTIVE or UVM_PASSIVE)
  uvm_active_passive_enum is_active = UVM_ACTIVE;

  // Target 7-bit I2C slave address (default 7'h01 per digital_top.sv)
  bit [6:0] slave_addr = 7'h01;

  // Half-period of SCL in ns (5000 ns -> 100 kHz Standard-mode per UM10204 Table 11)
  int unsigned half_period_ns = 5000;

  // R/W bit polarity compatibility option:
  //   0 (default): strict UM10204 standard (0 = WRITE, 1 = READ)
  //   1:           inverted polarity matching current rtl/i2c_slave.sv (1 = WRITE, 0 = READ)
  bit dut_inverted_rw = 1'b0;

  // If 1, driver logs/records NACKs without aborting the 3-byte frame automatically
  bit continue_on_nack = 1'b1;

  `uvm_object_utils_begin(cfg_i2c)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
    `uvm_field_int(slave_addr, UVM_ALL_ON)
    `uvm_field_int(half_period_ns, UVM_ALL_ON)
    `uvm_field_int(dut_inverted_rw, UVM_ALL_ON)
    `uvm_field_int(continue_on_nack, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "cfg_i2c");
    super.new(name);
  endfunction : new

endclass : cfg_i2c

`endif // _I2C_CFG
