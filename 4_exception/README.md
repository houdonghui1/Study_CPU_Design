# 异常处理扩展 RISC-V 处理器 (Exception Handling Extension)

> 来源：Exercise 7.47, 《Digital Design and Computer Architecture: RISC-V Edition》
> 基础架构：多周期 RISC-V 处理器 (Exercise 7.27)

## 1. 架构概述

本包在多周期 RISC-V 处理器基础上，**新增 misaligned load（地址未对齐加载）异常处理机制**。

### 核心设计思想
- **异常检测**：当 `lw` 指令计算的访存地址最低2位不为0时，触发 `Misaligned` 异常
- **Trap 流程**：PC <- mtvec（异常处理程序入口），保存 mcause（异常原因）和 mepc（异常PC）
- **FSM 扩展**：在 MemAdr 状态后检查 Misaligned，若为真则跳转到 MISALIGNED 状态
- **Result mux 扩展**：新增 `ResultSrc=11` 选项，选择 mtvec 作为结果

## 2. 异常处理流程

```mermaid
sequenceDiagram
    participant PC
    participant FSM
    participant ALU
    participant Mem
    Note over FSM: 正常执行 lw x2, 0(x1)
    FSM->>PC: FETCH: PC 取指
    FSM->>ALU: DECODE: PC+4
    FSM->>ALU: MEMADR: ALUOut = rs1 + imm (计算地址)
    Note over ALU: 检查 ALUResult[1:0]
    alt ALUResult[1:0] == 0 (对齐)
        FSM->>Mem: MEMREAD: Data = Mem[ALUOut]
        FSM->>PC: MEMWB: rd = Data
    else ALUResult[1:0] != 0 (未对齐!)
        Note over FSM: 触发 Misaligned 异常
        FSM->>PC: MISALIGNED: PC <- mtvec (0x100)
        FSM->>FSM: mcause <- 4 (misaligned load cause code)
        FSM->>FSM: mepc <- OldPC (异常发生时的PC)
        Note over FSM: 跳转到异常处理程序
    end
```

## 3. 模块清单

### 修改的模块（相对于多周期7.27）
| 文件 | 修改内容 |
|------|---------|
| `mainfsm.sv` | 新增 `MISALIGNED` 状态，新增 `CauseWrite`/`EPCWrite` 输出，新增 `Misaligned` 输入 |
| `controller.sv` | 新增 `Misaligned` 输入，传递 `CauseWrite`/`EPCWrite` 到 datapath |
| `datapath.sv` | 新增 `mtvec`/`mcause`/`mepc` 寄存器，Result mux 扩展为4选一(mux4) |
| `riscvmulti.sv` | 顶层连接 Misaligned/CauseWrite/EPCWrite 信号 |

### 新增的硬件
| 硬件 | 说明 |
|------|------|
| `mtvec` 寄存器 | 异常处理程序入口地址（本实现固定为 0x100） |
| `mcause` 寄存器 | 异常原因码（4 = misaligned load），带 CauseWrite 使能 |
| `mepc` 寄存器 | 异常发生时的 PC（OldPC），带 EPCWrite 使能 |
| `Misaligned` 检测器 | `assign Misaligned = (ALUResult[1:0] != 2'b00)` |
| 4选1 Result mux | `ResultSrc=11` 时选择 mtvec |

## 4. FSM 状态机扩展

### 扩展后状态转换
```
FETCH -> DECODE -> MEMADR --+-> MEMWRITE -> FETCH            (sw)
                           |-> MEMREAD  -> MEMWB -> FETCH    (lw, aligned)
                           +-> MISALIGNED -> FETCH           (lw, misaligned!)
```

### MISALIGNED 状态控制信号
| 信号 | 值 | 说明 |
|------|---|------|
| `ResultSrc` | `11` | 选择 mtvec 作为 Result |
| `PCUpdate` | `1` | PC <- Result (即 mtvec) |
| `CauseWrite` | `1` | mcause <- 4 |
| `EPCWrite` | `1` | mepc <- OldPC |
| `RegWrite` | `0` | 不写寄存器堆 |
| `MemWrite` | `0` | 不写存储器 |

## 5. RISC-V 异常机制原理

### Trap（陷入）流程
1. **检测异常**：硬件在 MEMADR 状态计算访存地址后，检测 `Misaligned` 信号
2. **保存上下文**：
   - `mepc` <- 异常指令的 PC（OldPC，用于后续恢复）
   - `mcause` <- 异常原因码（4 = misaligned load）
3. **跳转到处理程序**：`PC` <- `mtvec`（机器模式陷阱向量基址寄存器）
4. **执行处理程序**：软件处理异常（如打印错误信息、修复地址、终止程序）
5. **返回**：执行 `mret` 指令，`PC` <- `mepc`（本实现未包含 mret 指令，可作为扩展）

### 异常原因码 (mcause)
| 编码 | 异常类型 |
|------|---------|
| 0 | Instruction address misaligned |
| 2 | Illegal instruction |
| 3 | Breakpoint |
| **4** | **Load address misaligned**（本实现） |
| 6 | Store/AMO address misaligned |

## 6. 架构图

```mermaid
flowchart TD
    subgraph Datapath
        PC[PC Register pcreg]
        ALU[ALU]
        ALUOut[ALUOut Register]
        ResMux{ResultSrc mux4}
        RegFile[Register File]
    end

    subgraph Exception["异常处理硬件"]
        MTVEC[mtvec 0x100]
        MCAUSE[mcause cause=4]
        MEPC[mepc OldPC]
        MisalignDet{Misaligned ALUResult1:0 != 0}
    end

    ALU --> ALUOut
    ALUOut --> MisalignDet
    MisalignDet -->|Misaligned=1| FSM[mainfsm]

    MTVEC --> ResMux
    ALUOut --> ResMux
    Data --> ResMux
    ALUResult --> ResMux

    ResMux -->|ResultSrc=11| PC
    ResMux --> RegFile

    FSM -->|CauseWrite| MCAUSE
    FSM -->|EPCWrite| MEPC
    FSM -->|PCUpdate| PC
```

## 7. 仿真说明

### ModelSim 仿真
```bash
cd riscv_packages/4_exception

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
cd riscv_packages/4_exception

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
- `mem.sv` 使用 `$readmemh("example.txt", RAM)` 加载测试程序，请将 `test/example.txt` 复制到仿真工作目录
- 测试 misaligned 异常时，需修改测试程序使 `lw` 访问非4字节对齐地址（如 `lw x2, 1(x0)`）

## 8. 与多周期版本的差异

| 特性 | 多周期 (7.27) | 异常处理 (7.47) |
|------|--------------|----------------|
| FSM 状态数 | 12 | 13 (新增 MISALIGNED) |
| Result mux | 3选1 | 4选1 (新增 mtvec 选项) |
| 控制信号 | 无异常信号 | 新增 CauseWrite/EPCWrite/Misaligned |
| CSR 寄存器 | 无 | mtvec/mcause/mepc |
| 异常处理 | 不支持 | 支持 misaligned load 异常 |

## 9. 文件结构
```
4_exception/
├── rtl/
│   ├── mainfsm.sv       # [修改] 新增 MISALIGNED 状态
│   ├── controller.sv    # [修改] 新增异常信号传递
│   ├── datapath.sv      # [修改] 新增 mtvec/mcause/mepc
│   ├── riscvmulti.sv    # [修改] 顶层连接异常信号
│   └── (其余模块与多周期7.27相同)
├── tb/
│   ├── testbench.sv
│   └── top.sv
├── test/
│   └── example.txt
└── README.md
```
