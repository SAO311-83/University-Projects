# **************************************************************************************
# Filename: add_files.tcl
# Project:
# Version: 1.0
# Date:
#
# Description:
#	add HDL files to the project (ModelSim)
# Dependencies:
#
# File content description:
# 	source add_files.tcl
#
# **************************************************************************************
proc add_files {dir} {
    set files [glob -nocomplain -directory $dir *]
    puts "Scanning directory: $dir"
    foreach file $files {
        puts "Found file: $file"
        if {[file isdirectory $file]} {
            add_files $file
        } elseif {[file isfile $file] && [lsearch {.VHD .vhd .v .sv} [file extension $file]] >= 0} {
            # puts "Adding file: $file"
            if {[file readable $file]} {
				puts "OK: File is readable: $file"
				project addfile $file
				#vcom -2008 $file
				# For VHDL files
				#vsource $file
                # or use vlog for Verilog files: vlog "\"$file\""
            } else {
                puts "Error: File is not readable: $file"
            }
        }
    }
}

# Adding all HDL files in a directory (i.e., cpu)
add_files "../../hardware/cpu_aftab"
add_files "../../hardware/memory"
add_files "../../hardware/accelerator"
add_files "../../hardware/system"

# Adding a single HDL file (tb_cpu_mem.v)
# project addfile "sys_cpu_mem.v"
# project addfile "sys_cpu_mem_io.v"
# project addfile "tb_cpu_mem.v"
# project addfile "tb_cpu_mem_io.v"
