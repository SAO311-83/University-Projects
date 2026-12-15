TOPLEVEL_LANG := verilog
SIM ?= icarus

ROOT := $(abspath ..)
HDL := $(ROOT)/hw/hdl

TOPLEVEL := cluster_wrapper
MODULE := test_driver
CORE_VARIANT ?= 0
export CORE_VARIANT

COMPILE_ARGS += -g2012
COMPILE_ARGS += -I$(HDL)/include
COMPILE_ARGS += -Pcluster_wrapper.CORE_VARIANT=$(CORE_VARIANT)

VERILOG_SOURCES := \
	$(HDL)/src/axi4_interface/config/Axi4_config_mlp_v1_0_S00_AXI.v \
	$(HDL)/src/axi4_interface/config/Axi4_config_mlp_v1_0.v \
	$(HDL)/src/axi4_interface/input_weight_rams/Axi4_input_weight_brams_v1_0_S00_AXI.v \
	$(HDL)/src/axi4_interface/input_weight_rams/Axi4_input_weight_brams_v1_0.v \
	$(HDL)/src/axi4_interface/register_array/Axi4_register_array_v1_0_S00_AXI.v \
	$(HDL)/src/axi4_interface/register_array/Axi4_register_array_v1_0.v \
	$(HDL)/src/Cluster/cluster_dp.v \
	$(HDL)/src/Cluster/cluster_ctrl.v \
	$(HDL)/src/Cluster/cluster_top.v \
	$(HDL)/src/bit_serial/input_serializer.v \
	$(HDL)/src/bit_serial/bit_serial_pe.v \
	$(HDL)/src/bit_serial/bit_serial_cluster_dp.v \
	$(HDL)/src/bit_serial/bit_serial_cluster_ctrl.v \
	$(HDL)/src/bit_serial/bit_serial_cluster_top.v \
	$(HDL)/src/zero_skip/priority_encoder_lsb.v \
	$(HDL)/src/zero_skip/zero_skip_serializer.v \
	$(HDL)/src/zero_skip/zero_skip_cluster_dp.v \
	$(HDL)/src/zero_skip/zero_skip_cluster_ctrl.v \
	$(HDL)/src/zero_skip/zero_skip_cluster_top.v \
	$(HDL)/src/Cluster_wrapper/cluster_wrapper.v

COCOTB_REDUCED_LOG_FMT := 1

include $(shell cocotb-config --makefiles)/Makefile.sim
