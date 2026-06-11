# SWI Einfach Circos 使用说明

## 1. 启动 GUI

在 MATLAB 中运行：

```matlab
cd('C:\path\to\swi_einfach_circos')
addpath(genpath(pwd))
swi_einfach_circos
```

## 2. 第一次测试

推荐流程：

1. 点击 `Check dependencies`。
2. 点击 `Load example file`。
3. 在 `PNG output path` 中填写输出图片路径。
4. 点击 `Export PNG file`。

内置示例使用 OSAS 风格：

```text
examples/osas_style/node.txt
examples/osas_style/edge_enhance.txt
examples/osas_style/edge_reduce.txt
examples/osas_style/edge_alternation_or_contradict.txt
```

三组边分别为：

```text
enhance                    red,  transparency 0.3
reduce                     blue, transparency 0.3
alternation_or_contradict  gray, transparency 0.6
```

## 3. 界面结构

左侧：

```text
Dependencies
Load nodes
Load edges
Edge group summary
```

中间：

```text
Node table
Selected edge group details
```

右侧：

```text
Export
Status
Guide
```

## 4. 节点

节点表的标准字段是：

```text
Index, Label, Group, R, G, B
```

也可以读取 Circos 风格的 node 文件，例如：

```text
chr - hs1 anterior-DMN 0 1000000 173,216,230
```

## 5. 连边组

每个 edge group 对应一个 Circos `<link>` 块和一个 `edge_*.txt` 文件。

摘要表字段：

```text
Name, R, G, B, Transparency, Connectivity, EdgeCount, Expanded
```

- `Name`: 组名。
- `R/G/B`: 该组边的 RGB 颜色。
- `Transparency`: 透明度，范围 0 到 1；Circos 中 `0=不透明`，`1=完全透明`。
- `Connectivity`: 该组边来自哪个矩阵或 edge 文件。
- `EdgeCount`: 该组边数量。
- `Expanded`: 是否在中间详情表展开。

点击 `Details` 可以展开或闭合当前选中的 edge group。

点击 `Color` 可以为当前选中的 edge group 选择颜色；选中该行任意单元格都可以。

## 6. 导出

`Export PNG file` 会执行以下步骤：

1. 在 `buffer/` 中写入临时 Circos 项目文件。
2. 通过 MATLAB `system()` 调用 Perl/Circos。
3. 将生成的 PNG 复制到 `PNG output path`。
4. 生成 `buffer/circos_run_log.txt`。

如果勾选 `Export project files`，导出 PNG 后会额外询问项目保存位置，并复制：

```text
node_auto.txt
edge_*.txt
paint_auto.conf
circos_run_log.txt
```

## 7. Circos 依赖

安装和检查说明见：

```text
docs/CIRCOS_INSTALL_CN.txt
```

GUI 中的 `Check dependencies` 会检查：

- `perl -v`
- `Circos bin path` 是否存在

## 8. 脚本示例

```matlab
cd('C:\path\to\swi_einfach_circos')
addpath(genpath(pwd))
files = run_example_export();
```

如果希望脚本直接调用 Circos：

```matlab
opts = struct();
opts.circosBin = 'C:\Applications\circos\circos-0.69-9\bin\circos';
opts.runCircos = true;
opts.outputFile = 'circos_output.png';
files = run_example_export(opts);
```

脚本输出目录：

```text
examples/example_export/
```

该目录是生成物，不需要提交到 GitHub。
