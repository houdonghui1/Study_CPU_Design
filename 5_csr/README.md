# CSR 扩展 RISC-V 处理器 (CSR Extension)

> 来源：Exercise 7.49, 《Digital Design and Computer Architecture: RISC-V Edition》
> 基础架构：异常处理扩展 RISC-V 处理器 (Exercise 7.47)

## 1. 架构概述

本包在异常处理 RISC-V 处理器基础上，**新增 CSR（Control and Status Register）寄存器文件和 csrrs 指令支持**。

### 核心设计思想
- **CSR 寄存器文件**：12位地址、32位数据的专用寄存器组，独立于通用寄存器堆
- **csrrs 指令**：读-置位-写操作，CSR <- CSR | rs1，同时将 CSR 旧值写入 rd
- **WD3 mux 扩展**：在寄存器堆写端口前增加 mux，选择写回 Result 或 CSROld
- **FSM 扩展**：新增 CSRRS 状态，处理 CSR 读写周期

## 2. CSR 读写机制

### csrrs 指令格式
```
31        20 19   15 14    12 11    7 6      0
+----------+-------+--------+--------+--------+
|  csr     |  rs1  | funct3 |  rd    | opcode |
|  (12bit) | (5bit)|  010   | (5bit) |1110011 |
+----------+-------+--------+--------+--------+
```

### 操作语义
```
t = CSR[csr]            // 读 CSR 旧值
CSR[csr] = t | x[rs1]   // 置位写入新值
x[rd] = t               // 旧值写入 rd
```

## 3. 模块清单

### 修改的模块（相对于异常处理7.47）
| 文件 | 修改内容 |
|------|---------|
| `mainfsm.sv` | 新增 CSRRS 状态，新增 CSRWrite 输出，新增 funct3 输入 |
| `controller.sv` | 传递 CSRWrite 信号到 datapath |
| `datapath.sv` | 新增 CSR 寄存器文件例化，新增 WD3 mux |
| `riscvmulti.sv` | 顶层连接 CSRWrite 信号 |

### 新增的模块
| 文件 | 功能 |
|------|------|
| `csr_regfile.sv` | CSR 寄存器文件（12位地址，32位数据，读-置位-写） |

## 4. CSR 寄存器地址映射

| 地址 | 名称 | 说明 |
|------|------|------|
| `0x300` | `mstatus` | 机器模式状态寄存器 |
| `0x305` | `mtvec` | 陷阱向量基址寄存器 |
| `0x340` | `mscratch` | 临时寄存器 |
| `0x341` | `mepc` | 异常 PC 寄存器 |
| `0x342` | `mcause` | 异常原因寄存器 |

## 5. FSM 状态机扩展

### 扩展后状态转换
```
FETCH -> DECODE --+-> MEMADR -> ... (lw/sw)
                  |-> EXECUTER -> ALUWB -> FETCH (R-type)
                  |-> EXECUTEI -> ALUWB -> FETCH (I-type)
                  |-> BEQ -> FETCH (beq)
                  |-> JAL -> ALUWB -> FETCH (jal)
                  +-> CSRRS -> ALUWB -> FETCH (csrrs) [新增]
```

### CSRRS 状态控制信号
| 信号 | 值 | 说明 |
|------|---|------|
| `ResultSrc` | `00` | 选 ALUOut |
| `CSRWrite` | `1` | 使能 CSR 写入 |
| `RegWrite` | `1` | ALUWB 写 rd |
| `PCUpdate` | `1` | 跳转到 FETCH |

## 6. 仿真说明

### ModelSim 仿真
```bash
cd riscv_packages/5_csr

vlog -sv rtl/mainfsm.sv rtl/instrdec.sv rtl/aludec.sv rtl/controller.sv \
        rtl/datapath.sv rtl/riscvmulti.sv rtl/csr_regfile.sv \
        rtl/regfile.sv rtl/adder.sv rtl/extend.sv rtl/zeroextend.sv \
        rtl/flopr.sv rtl/flopenr.sv rtl/mux2.sv rtl/mux3.sv rtl/mux4.sv \
        rtl/mem.sv rtl/alu.sv rtl/lsu.sv rtl/bu.sv \
        tb/testbench.sv tb/top.sv

vsim -voptargs="+acc" testbench
run -all
```

### VCS 仿真
```bash
cd riscv_packages/5_csr

vcs -sverilog -full64 \
    rtl/mainfsm.sv rtl/instrdec.sv rtl/aludec.sv rtl/controller.sv \
    rtl/datapath.sv rtl/riscvmulti.sv rtl/csr_regfile.sv \
    rtl/regfile.sv rtl/adder.sv rtl/extend.sv rtl/zeroextend.sv \
    rtl/flopr.sv rtl/flopenr.sv rtl/mux2.sv rtl/mux3.sv rtl/mux4.sv \
    rtl/mem.sv rtl/alu.sv rtl/lsu.sv rtl/bu.sv \
    tb/testbench.sv tb/top.sv -o simv

./simv
```

**注意**：mem.sv 使用 $readmemh 加载 example.txt，请将 test/example.txt 复制到仿真工作目录。

## 7. 与异常处理版本的差异

| 特性 | 异常处理 (7.47) | CSR 扩展 (7.49) |
|------|----------------|-----------------|
| FSM 状态数 | 13 | 14 (新增 CSRRS) |
| CSR 寄存器文件 | 无 | 有 (12位地址，32位数据) |
| 控制信号 | CauseWrite/EPCWrite | 新增 CSRWrite |
| 寄存器堆写端口 | 直接接 Result | 通过 WD3 mux 选择 Result/CSROld |
| 新增指令 | 无 | csrrs (读-置位-写 CSR) |

## 8. 文件结构
```
5_csr/
├── rtl/
│   ├── mainfsm.sv       # [修改] 新增 CSRRS 状态
│   ├── controller.sv    # [修改] 传递 CSRWrite
│   ├── datapath.sv      # [修改] 新增 CSR 寄存器文件 + WD3 mux
│   ├── riscvmulti.sv    # [修改] 顶层连接 CSRWrite
│   ├── csr_regfile.sv   # [新增] CSR 寄存器文件
│   └── (其余模块与异常处理7.47相同)
├── tb/
│   ├── testbench.sv
│   └── top.sv
├── test/
│   └── example.txt
└── README.md
```