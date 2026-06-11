# SWI Einfach Circos

A MATLAB front-end for building functional-connectivity Circos chord plots.

![Example Circos output](docs/images/example_circos_output.png)

![GUI overview](docs/images/gui_overview.png)

This project does not reimplement Circos. MATLAB is used to manage nodes, edge groups, colors, transparency, and export paths; Circos/Perl is still used as the rendering backend.

## What It Does

- Load node definitions from a Circos-style `node.txt` file or a table.
- Add multiple edge groups from 1/0 connectivity matrices.
- Edit each edge group's color and transparency.
- Preview node and edge tables in a MATLAB GUI.
- Export a PNG directly.
- Optionally export the intermediate Circos project files.
- Check whether Perl and the configured Circos path are available.

The built-in example uses the OSAS functional-connectivity Circos style:

- `enhance`: red, transparency `0.3`
- `reduce`: blue, transparency `0.3`
- `alternation_or_contradict`: light gray, transparency `0.6`

## Folder Layout

```text
core/                 Core MATLAB functions for reading, converting, and exporting Circos files
gui/                  MATLAB GUI prototype
examples/osas_style/  Built-in OSAS-style node and edge example
docs/                 Chinese usage, design, and Circos installation notes
templates/            Notes about generated Circos config structure
run_example_export.m  Scripted export example
swi_einfach_circos.m  GUI startup command
```

Generated files are intentionally ignored:

```text
buffer/
outputs/
examples/example_export/
```

## Requirements

- MATLAB, tested with MATLAB R2023b
- Strawberry Perl or another Perl available from the command line
- Circos, tested with `circos-0.69-9`
- Required Perl modules for Circos, especially `Config::General`, `GD`, and related dependencies

See:

```text
docs/CIRCOS_INSTALL_CN.txt
```

## Quick Start: GUI

In MATLAB:

```matlab
cd('C:\path\to\swi_einfach_circos')
addpath(genpath(pwd))
swi_einfach_circos
```

In the GUI:

1. Click `Check dependencies`.
2. Click `Load example file`.
3. Set `PNG output path`.
4. Click `Export PNG file`.

If `Export project files` is checked, the GUI will also ask where to save `node_auto.txt`, `edge_*.txt`, `paint_auto.conf`, and `circos_run_log.txt`.

## Quick Start: Script

```matlab
cd('C:\path\to\swi_einfach_circos')
addpath(genpath(pwd))
files = run_example_export();
```

To run Circos as part of the scripted example:

```matlab
opts = struct();
opts.circosBin = 'C:\Applications\circos\circos-0.69-9\bin\circos';
opts.runCircos = true;
opts.outputFile = 'circos_output.png';
files = run_example_export(opts);
```

The scripted export writes to:

```text
examples/example_export/
```

## Data Model

### Nodes

The normalized node table contains:

```text
Index, Label, Group, R, G, B
```

It is exported to Circos karyotype-like lines:

```text
chr - hs1 anterior-DMN 0 1000000 173,216,230
```

### Edge Groups

The normalized edge table contains:

```text
Source, Target, GroupName, Weight, Enabled
```

Each `GroupName` is exported as one `edge_<GroupName>.txt` file and one `<link>` block in `paint_auto.conf`.

The GUI also stores group-level visual fields:

```text
R, G, B, Transparency
```

Circos colors are written directly in RGBA format, for example:

```text
color = 255,0,0,0.300
```

## Notes

- Connectivity matrices are expected to be square 1/0 matrices.
- Nonzero matrix entries are treated as edges.
- Edge ribbon coordinates currently follow the OSAS example style: `20000 800000`.
- The GUI creates temporary project files in `buffer/` when exporting PNG files.
