quit -sim
if {[file exists vsim.wlf]} {
    catch { file delete -force vsim.wlf }
}

if {[file exists work]} { vdel -all }
vlib work
vmap work work

vlog -sv -f files.f -pedanticerrors -suppress 2577 -suppress 2583

vsim -voptargs="+acc" -voptargs="-permissive" \
     -GFILE_NAME="../Part3/mem.hex" \
     -GFPU=0 \
     -GAPU=0 \
     work.tb_cpu_mem_gpio
