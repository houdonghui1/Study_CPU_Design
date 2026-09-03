# 多周期 RISC-V 处理器 (Multicycle RISC-V Processor)

> 来源：Exercise 7.25（基础版）+ Exercise 7.27（扩展版），《Digital Design and Computer Architecture: RISC-V Edition》

## 1. 架构概述

多周期 RISC-V 处理器将**每条指令的执行分解为多个时钟周期**，通过有限状态机（FSM）控制数据通路的复用。

### 核心设计思想
- **硬件复用**：ALU、存储器等资源在不同周期复用，降低硬件成本
- **FSM 控制**：主状态机 `mainfsm` 根据当前指令和状态生成控制信号
- **CPI 不固定**：不同指令需要不同周期数（如 `lw` 需 5 周期，`R-type` 需 4 周期）
- **关键路径短**：每个周期只完成一个阶段（取指/译码/执行/访存/写回），时钟频率可显著提高

### 包内两套实现
1. **基础版 (7.25)**：`riscv` + `controller` + `maindec` + `datapath` + `hazard` 等
   - 支持 `lw`, `sw`, `R-type`, `addi`, `beq`, `jal`
2. **扩展版 (7.27)**：`riscvmulti` + `controller` + `mainfsm` + `datapath` + `lsu` + `bu` 等
   - 新增 `xor`, `sll`, `srl`, `sra`, `bne`, `blt`, `bge`, `bltu`, `bgeu`
   - 新增 `lbu`（无符号字节加载）、`sb`（字节存储）
   - 新增 `jalr`（寄存器跳转）

## 2. 模块清单

### 基础版 (7.25) 模块
| 文件 | 功能 |
|------|------|
| `riscv.sv` | 顶层模块（基础版） |
| `controller.sv` | 控制器，组合 maindec + aludec |
| `maindec.sv` | 主译码器 |
| `aludec.sv` | ALU 译码器 |
| `datapath.sv` | 数据通路 |
| `hazard.sv` | 数据冒险处理单元（多周期版本用于顺序控制） |
| `regfile.sv` | 寄存器堆 |
| `adder.sv` | 加法器 |
| `extend.sv` | 立即数扩展 |
| `flopr.sv`, `flopenr.sv`, `flopenrc.sv`, `floprc.sv` | 各类带使能/复位的寄存器 |
| `mux2.sv`, `mux3.sv` | 多路器 |
| `imem.sv`, `dmem.sv` | 指令/数据存储器 |
| `alu.sv` | ALU |

### 扩展版 (7.27) 模块（新增）
| 文件 | 功能 |
|------|------|
| `riscvmulti.sv` | 顶层模块（扩展版） |
| `mainfsm.sv` | **主 FSM 状态机**（替代 maindec） |
| `instrdec.sv` | 指令译码器（生成 ImmSrc） |
| `lsu.sv` | Load/Store Unit（区分 lbu 和 lw） |
| `bu.sv` | Branch Unit（多种分支条件） |
| `zeroextend.sv` | 零扩展（用于 lbu） |
| `mux4.sv` | 四选一多路器 |
| `mem.sv` | 统一存储器（指令+数据共用） |

### Testbench (`tb/`)
| 文件 | 功能 |
|------|------|
| `testbench.sv` | 测试台，加载测试程序并验证 |
| `top.sv` | 例化 riscvmulti + mem 的顶层封装 |

## 3. 支持的指令集

### 基础版 (7.25)
| 类型 | 指令 |
|------|------|
| R-type | `add`, `sub`, `and`, `or` |
| I-type ALU | `addi` |
| Load/Store | `lw`, `sw` |
| Branch | `beq` |
| Jump | `jal` |

### 扩展版 (7.27) 新增
| 类型 | 指令 |
|------|------|
| R-type | `xor`, `sll`, `srl`, `sra`, `slt` |
| Branch | `bne`, `blt`, `bge`, `bltu`, `bgeu` |
| Load/Store | `lbu`, `sb` |
| Jump | `jalr` |

