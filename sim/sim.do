
if {[file isdirectory work]} {vdel -all -lib work}
vlib work
vmap work work

set TOP_ENTITY {work.TB_Processor}

vlog -work work ../hw/IF_SPI.sv

vlog -work work ../hw/ALU.sv
vlog -work work ../hw/Processor.sv

vlog -work work TB_Processor.sv

vsim -voptargs=+acc ${TOP_ENTITY}

quietly set StdArithNoWarnings 1
quietly set StdVitalGlitchNoWarnings 1

do wave.do
run 100ns