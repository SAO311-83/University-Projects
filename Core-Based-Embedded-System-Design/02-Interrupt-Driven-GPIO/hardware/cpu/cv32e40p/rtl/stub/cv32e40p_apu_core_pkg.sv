// ------------------------------------------------------------
// Stub package for cv32e40p APU
// Used when APU is disabled
// ------------------------------------------------------------
package cv32e40p_apu_core_pkg;

  // Number of APU operands
  parameter int APU_NARGS_CPU = 0;

  // Width of APU opcode
  parameter int APU_WOP_CPU = 1;

  // Number of APU status flags (downstream)
  parameter int APU_NDSFLAGS_CPU = 0;

  // Number of APU status flags (upstream)
  parameter int APU_NUSFLAGS_CPU = 0;

endpackage
