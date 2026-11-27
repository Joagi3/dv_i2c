# Plan de Trabajo — Práctica 3: Testbench UVM y Agente I2C

Este documento recoge el análisis técnico del DUT, las decisiones de diseño acordadas y el plan incremental en 3 fases para completar la Práctica 3 de verificación digital (UVM + Cadence Xcelium / SimVision).

---

## 1. Referencia técnica del DUT y hallazgos RTL

### 1.1 Arquitectura bajo prueba (`digital_top`)
Se instancia el módulo completo `digital_top` (que integra `i2c_slave`, `reg_block`, `fsm` y `datapath` CIC+FIR) con dirección I2C fija `7'h01` (`7'b000_0001`):
- **Reloj de sistema (`clk`):** periodo `2 ns` (500 MHz).
- **Reset (`reset_n`):** asíncrono, **activo a nivel bajo** (`0` resetea, `1` opera).
- **Bus I2C (`sclk`, `sdata`):** `sdata` es bidireccional *open-drain* con *pull-up* (`tri1`); `sclk` es entrada unidireccional al esclavo (sin *clock stretching*).
- **Interfaz ADC (`adc_convert`, `adc_ready`, `adc_q[7:0]`):** en Práctica 3 se dejan las entradas ADC en reposo (`adc_ready = 0`, `adc_q = 0`) para centrar la verificación en el subsistema I2C + `reg_block`.

### 1.2 Desviaciones y bugs detectados en `rtl/i2c_slave.sv` frente a UM10204
El RTL **no se modifica** (forma parte del DUT a verificar). Las desviaciones relevantes detectadas son:
1. **Polaridad invertida del bit `R/W` (`wr1rd0 <= SDA`):** UM10204 especifica `0 = WRITE, 1 = READ`, pero `i2c_slave.sv` interpreta `1 = WRITE` (`SAMPLE_BYTE_3`) y `0 = READ` (`SEND_BYTE_3_aux`).
2. **ACK nunca conducido en `SDA`:** el registro interno `ACK` se activa en `ACK1/ACK2/ACK3`, pero nunca se conecta a `sda`/`SDA`, por lo que en el bus físico siempre se lee `1` (NACK por *pull-up*).
3. **Bloqueo de `SDA` a `0` tras leer un byte par:** en `SEND_BYTE_3` con `count == 0`, `sda <= reg_rd_data[count]` sobrescribe `sda <= 1` y ningún estado posterior libera `sda <= 1` (`1'bz`). Si `reg_rd_data[0] == 0`, `SDA` queda retenida a `0`.
4. **Detección de `START` sin sensibilidad a `SDA` y riesgo de falso `START`:** la FSM corre en `always_ff @(SCL, negedge rst_n)` y detecta `START` en `IDLE` cuando `SDA == 0 && SCL == 0`. En el 9.º flanco de bajada de `SCL` del Byte 3 la FSM ya ha regresado a `IDLE`, por lo que `SDA` debe mantenerse en `1` (NACK / liberada) en ese flanco para evitar un falso `START`.

### 1.3 Decisiones de diseño acordadas para el Agente I2C
- **`cfg_i2c.dut_inverted_rw = 0` por defecto:** el driver sigue estrictamente el estándar **UM10204** (`0 = WRITE, 1 = READ`) por defecto; poniendo `dut_inverted_rw = 1` desde un test se puede ejercitar el acceso real de escritura/lectura sobre `reg_block` sin tocar el RTL.
- **`cfg_i2c.continue_on_nack = 1` por defecto:** el driver registra los 3 bits de ACK/NACK en la transacción y los reporta en log, **sin abortar automáticamente la trama** ante un NACK, para permitir inspeccionar los 3 bytes completos en SimVision.
- **Modelado *open-drain* puro en `dut_if.sv`:** solo se fuerza `1'b0` cuando el driver conduce bajo; para `1` o línea libre se pasa a `1'bz` apoyándose en el *pull-up* `tri1`, evitando contenciones (`X`).

### 1.4 Mapa de registros (`regs/regs.rdl` / `rtl/reg_block.sv`)
| Dir | Registro | Permisos | Default | Campos |
| :---: | :--- | :---: | :---: | :--- |
| `0x00` | `FIR_COEF_0` | RW | `8'h01` | `coef0[7:0]` (signed) |
| `0x01` | `FIR_COEF_1` | RW | `8'h00` | `coef1[7:0]` (signed) |
| `0x02` | `FIR_COEF_2` | RW | `8'h00` | `coef2[7:0]` (signed) |
| `0x03` | `FIR_DIV` | RW | `8'h00` | `div[7:0]` (signed) |
| `0x04` | `CIC_COEF` | RW | `8'h01` | `[7:2]` rsvd (`0`), `dr[1:0]` |
| `0x05` | `CHIP_ID` | R | `8'hA5` | `ID[7:0]` |
| `0x06` | `CONTROL` | W | `8'h00` | `[7:1]` rsvd, `E[0]` (lectura devuelve `0x00`) |
| `0x07` | `OUTPUT` | R | `8'h00` | `output[7:0]` (signed, salida filtrada ADC) |
| `0x08..0xFF` | No implementados | — | `8'h00` | Lectura `0x00`, escritura sin efecto |

