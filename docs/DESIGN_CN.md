# SWI Einfach Circos 设计说明

## 1. Circos 与 MATLAB 的关系

Circos 不是 MATLAB 包。它是独立的 Perl 命令行绘图软件。MATLAB App 在这里扮演前端角色：

1. 读取节点、矩阵、已有边文件。
2. 生成 Circos 所需文本文件。
3. 可选调用 Perl/Circos。
4. 显示输出图像。

## 2. 数据模型

### 节点表

节点表是所有操作的基准，推荐字段为：

```text
Index, Label, Group, R, G, B
```

- `Index`: 节点序号，对应 Circos 里的 `hs1`, `hs2`。
- `Label`: 图上显示的脑区/ROI 名称。
- `Group`: 脑网络或模块名称，用于自动分组间距和批量配色。
- `R/G/B`: 节点颜色。

### 连边表

连边表推荐字段为：

```text
Source, Target, GroupName, Weight, Enabled
```

- `Source` / `Target`: 节点序号。
- `GroupName`: 连边组。一个组对应一个 Circos `<link>` 块。
- `Weight`: 原矩阵值，可用于排序、筛选，未来可映射到透明度或宽度。
- `Enabled`: 是否导出该条边。

## 3. 为什么不直接手勾 160 x 160 矩阵

160 x 160 矩阵有 25,600 个格子。即使只看上三角，也有 12,720 个候选连接。手动在矩阵里点选会非常低效，也容易漏选。

更推荐的交互是：

1. 导入矩阵。
2. 用阈值、Top N、正负连接、组间连接规则生成候选边。
3. 把候选边显示成长表。
4. 在表格里排序、搜索、批量启用/禁用。
5. 把边分配到一个或多个连边组。

矩阵热图可以作为辅助视图，但不应作为主要编辑界面。

## 4. 多组连边

多组连边是这个工具的核心能力。例子：

```text
positive   -> edge_positive.txt   -> red link block
negative   -> edge_negative.txt   -> blue link block
NBS_1      -> edge_NBS_1.txt      -> purple link block
NBS_2      -> edge_NBS_2.txt      -> green link block
```

导出时，每个 `GroupName` 会生成一个独立 edge 文件和一个独立 `<link>` 配置块。

## 5. 导入方式

建议同时支持：

- 文件导入：正式、可复现，适合论文项目。
- MATLAB workspace 导入：适合分析刚跑完时快速试图。
- 手动编辑：适合补边、删边、改颜色。

第一版原型优先支持文件和 workspace；正式版再强化手动交互。

## 6. 后续可扩展功能

- 连边颜色按组手动调色。
- 节点颜色按脑网络批量调色。
- 支持 p 矩阵 + effect 矩阵组合筛选。
- 支持 NBS 输出结构自动解析。
- 导出 PNG、SVG、PDF。
- 图像预览区显示最新 Circos 输出。
- 将程序式 GUI 升级为 `.mlapp`。