## 4. 关键原理：FSM 状态转换

### Main FSM 状态机（mainfsm.sv）

```
                  ┌─────────┐
                  │  FETCH  │ ← reset
                  └────┬────┘
                       │
                  ┌────▼────┐
                  │ DECODE  │
                  └────┬────┘
        ┌─────────────┼────────────┬────────┬────────┐
        ▼             ▼            ▼        ▼        ▼
    ┌───────┐    ┌─────────┐  ┌─────────┐ ┌─────┐ ┌─────┐
    │MEMADR │    │EXECUTER │  │EXECUTEI │ │ BEQ │ │ JAL │
    └───┬───┘    └────┬────┘  └────┬────┘ └──┬──┘ └──┬──┘
   lw/sw │           │            │           │       │
   ┌─┴─┐        ┌────▼────┐  ┌───▼────┐      │       │
   ▼   ▼        │  ALUWB  │  │ ALUWB  │      │       │
 MEMR MEMW       └────┬────┘  └───┬────┘      │       │
   │   │             │           │            │       │
   ▼   │             │           │            │       │
 MEMW │             │           │            │       │
   │   │             │           │            │       │
   ▼   ▼             ▼           ▼            ▼       ▼
 ┌──────────────────────────────────────────────────────┐
 │                     FETCH                            │
 └──────────────────────────────────────────────────────┘
```

### 状态说明
| 状态 | 功能 | 控制信号 |
|------|------|---------|
| `FETCH` | 取指令，PC→IR | ALUSrcA=00, ALUSrcB=10, IRWrite=1, PCUpdate=1 |
| `DECODE` | 译码，PC+4 | ALUSrcA=01, ALUSrcB=01 |
| `MEMADR` | 计算访存地址 | ALUSrcA=10, ALUSrcB=01 |
| `MEMREAD` | 读存储器→Result | AdrSrc=1 |
| `MEMWRITE` | 写存储器 | MemWrite=1, AdrSrc=1 |
| `MEMWB` | 数据写回寄存器 | ResultSrc=01, RegWrite=1 |
| `EXECUTER` | R-type ALU 运算 | ALUSrcA=10, ALUOp=10 |
| `EXECUTEI` | I-type ALU 运算 | ALUSrcA=10, ALUSrcB=01, ALUOp=10 |
| `ALUWB` | ALU 结果写回 | ResultSrc=00, RegWrite=1 |
| `BEQ` | 条件分支判断 | Branch=1 |
| `JAL` | 跳转并链接 | ALUSrcA=01, ALUSrcB=10, PCUpdate=1 |

### CPI 分析
| 指令 | 周期数 |
|------|--------|
| `lw` | 5 (FETCH→DECODE→MEMADR→MEMREAD→MEMWB) |
| `sw` | 4 (FETCH→DECODE→MEMADR→MEMWRITE) |
| R-type | 4 (FETCH→DECODE→EXECUTER→ALUWB) |
| `addi` | 4 (FETCH→DECODE→EXECUTEI→ALUWB) |
| `beq` | 3 (FETCH→DECODE→BEQ) |
| `jal` | 4 (FETCH→DECODE→JAL→ALUWB) |

平均 CPI ≈ 4（取决于程序指令组合）

## 5. 架构图

