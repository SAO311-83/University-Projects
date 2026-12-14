../cpu_aftab/aftab_controller.v
../cpu_aftab/aftab_core.v
../cpu_aftab/aftab_datapath.v

../cpu_aftab/baseModules/aftab_TCL.v
../cpu_aftab/baseModules/aftab_adder.v
../cpu_aftab/baseModules/aftab_counter.v
../cpu_aftab/baseModules/aftab_decoder2to4.v
../cpu_aftab/baseModules/aftab_mux2to1.v
../cpu_aftab/baseModules/aftab_mux2to1_2sel.v
../cpu_aftab/baseModules/aftab_mux4to1.v
../cpu_aftab/baseModules/aftab_opt_adder.v
../cpu_aftab/baseModules/aftab_register.v
../cpu_aftab/baseModules/aftab_shift_left_register.v
../cpu_aftab/baseModules/aftab_shift_right_register.v

../cpu_aftab/datapath/aftab_BSU.v
../cpu_aftab/datapath/aftab_LLU.v
../cpu_aftab/datapath/aftab_adder_subtractor.v
../cpu_aftab/datapath/aftab_comparator.v
../cpu_aftab/datapath/aftab_immSelSignExt.v
../cpu_aftab/datapath/aftab_registerFile.v
../cpu_aftab/datapath/aftab_sulu.v

../cpu_aftab/datapath/aftab_aau/aftab_AAU.v
../cpu_aftab/datapath/aftab_aau/aftab_booth_multiplier/aftab_booth_controller.v
../cpu_aftab/datapath/aftab_aau/aftab_booth_multiplier/aftab_booth_datapath.v
../cpu_aftab/datapath/aftab_aau/aftab_booth_multiplier/aftab_booth_multiplier.v
../cpu_aftab/datapath/aftab_aau/aftab_su_divider/aftab_divider.v
../cpu_aftab/datapath/aftab_aau/aftab_su_divider/aftab_divider_controller.v
../cpu_aftab/datapath/aftab_aau/aftab_su_divider/aftab_divider_datapath.v
../cpu_aftab/datapath/aftab_aau/aftab_su_divider/aftab_signed_divider.v

../cpu_aftab/datapath/aftab_daru/aftab_DARU_controller.v
../cpu_aftab/datapath/aftab_daru/aftab_DARU_datapath.v
../cpu_aftab/datapath/aftab_daru/aftab_DARU_errorDetector.v
../cpu_aftab/datapath/aftab_daru/aftab_MEM_DARU.v

../cpu_aftab/datapath/aftab_dawu/aftab_DAWU_controller.v
../cpu_aftab/datapath/aftab_dawu/aftab_DAWU_datapath.v
../cpu_aftab/datapath/aftab_dawu/aftab_DAWU_errorDetector.v
../cpu_aftab/datapath/aftab_dawu/aftab_MEM_DAWU.v

../cpu_aftab/datapath/aftab_interrupt/aftab_CSRISL.v
../cpu_aftab/datapath/aftab_interrupt/aftab_CSR_address_ctrl.v
../cpu_aftab/datapath/aftab_interrupt/aftab_CSR_address_logic.v
../cpu_aftab/datapath/aftab_interrupt/aftab_CSR_addressing_decoder.v
../cpu_aftab/datapath/aftab_interrupt/aftab_CSR_counter.v
../cpu_aftab/datapath/aftab_interrupt/aftab_CSR_registers.v
../cpu_aftab/datapath/aftab_interrupt/aftab_ICCD.v
../cpu_aftab/datapath/aftab_interrupt/aftab_check_non_existing.v
../cpu_aftab/datapath/aftab_interrupt/aftab_isagu.v
../cpu_aftab/datapath/aftab_interrupt/aftab_oneBitReg.v
../cpu_aftab/datapath/aftab_interrupt/aftab_register_bank.v

../memory/data_memory.sv
../memory/general_memory.v
../memory/instr_memory.sv

../accelerator/adder_tree.v
../accelerator/comparator.v
../accelerator/decoder_2to4.v
../accelerator/decoder_4to16.v
../accelerator/memory.v
../accelerator/mul.v
../accelerator/regfile.v
../accelerator/nvdla_matrix_multiplication_4x4.v

../system/sys_cpu_mem_acc.v
../system/tb_cpu_mem_acc.v
