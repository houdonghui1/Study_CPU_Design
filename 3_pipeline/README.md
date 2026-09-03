# 五级流水线 RISC-V 处理器 (Pipelined RISC-V Processor)

> 来源：Exercise 7.43, 《Digital Design and Computer Architecture: RISC-V Edition》

## 1. 架构概述

五级流水线 RISC-V 处理器将指令执行分为 5 个阶段，**多条指令在不同阶段并行执行**，理论上 CPI = 1（理想情况）。

### 五级流水线
1. **Fetch (F)**：取指令，更新 PC
2. **Decode (D)**：译码，读寄存器堆
3. **Execute (E)**：ALU 运算，计算分支目标
4. **Memory (M)**：访存（load/store）
5. **Writeback (W)**：结果写回寄存器堆

### 核心设计思想
- **流水线寄存器**：每级之间插入寄存器（`regD`, `regE`, `regM`, `regW`），隔离各级
- **控制信号逐级传递**：`controlregE/M/W` 将控制信号沿流水线传递
- **冒险处理单元 (hazard)**：处理数据冒险、控制冒险、结构冒险
- **吞吐量提升**：时钟周期 = 单级最长时间，而非指令总时间

## 2. 模块清单

### 可综合 RTL 源码 (`rtl/`)
| 文件 | 功能 |
|------|------|
| `riscv.sv` | 顶层模块，连接控制器、数据通路、冒险单元 |
| `controller.sv` | 流水线控制器，控制信号逐级传递 |
| `maindec.sv` | 主译码器 |
| `aludec.sv` | ALU 译码器 |
| `datapath.sv` | 数据通路，含五级流水线寄存器 |
| `hazard.sv` | **冒险检测与处理单元**（转发+暂停+冲刷） |
| `regfile.sv` | 32×32 寄存器堆 |
| `adder.sv` | 加法器（PC+4、分支目标） |
| `extend.sv` | 立即数扩展（I/S/B/J/U 型，3位ImmSrc） |
| `flopr.sv` | 带复位寄存器 |
| `flopenr.sv` | 带使能+复位寄存器 |
| `flopenrc.sv` | 带使能+复位+清零寄存器 |
| `floprc.sv` | 带复位+清零寄存器 |
| `mux2.sv` | 二选一多路器 |
| `mux3.sv` | 三选一多路器（用于转发） |
| `imem.sv` | 指令存储器 |
| `dmem.sv` | 数据存储器 |
| `alu.sv` | ALU |

### Testbench (`tb/`)
| 文件 | 功能 |
|------|------|
| `testbench.sv` | 测试台，加载测试程序并验证 |
| `top.sv` | 例化 riscv + imem + dmem 的顶层 |

## 3. 支持的指令集

| 类型 | 指令 | 说明 |
|------|------|------|
| **R-type** | `add`, `sub`, `and`, `or`, `xor`, `slt` | 寄存器运算 |
| **I-type ALU** | `addi` | 立即数加法 |
| **Load/Store** | `lw`, `sw` | 访存 |
| **Branch** | `beq` | 条件分支 |
| **Jump** | `jal` | 跳转并链接 |
| **Upper Imm** | `lui` | 加载立即数高位 |

## 4. 关键原理：冒险处理

### 4.1 数据冒险 (Data Hazard)

#### 转发 (Forwarding)
当后续指令需要前一指令的结果，但结果尚未写回寄存器堆时，从流水线中间级**转发**结果。

```mermaid
flowchart LR
    subgraph 转发路径
        M[M 级结果<br/>ALUResultM] -->|ForwardAE=10| E1[E 级 SrcA]
        W[W 级结果<br/>ResultW] -->|ForwardAE=01| E2[E 级 SrcA]
    end
```

**转发逻辑** (hazard.sv)：
```systemverilog
if (Rs1E != 5'b0)
  if      ((Rs1E == RdM) & RegWriteM) ForwardAE = 2'b10;  // 从 M 级转发
  else if ((Rs1E == RdW) & RegWriteW) ForwardAE = 2'b01;  // 从 W 级转发
```

| ForwardAE/BE | 转发源 |
|-------------|--------|
| `2'b00` | 寄存器堆读出 (RD1E/RD2E) |
| `2'b01` | W 级结果 (ResultW) |
| `2'b10` | M 级结果 (ALUResultM) |

#### Load-Use 冒险（无法转发）
当 `lw` 后紧跟使用该数据的指令时，数据在 M 级末才可用，但 E 级已经需要，**必须暂停一个周期**。

```mermaid
sequenceDiagram
    participant F
    participant D
    participant E
    participant M
    participant W
    Note over F,M: lw x2, 0(x1)
    F->>D: IF
    D->>E: ID
    E->>M: EX
    M->>W: MEM (数据就绪)
    Note over F,M: add x3, x2, x4 (需要 x2)
    F->>D: IF
    D->>E: ID (需要 x2，但 M 级还没出)
    Note over D: 暂停！StallF=StallD=1, FlushE=1
    E->>M: 气泡
    M->>W: MEM (x2 就绪，转发到 E)
```

