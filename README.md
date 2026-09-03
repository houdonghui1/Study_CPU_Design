<div align="center">
<img src="image/0.png" alt="alt" width="90%" />
</div>

# Study_CPU_Design — RISC-V 处理器全流程设计实践

> 项目愿景：以 RISC-V 处理器为载体，完整实践 **微架构设计 → RTL Coding → 仿真验证 → FPGA 原型 → 数字后端** 的芯片全流程设计方法学。

## 1. 项目愿景与路线图

```mermaid
flowchart LR
    A[微架构设计<br/>规格制定·架构文档] --> B[RTL Coding<br/>SystemVerilog]
    B --> C[仿真验证<br/>VCS·Verdi·Testbench]
    C --> D[FPGA 原型<br/>Vivado·时序约束·上板调试]
    D --> E[数字后端<br/>综合·布局布线·STA·签核]
```

| 阶段 | 内容 | 状态 | 产出 |
|------|------|:----:|------|
| 微架构设计 + RTL + 仿真 | 五款渐进式处理器设计（见下） | ✅ 完成 | `1_single_cycle` ~ `5_csr` |
| FPGA 原型 | 流水线处理器上板（UART 打印、按键复位、存储映射外设） | 🚧 规划中 | `6_fpga` (待建) |
| 数字后端 | DC 综合 → ICC2/Innovus 布局布线 → PT STA 签核 → GDSII | 🚧 规划中 | `7_backend` (待建) |

## 2. 处理器设计阶梯（已完成）

五款处理器**逐级递进**，每一级都在前一级基础上引入新的体系结构概念，全部基于《Digital Design and Computer Architecture: RISC-V Edition》(Harris & Harris) 的习题：

| 目录 | 处理器 | 来源习题 | 核心学习点 |
|------|--------|----------|-----------|
| `1_single_cycle/` | 单周期 CPU | Ex 7.9 | CPI=1 的数据通路设计；关键路径 = `lw` 全路径；控制器分层（maindec + aludec） |
| `2_multicycle/` | 多周期 CPU | Ex 7.25 / 7.27 | FSM 控制数据通路；硬件复用降低成本；CPI 与指令类型相关；基础版 + 扩展版两套实现 |
| `3_pipeline/` | 五级流水线 CPU | Ex 7.43 | F/D/E/M/W 分级；流水线寄存器；数据/控制/结构冒险的转发、暂停、冲刷 |
| `4_exception/` | 异常处理扩展 | Ex 7.47 | misaligned load 异常检测；Trap 流程（mtvec / mcause / mepc）；FSM 异常状态 |
| `5_csr/` | CSR 扩展 | Ex 7.49 | CSR 寄存器文件；csrrs 指令的读-置位-写语义；FSM 扩展 CSR 读写周期 |

每级目录内含独立的 `README.md`（架构详解、模块清单、指令集、仿真说明）。

## 3. 目录结构

```
Study_CPU_Design/
├── 1_single_cycle/      # 单周期 CPU（Ex 7.9）
│   ├── rtl/             # 14 个可综合 SystemVerilog 模块
│   ├── tb/              # testbench + 顶层封装
│   ├── test/            # 机器码测试程序（example_i.txt 为 $readmemh 纯机器码格式）
│   └── sim/             # VCS + Verdi 仿真环境（Makefile 驱动）
├── 2_multicycle/        # 多周期 CPU（Ex 7.25 基础版 / 7.27 扩展版）
├── 3_pipeline/          # 五级流水线 CPU（Ex 7.43）
├── 4_exception/         # 异常处理扩展（Ex 7.47）
├── 5_csr/               # CSR 扩展（Ex 7.49）
├── 代码改动记录.txt      # 各阶段代码修改与调试记录
├── 答案中的处理器源码.md  # 教材参考答案源码（对照基准）
├── LICENSE
└── README.md            # 本文件
```

## 4. 仿真验证流程

### 工具链
- **仿真器**：VCS（`vcs -sverilog -full64 -debug_access+all -kdb`）
- **波形**：Verdi（FSDB 格式，KDB 数据库支持源码级调试）
- **备用**：ModelSim（各阶段 README 中有对应命令）

### 快速上手（以单周期为例）

```bash
cd 1_single_cycle/sim
make sim      # 编译 + 运行，成功输出 "Simulation succeeded"
make verdi    # 打开 Verdi 查看波形（源码窗口可拖拽信号到 nWave）
make clean    # 清理全部仿真产物
```

### 验证方法
- 每款 CPU 配套**自检测试程序**：程序末尾向约定地址写入魔数（如单周期向 `216` 写 `4140`），testbench 检测到即打印成功
- testbench 内置 **watchdog 超时保护**，程序跑飞时自动报错退出，避免仿真挂死
- 后续计划引入 **riscv-tests / ISA 级随机测试**，提升验证覆盖率

## 5. 后续规划

### FPGA 原型（`6_fpga`，规划中）
- 目标：将 `3_pipeline` 流水线处理器部署到 FPGA 开发板
- 内容：Vivado 工程、引脚约束 (XDC)、时钟约束、存储映射外设（UART/LED/按键）、片上存储替换 `$readmemh`

### 数字后端（`7_backend`，规划中）
- 目标：以流水线处理器为 design，走通 ASIC 后端全流程
- 内容：
  - Design Compiler / Genus 逻辑综合（时序、面积、功耗报告）
  - Innovus / ICC2 布局布线（floorplan、CTS、routing）
  - PrimeTime STA 签核、DRC/LVS 验证
  - 最终产出 GDSII

## 6. 参考资料

- 《Digital Design and Computer Architecture: RISC-V Edition》— Harris & Harris（主要教材，习题 7.9 ~ 7.49）
- RISC-V ISA Manual (Volume I: Unprivileged Spec)
- 各阶段目录下的 `README.md` 与 `raw_cleaned.txt`（教材原文提取）