```mermaid
flowchart TD
    subgraph Control["控制器 (controller.sv)"]
        FSM[mainfsm<br/>FSM 状态机]
        AD[aludec<br/>ALU译码器]
        ID[instrdec<br/>指令译码器]
    end
    
    subgraph Datapath["数据通路 (datapath.sv)"]
        PC[PC Register]
        IR[IR Register<br/>指令寄存器]
        RF[Register File<br/>regfile]
        EXT[Extend<br/>立即数扩展]
        ALU[ALU]
        RES[Result Register]
        MDR[Memory Data Register]
    end
    
    subgraph Mem["存储器"]
        MEM[mem<br/>统一存储器]
    end
    
    subgraph Extended["扩展单元 (7.27)"]
        LSU[lsu<br/>Load/Store Unit]
        BU[bu<br/>Branch Unit]
        ZE[zeroextend<br/>零扩展]
    end
    
    PC --> MEM
    MEM --> IR
    IR --> Control
    IR --> RF
    IR --> EXT
    IR --> ID
    
    RF --> ALU
    EXT --> ALU
    Control --> ALU
    
    ALU --> RES
    ALU --> MEM
    MEM --> MDR
    
    RES --> RF
    MDR --> RF
    
    ALU --> BU
    BU --> Control
    
    FSM -->|控制信号| PC
    FSM -->|IRWrite| IR
    FSM -->|RegWrite| RF
    FSM -->|MemWrite| MEM
```

## 6. 仿真说明

### ModelSim 仿真（扩展版 7.27）
```bash
cd riscv_packages/2_multicycle

# 编译所有源文件（注意：riscv.sv 和 riscvmulti.sv 同名会被冲突，建议分目录测试）
# 扩展版使用 riscvmulti + mem + mainfsm 等
vlog -sv rtl/mainfsm.sv rtl/instrdec.sv rtl/aludec.sv rtl/controller.sv \
        rtl/datapath.sv rtl/riscvmulti.sv rtl/regfile.sv rtl/adder.sv \
        rtl/extend.sv rtl/zeroextend.sv rtl/flopr.sv rtl/flopenr.sv \
        rtl/mux2.sv rtl/mux3.sv rtl/mux4.sv rtl/mem.sv rtl/alu.sv \
        rtl/lsu.sv rtl/bu.sv \
        tb/testbench.sv tb/top.sv

vsim -voptargs="+acc" testbench
run -all
```

### VCS 仿真
```bash
cd riscv_packages/2_multicycle

vcs -sverilog -full64 \
    rtl/mainfsm.sv rtl/instrdec.sv rtl/aludec.sv rtl/controller.sv \
    rtl/datapath.sv rtl/riscvmulti.sv rtl/regfile.sv rtl/adder.sv \
    rtl/extend.sv rtl/zeroextend.sv rtl/flopr.sv rtl/flopenr.sv \
    rtl/mux2.sv rtl/mux3.sv rtl/mux4.sv rtl/mem.sv rtl/alu.sv \
    rtl/lsu.sv rtl/bu.sv \
    tb/testbench.sv tb/top.sv -o simv

./simv
```

**注意**：
- `mem.sv` 使用 `$readmemh("example.txt", RAM)` 加载测试程序
- 请将 `test/example.txt` 复制到仿真工作目录
- 基础版(7.25) 使用 `riscv` + `imem`/`dmem`，扩展版(7.27) 使用 `riscvmulti` + `mem`，两者不能混用

## 7. 与单周期版本的差异

| 特性 | 单周期 | 多周期 |
|------|--------|--------|
| CPI | 1（固定） | 3-5（可变） |
| 时钟周期 | 长（=最慢指令时间） | 短（=单阶段时间） |
| 硬件复用 | 无 | ALU/存储器复用 |
| 控制方式 | 组合逻辑 | FSM 状态机 |
| 寄存器堆 | 1读1写/周期 | 多周期内多次访问 |
| 关键路径 | PC→IMEM→RF→ALU→DMEM→RF | 单阶段路径 |

## 8. 文件结构
```
2_multicycle/
├── rtl/
│   ├── 基础版模块: riscv.sv, controller.sv, maindec.sv, aludec.sv,
│   │               datapath.sv, hazard.sv, regfile.sv, ...
│   └── 扩展版模块: riscvmulti.sv, mainfsm.sv, instrdec.sv, lsu.sv,
│                   bu.sv, zeroextend.sv, mux4.sv, mem.sv
├── tb/
│   ├── testbench.sv
│   └── top.sv            # 例化 riscvmulti
├── test/
│   └── example.txt       # 测试程序
├── raw_cleaned.txt
└── README.md
```