---

## 2. Plan en 3 fases

### Fase 1: Estructura base UVM, compilación limpia y simulación de `test_dummy`
- [x] Corregir erratas en `compile.sh` (`ommand_regr_ini` → `command_regr_ini`, eliminar `rtl/digital_top.sv` duplicado, limpiar `-incdir` inexistente de `clock_agent` y comprobar `$status -ne 0`).
- [x] Corregir errata de compilación en `dv/testbench/tests/lib_test.sv` (`test_dummy` → `test_dummy.sv`).
- [x] Completar `dv/testbench/dut_if.sv` con señales ADC de `digital_top`, modelado *open-drain* seguro con `tri1` e inicialización en reposo.
- [x] Completar `dv/testbench/testbench.sv`: instancia de `dut_if` y `digital_top`, generación de `clk` (2 ns) y `reset_n` activo a nivel bajo, registro en `uvm_config_db`, volcado `waves.shm` y llamada a `run_test()`.
- [x] Completar `dv/testbench/base_test.sv`: creación de `environment` en `build_phase` y tarea `wait_unreset()`.
- [x] Completar `dv/testbench/environment.sv`: instancia de `i2c_agent`, propagación de `cfg_i2c` y recuperación de `dut_vif` en `connect_phase`.
- [x] Completar `dv/testbench/agents/i2c_agent/agent_i2c.sv`: instancia de `i2c_driver`, `i2c_monitor`, `uvm_sequencer #(i2c_basic_tr)` y conexión `seq_item_port` ↔ `seq_item_export`.
- [x] Crear `dv/testbench/agents/i2c_agent/cfg_i2c.sv` (incluyendo `bit dut_inverted_rw = 0;` y `bit continue_on_nack = 1;`) y dejar `driver_i2c.sv` y `monitor_i2c.sv` como esqueletos compilables sin errores.
- [x] **Verificación en Rocky Linux (usuario):** ejecutar `./compile.sh test_dummy` y comprobar compilación limpia (`PASS`) y ondas base en `simvision waves.shm`.

### Fase 2: Implementación física de `driver_i2c` y `monitor_i2c`
- [x] Completar `dv/testbench/agents/i2c_agent/cfg_i2c.sv` con parámetros de temporización I2C (Standard-mode 100 kHz por defecto con semiperiodo de 5 µs y preset Fast-mode 400 kHz), `is_active = UVM_ACTIVE`, `slave_addr = 7'h01`, `dut_inverted_rw = 0` y `continue_on_nack = 1`.
- [x] Actualizar `dv/testbench/agents/i2c_agent/transaction_i2c.sv` a campos sin signo (`bit [6:0] slave_addr`, `bit [7:0] reg_addr`, `bit [7:0] data`, `bit read`), registro de ACKs (`ack1`, `ack2`, `ack3`) y `convert2string()`.
- [x] Implementar en `dv/testbench/agents/i2c_agent/driver_i2c.sv` el bucle `run_phase` (`fork ... join_none`), las primitivas físicas I2C UM10204 (`set_start`, `set_byte`, `get_byte`, `get_ack`, `set_ack`, `set_stop`) y la trama fija de 3 bytes con control *open-drain*, soporte de `cfg.dut_inverted_rw` y registro/reporte de NACK sin abortar.
- [x] Implementar en `dv/testbench/agents/i2c_agent/monitor_i2c.sv` la captura pasiva en `fork ... join_none` (detección de `START`/`STOP` con guarda de timeout, muestreo en `posedge sclk` de los 3 bytes y ACKs, publicación en `uvm_analysis_port`).
- [ ] **Verificación en Rocky Linux (usuario):** compilar sin errores y comprobar estabilidad en simulación.

### Fase 3: Secuencias básicas de escritura/lectura y comprobación en SimVision
- [ ] Implementar en `dv/testbench/agents/i2c_agent/seq_i2c.sv` la secuencia parametrizable `i2c_basic_seq` y utilidades de lectura/escritura de registros.
- [ ] Crear un test derivado de `base_test` (p. ej. `dv/testbench/tests/test_i2c_rw.sv` registrado en `lib_test.sv`) que ejecute `wait_unreset()` y pruebe lectura de `CHIP_ID` (`0x05`), escritura/relectura de `FIR_COEF_0` (`0x00`) y lectura de `CIC_COEF` (`0x04`).
- [ ] **Verificación en Rocky Linux (usuario):** ejecutar `./compile.sh test_i2c_rw`, revisar logs de driver/monitor y validar ondas en SimVision (`sclk`, `sdata`, `u_i2c_slave.state`, `reg_addr`, `wr1rd0`, `reg_wr_data`, `reg_rd_data`, `reg_req`, `u_regs.O_coef0`).
