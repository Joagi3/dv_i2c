`ifndef _DUT_IF
`define _DUT_IF

interface dut_if();
  logic       clk;          // chip clock (2 ns period)
  logic       reset_n;      // chip reset (active-low: 0 resets, 1 runs)

  // ADC interface signals (connected to digital_top)
  logic       adc_convert;  // output from DUT: ADC enable
  logic       adc_ready;    // input to DUT: ADC sample valid
  logic [7:0] adc_q;        // input to DUT: ADC 8-bit code

  // I2C bus lines (open-drain with pull-up modeled via tri1)
  tri1        sclk;
  tri1        sdata;

  // Internal variables for master open-drain control
  logic       sda_drive = 1'b0; // 1: driver drives SDA, 0: high-Z (released)
  logic       scl_drive = 1'b0; // 1: driver drives SCL, 0: high-Z (released)
  logic       sda_val   = 1'b1; // 0: pull SDA LOW, 1: release SDA (pull-up -> HIGH)
  logic       scl_val   = 1'b1; // 0: pull SCL LOW, 1: release SCL (pull-up -> HIGH)

  // Pure open-drain glue logic: only pull LOW actively, release to 1'bz for HIGH
  assign sdata = ((sda_drive === 1'b1) && (sda_val === 1'b0)) ? 1'b0 : 1'bz;
  assign sclk  = ((scl_drive === 1'b1) && (scl_val === 1'b0)) ? 1'b0 : 1'bz;

endinterface : dut_if

`endif // _DUT_IF
