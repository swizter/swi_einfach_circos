# paint.conf 生成逻辑

`swiWritePaintConf.m` 会根据节点表和连边组自动写出 Circos 配置。

## 自动部分

- `karyotype = node_auto.txt`
- 每个连边组生成一个 `<link>` 块
- 节点分组发生变化的位置生成 `<pairwise>` 间距
- label 大小、弦半径、节点环厚度来自 `swiDefaultOptions.m`

## 设计原则

用户界面不直接要求用户编辑 `paint.conf`。用户只需要维护：

- 节点表
- 连边表
- 连边组颜色
- 样式参数

配置文件由程序生成。这样可以减少括号不闭合、文件名写错、节点编号错位等问题。

