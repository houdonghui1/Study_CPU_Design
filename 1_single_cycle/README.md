# 单周期 RISC-V 处理器 (Single-Cycle RISC-V Processor)

> 来源：Exercise 7.9, 《Digital Design and Computer Architecture: RISC-V Edition》

## 1. 架构概述

单周期 RISC-V 处理器是**最简单**的处理器实现方式：**每条指令在一个时钟周期内完整执行**，CPI (Cycles Per Instruction) = 1。

### 核心设计思想
- **取指 → 解码 → 执行 → 访存 → 写回** 全部在同一周期内完成
- 数据通路是**组合逻辑**，状态元件只有 PC 寄存器、寄存器堆、指令存储器、数据存储器
- 时钟周期必须足够长，以容纳**最慢指令**（通常是 `lw`）的完整路径
- 关键路径：`PC → 指令存储器 → 寄存器堆 → ALU → 数据存储器 → 寄存器堆写回`

## 2. 模块清单

### 可综合 RTL 源码 (`rtl/`)
| 文件 | 功能 |
|------|------|
| `riscvsingle.sv` | 顶层模块，连接控制器和数据通路 |
| `controller.sv` | 控制器，生成控制信号 |
| `maindec.sv` | 主译码器，根据 opcode 生成主要控制信号 |
| `aludec.sv` | ALU 译码器，根据 funct3/funct7 生成 ALUControl |
| `datapath.sv` | 数据通路，包含 PC、寄存器堆、ALU、扩展器等 |
| `regfile.sv` | 32×32 寄存器堆 |
| `adder.sv` | 32位加法器 |
| `extend.sv` | 立即数扩展器（I/S/B/J 型） |
| `flopr.sv` | 带同步复位的寄存器 |
| `mux2.sv` | 二选一多路器 |
| `mux3.sv` | 三选一多路器 |
| `imem.sv` | 指令存储器（$readmemh 加载） |
| `dmem.sv` | 数据存储器 |
| `alu.sv` | 算术逻辑单元 |

### Testbench (`tb/`)
| 文件 | 功能 |
|------|------|
| `testbench.sv` | 顶层测试台，加载测试程序并验证结果 |
| `top.sv` | 例化处理器和存储器的顶层封装 |

### 测试程序 (`test/`)
| 文件 | 功能 |
|------|------|
| `example.txt` | 机器码测试程序（16进制格式），测试所有支持的指令 |

## 3. 支持的指令集

| 类型 | 指令 | 说明 |
|------|------|------|
| **R-type** | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `slt` | 寄存器-寄存器运算 |
| **I-type ALU** | `addi` | 立即数加法 |
| **Load** | `lw` | 字加载 |
| **Store** | `sw` | 字存储 |
| **Branch** | `beq`, `bne` | 条件分支 |
| **Jump** | `jal` | 跳转并链接 |

## 4. 关键原理：单周期 CPI=1

### 时钟周期计算
```
T_clock = T_pcq + T_imem + T_RFread + T_ALU + T_DMem + T_RFwrite + T_setup
        = T_pcq_pc + T_instruction_fetch + T_regfile_read + T_alu_op
          + T_data_memory + T_regfile_write + T_setup
```

**关键路径**经过 `lw` 指令：PC → 指令存储器 → 寄存器堆读 → ALU → 数据存储器 → 多路器 → 寄存器堆写

### 控制信号生成
控制器分为两层：
1. **主译码器 `maindec`**：根据 `opcode[6:0]` 生成 11 位控制向量
   ```
   {RegWrite, ImmSrc[1:0], ALUSrc, MemWrite, ResultSrc[1:0], Branch, ALUOp[1:0], Jump}
   ```
2. **ALU 译码器 `aludec`**：根据 `ALUOp`、`funct3`、`funct7b5` 生成 3 位 `ALUControl`

## 5. 架构图

```mermaid
flowchart TD
    PC[PC Register<br/>flopr]
    PC --> IMEM[Instruction Memory<br/>imem]
    IMEM --> INSTR[Instr]
    INSTR --> CTRL[Controller<br/>maindec + aludec]
    INSTR --> RF[Register File<br/>regfile]
    CTRL --> RF
    
    RF --> SRCA[SrcA]
    RF --> SRCB_Write[WriteData]
    
    INSTR --> EXT[Immediate Extender<br/>extend]
    EXT --> IMMX[ImmExt]
    
    SRCB_Write --> MUXB{ALUSrc<br/>mux2}
    IMMX --> MUXB
    MUXB --> SRCB[SrcB]
    
    SRCA --> ALU[ALU]
    SRCB --> ALU
    CTRL --> ALUCTRL[ALUControl]
    ALUCTRL --> ALU
    
    ALU --> ALURES[ALUResult]
    ALURES --> DMEM[Data Memory<br/>dmem]
    DMEM --> RDATA[ReadData]
    
    ALURES --> MUXR{ResultSrc<br/>mux3}
    RDATA --> MUXR
    PCPLUS4[PCPlus4] --> MUXR
    MUXR --> RESULT[Result]
    RESULT --> RF
    
    ALU --> ZERO[Zero]
    ZERO --> CTRL
    CTRL --> PCSRC[PCSrc]
    
    PCPLUS4 -.-> ADD4[+4 adder]
    PC -.-> ADD4
    ADD4 --> PCPLUS4
    
    PC -.-> ADDB[+branch adder]
    IMMX -.-> ADDB
    ADDB --> PCTGT[PCTarget]
    
    PCSRC --> MUXPC{PCSrc<br/>mux2}
    PCPLUS4 --> MUXPC
    PCTGT --> MUXPC
    MUXPC --> PCNEXT[PCNext]
    PCNEXT -.-> PC
```

## 6. 仿真说明

### ModelSim 仿真步骤
```bash
# 1. 进入单周期包目录
cd riscv_packages/1_single_cycle

# 2. 编译所有源文件
vlog -sv rtl/*.sv tb/*.sv

# 3. 启动仿真（注意：testbench 通过 $readmemh 加载 test/example.txt）
vsim -voptargs="+acc" testbench

# 4. 运行仿真
run -all
```

### VCS 仿真步骤
```bash
# 1. 进入单周期包目录
cd riscv_packages/1_single_cycle

# 2. 编译（需要将 test/example.txt 放到仿真工作目录，或修改 imem.sv 路径）
vcs -sverilog -full64 rtl/*.sv tb/*.sv -o simv

# 3. 运行
./simv
```

### 测试预期结果
仿真运行后，应看到输出：
```
Simulation succeeded
```
测试程序验证：在地址 216 (0xD8) 处写入值 4140 (0x102C) 时判定成功。

**注意**：`imem.sv` 使用 `$readmemh("example.txt", RAM)` 加载测试程序。请确保 `example.txt` 在仿真工作目录中，或将 `test/example.txt` 复制到仿真运行目录。

## 7. 文件结构
```
1_single_cycle/
├── rtl/              # 14 个可综合 .sv 文件
├── tb/               # 2 个 testbench 文件 (testbench.sv, top.sv)
├── test/             # example.txt 测试程序
├── raw_cleaned.txt   # PDF 提取的原始清理文本（供参考）
└── README.md         # 本文件
```
