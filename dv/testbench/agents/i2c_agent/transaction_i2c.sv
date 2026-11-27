`ifndef _I2C_TR
`define _I2C_TR

class i2c_basic_tr extends uvm_sequence_item;

  // Frame fields (unsigned per I2C 7-bit address and 8-bit register/data format)
  rand bit [6:0] slave_addr = 7'h01; // 7-bit target I2C address (default 7'h01)
  rand bit [7:0] reg_addr;           // Byte 2: 8-bit register address
  rand bit [7:0] data;               // Byte 3: write data (TX) or read data (RX)
  rand bit       read;               // 0: WRITE, 1: READ

  // Captured ACK/NACK bits from the bus (0 = ACK / SDA LOW, 1 = NACK / SDA HIGH)
  bit            ack1;               // After Byte 1 ({slave_addr, R/W})
  bit            ack2;               // After Byte 2 (reg_addr)
  bit            ack3;               // After Byte 3 (data)

  constraint c_default_slave_addr {
    soft slave_addr == 7'h01;
  }

  `uvm_object_utils_begin(i2c_basic_tr)
    `uvm_field_int(slave_addr, UVM_ALL_ON)
    `uvm_field_int(reg_addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(read, UVM_ALL_ON)
    `uvm_field_int(ack1, UVM_ALL_ON)
    `uvm_field_int(ack2, UVM_ALL_ON)
    `uvm_field_int(ack3, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "i2c_basic_tr");
    super.new(name);
  endfunction : new

  virtual function string convert2string();
    return $sformatf("OP=%s SLAVE=0x%02h REG=0x%02h DATA=0x%02h ACK=[%s,%s,%s]",
                     read ? "READ " : "WRITE",
                     slave_addr, reg_addr, data,
                     ack1 ? "NACK" : "ACK",
                     ack2 ? "NACK" : "ACK",
                     ack3 ? "NACK" : "ACK");
  endfunction : convert2string

endclass : i2c_basic_tr

`endif // _I2C_TR
