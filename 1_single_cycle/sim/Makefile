# =====================================================================
#  单周期 RISC-V CPU 仿真 Makefile (VCS 编译仿真 + Verdi 查看波形)
#
#  用法 (必须在 sim/ 目录下执行 make):
#    make sim    : 编译并运行仿真
#    make compile: 仅编译
#    make run   : 仅运行 (自动拷贝机器码到本目录)
#    make verdi  : 打开 Verdi 查看波形
#    make clean  : 清理所有仿真产物
#
#  说明: 所有仿真产生的文件 (simv, 日志, 波形, 临时目录)
#        均生成在 sim/ 目录下, 不污染源码目录
# =====================================================================

# ---------------- 路径定义 ----------------
RTL_DIR  := ../rtl
TB_DIR   := ../tb
TEST_DIR := ../test
CMDFILE := ./vcs_sim_cmdfile.f
# ---------------- 工具定义 ----------------
VCS   := vcs
VERDI := verdi

# Verdi FSDB dump PLI 库路径 (依赖 VERDI_HOME 环境变量, 按实际安装修改)
NOVAS_DIR ?= $(VERDI_HOME)/share/PLI/VCS/LINUX64

# ---------------- 源文件 ----------------
RTL_SRC := $(wildcard $(RTL_DIR)/*.sv)
TB_SRC  := $(wildcard $(TB_DIR)/*.sv)
ALL_SRC := $(RTL_SRC) $(TB_SRC)

# ---------------- VCS 编译选项 ----------------
#  -sverilog         : SystemVerilog 支持
#  -full64           : 64 位编译
#  -debug_access+all : 允许仿真期调试访问 (Verdi 需要)
#  +define+DUMP_FSDB : 使能 testbench 中的 FSDB 波形 dump
#  -P novas.tab      : 链接 Novas PLI, 提供 $fsdbDump* 系统任务
VCS_OPTS := -sverilog -full64 -cpp g++-4.4 -cc gcc-4.4 -debug_access+all \
            +define+DUMP_FSDB \
			-f ${CMDFILE} \
            -P $(NOVAS_DIR)/novas.tab $(NOVAS_DIR)/pli.a \
            -o simv \
            -l compile.log

.PHONY: all sim compile run verdi clean

all: sim

# 一键: 编译 + 运行
sim: compile run

# 编译: 生成 simv 及相关文件 (均在 sim/ 下)
compile: $(ALL_SRC)
	$(VCS) $(VCS_OPTS) $(ALL_SRC)

# 运行: 先把机器码拷贝为 example.txt (imem.sv 以相对路径读取),
#       在 sim/ 目录下运行 ./simv, 波形 waveform.fsdb 也生成在本目录
run: compile
	cp $(TEST_DIR)/example_i.txt ./example.txt
	./simv -l sim.log

# Verdi 查看波形 (后台启动)
verdi:
	$(VERDI) -f filelist.f -f ${CMDFILE} -top testbench -ssf waveform.fsdb &

# 清理所有仿真产物
clean:
	rm -rf simv simv.daidir csrc AN.DB .vlogan \
	       ucli.key verdiLog DVEfiles *.log *.fsdb *.vpd *.vcd *.hdr \
	       example.txt
