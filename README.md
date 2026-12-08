# 共用探头总线的硬时间槽与可回查换标

台架分开保存 A 的时槽通知、数据就绪边沿、两条 MISO 的合成输入和工作站事务。 采集记录为本地合成数据。回放时钟周期为 `clk` 10 ns。

`slot_notice` 标记 `notice_id` 已被时槽源预报。`drdy` 标记 A 的 `sample_id` 到达。`request_kind` 的 0、1、2 分别表示 B 校准、B 取样和查问实际代。`take` 是工作站接收许可。MISO 信号列用于验证采集线电平，设备回读行为可随片选和时钟独立驱动。 `quiet` 宣告自采样拍起连续 `quiet_ticks` 拍无 A 就绪事件。

## 记录格式

- `slot-before-readback`。B 意图已提交后出现 A 的最短通知到达工况，回读 MISO 和 A 号分别变化。
- `lookup-across-reset`。第二次校准恰在 A 时槽的一侧到达，控制器复位之后工作站带原身份查问。

`captures/` 中每行是所有信号在一次输入变化时的快照。第一列为相对起点的十进制 ns 数，其他各列按下表顺序用十六进制表示。未列出的时刻保持上一组值。时钟由波形台架自己产生。

| 信号 | 位宽 |
| --- | ---: |
| `reset` | 1 |
| `slot_notice` | 1 |
| `notice_id` | 8 |
| `drdy` | 1 |
| `sample_id` | 8 |
| `miso_a` | 1 |
| `miso_b` | 1 |
| `request_valid` | 1 |
| `request_kind` | 2 |
| `request_id` | 8 |
| `cal_gen` | 4 |
| `payload` | 16 |
| `take` | 1 |
| `quiet` | 1 |
| `quiet_ticks` | 8 |

## 离线运行

工具版本为 Icarus Verilog 11.0、Yosys 0.23，使用 GNU Make。输入记录的 VCD 和探针的综合网表默认写入 `out/`。

```sh
make trace CASE=slot-before-readback
make synth
```

将 `CASE` 切换到另外一份采集记录即可独立回放。`trace` 显示原始线序和信号变化。`synth` 默认使用 `rtl/capture_tap.v` 的单拍输入探针。可指定 `TOP`、`RTL` 和 `OUT`，分别设置 Verilog 顶层、源码列表和输出目录。