**Load-Use 检测**：
```systemverilog
assign lwStallD = ResultSrcEb0 & ((Rs1D == RdE) | (Rs2D == RdE));
assign StallD = lwStallD;   // 暂停 Decode
assign StallF = lwStallD;   // 暂停 Fetch
assign FlushE = lwStallD;  // 冲刷 Execute（插入气泡）
```

### 4.2 控制冒险 (Control Hazard)

当分支或跳转指令改变 PC 时，后续已取指的指令需要**冲刷**。

```systemverilog
assign FlushD = PCSrcE;  // 分支/跳转发生时，冲刷 Decode 级
assign FlushE = lwStallD | PCSrcE;  // 同时冲刷 Execute 级
```

**分支损失**：每次分支 taken 时损失 2 个周期（冲刷 D 和 E 级）。

## 5. 架构图

```mermaid
flowchart TD
    subgraph Fetch["Fetch 级"]
        PC[PC Register<br/>pcreg flopenr]
        PCMux{PCSrc mux2}
        Add4[+4 adder]
    end
    
    subgraph Decode["Decode 级"]
        RegD[regD flopenrc<br/>流水线寄存器]
        RF[Register File<br/>regfile]
        Ext[Extend<br/>立即数扩展]
    end
    
    subgraph Execute["Execute 级"]
        RegE[regE floprc<br/>流水线寄存器]
        FAEMux{ForwardA mux3}
        FBEMux{ForwardB mux3}
        ALU[ALU]
        BrAdd[Branch adder]
    end
    
    subgraph Memory["Memory 级"]
        RegM[regM flopr<br/>流水线寄存器]
        DMEM[Data Memory<br/>dmem]
    end
    
    subgraph Writeback["Writeback 级"]
        RegW[regW flopr<br/>流水线寄存器]
        ResMux{ResultSrc mux3}
    end
    
    subgraph Hazard["冒险单元 (hazard.sv)"]
        HU[Hazard Unit]
    end
    
    PC --> Add4
    Add4 --> RegD
    PC --> IMEM[Instruction Memory<br/>imem]
    IMEM --> RegD
    
    RegD --> RF
    RegD --> Ext
    RF --> RegE
    Ext --> RegE
    
    RegE --> FAEMux
    RegE --> FBEMux
    
    ResMux -->|ForwardAE=01| FAEMux
    RegM -->|ForwardAE=10| FAEMux
    ResMux -->|ForwardBE=01| FBEMux
    RegM -->|ForwardBE=10| FBEMux
    
    FAEMux --> ALU
    FBEMux --> ALU
    ALU --> RegM
    FBEMux --> RegM
    
    RegM --> DMEM
    DMEM --> RegW
    RegM --> RegW
    
    RegW --> ResMux
    ResMux --> RF
    
    HU -->|StallF| PC
    HU -->|StallD| RegD
    HU -->|FlushD| RegD
    HU -->|FlushE| RegE
    HU -->|ForwardAE| FAEMux
    HU -->|ForwardBE| FBEMux
```

## 6. 仿真说明

### ModelSim 仿真
```bash
cd riscv_packages/3_pipeline

# 编译所有源文件
vlog -sv rtl/*.sv tb/*.sv

# 启动仿真
vsim -voptargs="+acc" testbench

# 运行
run -all
```

### VCS 仿真
```bash
cd riscv_packages/3_pipeline

vcs -sverilog -full64 rtl/*.sv tb/*.sv -o simv
./simv
```

### 测试预期结果
仿真运行后应看到：
```
Simulation succeeded
```
测试程序验证：在地址 132 (0x84) 处写入值 `0xABCDE02E` 时判定成功。

**注意**：`imem.sv` 使用 `$readmemh("example.txt", RAM)` 加载测试程序，请将 `test/example.txt` 复制到仿真工作目录。

## 7. 与多周期版本的差异

| 特性 | 多周期 | 流水线 |
|------|--------|--------|
| CPI | 3-5（可变） | ≈1（理想），实际略高（冒险） |
| 吞吐量 | 1/(CPI×T_clk) | 1/T_clk |
| 硬件 | 资源复用 | 资源并行（5套流水线寄存器） |
| 冒险处理 | 无（顺序执行） | 转发+暂停+冲刷 |
| 控制方式 | FSM 状态机 | 流水线控制寄存器 |
| 分支损失 | 0 | 2 周期（taken 时） |
| Load-Use 暂停 | 0 | 1 周期 |

## 8. 文件结构
```
3_pipeline/
├── rtl/              # 18 个可综合 .sv 文件
├── tb/               # testbench.sv, top.sv
├── test/             # example.txt
├── raw_cleaned.txt
└── README.md
```
