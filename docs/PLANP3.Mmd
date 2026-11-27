Vamos a resolver la Práctica 3 siguiendo la metodología de la guía de forma incremental en 3 fases, verificando la compilación en cada paso antes de avanzar. Instanciaremos `digital_top` completo para tener detrás el `reg_block` real y poder comprobar escrituras y lecturas de registros por I2C.

### Plan de trabajo:
- **Fase 1 (Infraestructura base y compilación limpia con `test_dummy`):**
  1. Corrige las erratas de compilación en `dv/testbench/tests/lib_test.sv` (`include "test_dummy.sv"`) y `compile.sh` (`command_regr_ini` y duplicado de `digital_top.sv`).
  2. Completa `dv/testbench/dut_if.sv` con todas las señales de `digital_top` y el modelado adecuado de la línea bidireccional triestado `SDA` con pull-up (`tri1` / driver open-drain).
  3. Completa `dv/testbench/testbench.sv` instanciando `dut_if` y `digital_top`, generando el reloj de sistema (periodo 2 ns según `PracticasDUT.pdf`) y la secuencia de reset activo a nivel bajo (`rst_n`), registrando el `virtual dut_if` en `uvm_config_db`, configurando el volcado de ondas (`waves.shm`) y llamando a `run_test()`.
  4. Completa `dv/testbench/base_test.sv` (instanciando `environment` en `build_phase` y añadiendo la tarea `wait_unreset()`), `dv/testbench/environment.sv` (instanciando `agent_i2c` y recuperando `dut_vif` desde `uvm_config_db` en `connect_phase`) y `dv/testbench/agents/i2c_agent/agent_i2c.sv` (instanciando `driver_i2c`, `monitor_i2c` y `uvm_sequencer#(transaction_i2c)`, y conectándolos en `connect_phase`).
  5. Deja `driver_i2c.sv` y `monitor_i2c.sv` con una estructura válida que compile sin errores aunque aún no inyecten tráfico.

- **Fase 2 (Implementación física del Agente I2C):**
  1. Completar `cfg_i2c.sv`, `transaction_i2c.sv` y `driver_i2c.sv` respetando estrictamente la especificación del DUT (`PracticasDUT.pdf` y estándar UM10204): trama fija de 3 bytes (`START` + `{7'd1, R/W}` + `reg_addr[7:0]` + `data[7:0]` + `STOP`, sin soporte de ráfagas consecutivas) y control open-drain sobre `SDA`.
  2. Completar `monitor_i2c.sv` para capturar pasivamente las transacciones del bus en un hilo paralelo (`fork ... join_none`) y enviarlas por su `uvm_analysis_port`.

- **Fase 3 (Secuencia básica de comprobación y visualización en SimVision):**
  1. Implementar una secuencia básica en `seq_i2c.sv` (escritura y lectura sobre un registro válido del Regmap, ej. `0x00`) y un test derivado de `base_test` para comprobar en `waves.shm` que el bus I2C responde con ACK y actualiza/lee el registro correctamente.

---

**Ejecuta ahora únicamente la Fase 1.** Cuando termines los cambios, indícame qué archivos has modificado para que pueda sincronizarlos en Rocky Linux y probar `./compile.sh` con `test_dummy`.
