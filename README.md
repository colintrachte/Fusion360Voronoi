# ![Fusion360Voronoi](./resources/32x32.png) Voronoi Sketch Generator for Autodesk Fusion

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE.md)
[![Autodesk Fusion](https://img.shields.io/badge/Autodesk-Fusion-orange.svg)](https://www.autodesk.com/products/fusion-360)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS-blue.svg)](#installation)
[![Live Demo](https://img.shields.io/badge/Demo-Web%20Live%20Version-brightgreen.svg)](https://hanskellner.github.io/Fusion360Voronoi/Voronoi.html)

<p align="center">
  <img src="./images/VoronoiSketchGenerator_2022-Aug.jpg" alt="Voronoi pattern on a glass" width="48%" />
  <img src="./images/Voronoi_on_Sphere_2022-Aug-17_sm.jpg" alt="Voronoi pattern on a sphere" width="48%" />
</p>

An interactive add-in for **[Autodesk Fusion](https://www.autodesk.com/products/fusion-360)** that generates organic, customizable Voronoi diagrams directly inside your CAD design environment. Once generated, the Voronoi pattern is imported into a 2D sketch ready for extruding, cutting, embossing, or projecting onto complex 3D surfaces (curved bodies, cylinders, and spheres).

![Fusion Voronoi Add-In](./resources/Voronoi-tooltip.png)

---

## Table of Contents

- [Live Web Version](#live-web-version)
- [Key Features](#key-features)
- [Installation](#installation)
  - [Folder Naming Requirement (Important)](#folder-naming-requirement-important)
  - [Windows Installation](#windows-installation)
  - [macOS Installation](#macos-installation)
  - [Git Clone (Recommended for Updates)](#git-clone-recommended-for-updates)
- [Quick Start Guide](#quick-start-guide)
- [Detailed Settings & Parameter Reference](#detailed-settings--parameter-reference)
  - [Launch Dialog Options](#launch-dialog-options)
  - [Voronoi Editor Palette Options](#voronoi-editor-palette-options)
  - [Cell Styles & Symbol Library](#cell-styles--symbol-library)
  - [Cell Gap](#cell-gap)
  - [Shape Scale](#shape-scale)
  - [Lloyd's Relaxation](#lloyds-relaxation)
  - [Boundary & Profile Clipping](#boundary--profile-clipping)
  - [Interactive Cell Editor (Beta)](#interactive-cell-editor-beta)
- [Practical CAD Workflows](#practical-cad-workflows)
  - [Workflow 1: Cut or Emboss a Planar Face](#workflow-1-cut-or-emboss-a-planar-face)
  - [Workflow 2: Clip to a Custom Profile](#workflow-2-clip-to-a-custom-profile)
  - [Workflow 3: Projecting onto a Sphere or Curved Body](#workflow-3-projecting-onto-a-sphere-or-curved-body)
  - [Workflow 4: Standalone SVG Export for Laser & CNC](#workflow-4-standalone-svg-export-for-laser--cnc)
- [Performance & Best Practices](#performance--best-practices)
- [Troubleshooting & FAQ](#troubleshooting--faq)
- [Developer Guide & Architecture](#developer-guide--architecture)
- [Examples Gallery](#examples-gallery)
- [Credits & Acknowledgments](#credits--acknowledgments)
- [License](#license)

---

## Live Web Version

You can test the generation engine, customize patterns, and download vector SVG files directly in your web browser without opening Fusion:

👉 **[https://hanskellner.github.io/Fusion360Voronoi/Voronoi.html](https://hanskellner.github.io/Fusion360Voronoi/Voronoi.html)**

---

## Key Features

- **Direct Sketch Ingestion**: Generates native Fusion sketch curves ready for solid/surface modeling operations.
- **Multiple Cell Styles**: Classic **Curved** (with adjustable spline tension), **Straight** polygon edges, and **8 geometric symbols** (Circle, Square, Rounded Square, Star, Triangle, Pentagon, Hexagon, Octagon).
- **Face & Profile Aware**: Automatically snaps and bounds patterns to selected planar faces or custom sketch profiles.
- **Lloyd's Relaxation Algorithm**: Balances cell sizes and regularizes spacing for aesthetic distribution.
- **Parametric Clipping**: Intelligently crops or removes cells that intersect or fall outside boundary profiles.
- **Interactive Editing (Beta)**: Drag cell centers, modify vertices, and fine-tune individual control points before publishing.
- **Universal SVG Export**: Standalone web mode allows exporting clean SVG paths for laser cutters, vinyl cutters (Cricut), and 3D printer slicers.

---

## Installation

### Folder Naming Requirement (Important)

> [!WARNING]
> Autodesk Fusion requires the add-in folder name to match the script name exactly: **`Voronoi`**.
>
> If you download a ZIP archive from GitHub, it often extracts into a folder named `Fusion360Voronoi-master` or `Fusion360Voronoi`. **You must rename this folder to `Voronoi`** before placing it into the Fusion `AddIns` directory, otherwise Fusion will fail to recognize it.

### Windows Installation

#### Option A: One-Click Automated Installer (Recommended)
You can run the included installer script, which automatically detects your Fusion Add-Ins folder and installs the add-in under the required `Voronoi` folder name:

- **Via File Explorer**: Simply double-click **`install.bat`**.
- **Via PowerShell**:
  ```powershell
  .\install.ps1
  ```
  *(Optional switches: `.\install.ps1 -Copy` for file copy, `.\install.ps1 -Link` for live junction, or `.\install.ps1 -Uninstall` to remove).*

#### Option B: Manual Installation
1. Download the repository ZIP file from GitHub (via **Code** > **Download ZIP**).
2. Extract the archive and rename the resulting folder to **`Voronoi`**.
3. Open Windows File Explorer and navigate to the Fusion AddIns directory (paste into the address bar):
   ```text
   %APPDATA%\Autodesk\Autodesk Fusion 360\API\AddIns
   ```
4. Move the **`Voronoi`** folder into this directory so that `Voronoi.py` and `Voronoi.manifest` reside directly at:
   ```text
   %APPDATA%\Autodesk\Autodesk Fusion 360\API\AddIns\Voronoi\Voronoi.py
   ```
5. Restart Fusion 360 or open the **Scripts and Add-Ins** dialog (<kbd>Shift</kbd> + <kbd>S</kbd>).

### macOS Installation

1. Download and extract the repository ZIP file.
2. Rename the extracted folder to **`Voronoi`**.
3. Open Finder, press <kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>G</kbd>, and paste:
   ```text
   ~/Library/Application Support/Autodesk/Autodesk Fusion 360/API/AddIns
   ```
4. Move the **`Voronoi`** folder into this directory.
5. In Fusion 360, open the **Scripts and Add-Ins** dialog (<kbd>Shift</kbd> + <kbd>S</kbd>).

### Git Clone (Recommended for Updates)

Using `git clone` ensures you can pull future updates with `git pull`:

**Windows (PowerShell):**
```powershell
cd "$env:APPDATA\Autodesk\Autodesk Fusion 360\API\AddIns"
git clone https://github.com/hanskellner/Fusion360Voronoi.git Voronoi
```

**macOS (Terminal):**
```bash
cd ~/Library/Application\ Support/Autodesk/Autodesk\ Fusion\ 360/API/AddIns
git clone https://github.com/hanskellner/Fusion360Voronoi.git Voronoi
```

---

## Quick Start Guide

1. In Autodesk Fusion, press <kbd>Shift</kbd> + <kbd>S</kbd> to open the **Scripts and Add-Ins** dialog.
2. Switch to the **Add-Ins** tab, select **Voronoi**, and click **Run**.
   - *(Optional)* Check **Run on Startup** to make the command permanently available every session.

   ![Scripts and Add-Ins Dialog](./images/FusionScriptsAndAddInsDialog.png)

3. Switch to the **Design** workspace and navigate to the **Solid** tab. In the **Create** drop-down menu, click **Voronoi Sketch Generator**.

   <p align="center">
     <img src="./images/SolidCreateDropDown.png" alt="Solid Create Dropdown" width="48%" />
     <img src="./images/VoronoiMenuItem.png" alt="Voronoi Menu Item" width="48%" />
   </p>

4. In the initial dialog:
   - Select a target: an existing sketch, a sketch profile, a planar body face, or a construction plane.
   - Adjust the **Width** and **Height** (or click **Use Profile Size** if you selected a face or profile).
   - Set basic settings: **Perimeter Margin** (edge offset), **Cell Count**, **Cell Gap**, and **Cell Style**.
   - **Quick Generate (Default)**: Leave **Open Detailed Editor** unchecked and click **Generate** (<kbd>Enter</kbd>). The Voronoi pattern is created directly on your selected surface or plane—no extra clicks needed!
   - **Detailed Tuning (Optional)**: Check **Open Detailed Editor** and click **Voronoi Editor** to open the interactive palette for fine-grained control, relaxation sliders, symbols, and vertex editing.

   ![Voronoi Dialog](./images/VoronoiDialog.png)

5. If using the detailed palette, adjust settings and click **Publish** on the top toolbar to insert the geometry into Fusion.

   ![Voronoi Editor](./images/VoronoiSketchGenerator.png)

---

## Detailed Settings & Parameter Reference

### Launch Dialog Options

| Input | Description |
| :--- | :--- |
| **Sketch, Profile, or Face** | Primary target selector. You can choose:<br>• **Sketch**: Inserts Voronoi curves into an existing sketch.<br>• **Sketch Profile**: Uses the profile outline to clip and bound the Voronoi pattern.<br>• **Planar Face**: Creates a new sketch directly on the face and projects the face boundary for clipping.<br>• *(None)*: Leaves selection blank to place the pattern on a construction plane. |
| **Construction Plane** | Active only when no entity is selected. Chooses the default sketch plane (**XY Plane**, **XZ Plane**, or **YZ Plane**). |
| **Width / Height** | Bounding box dimensions for pattern generation, formatted in active document units (e.g. `in`, `mm`, `cm`). |
| **Profile Width / Height** | Read-only bounding dimensions calculated from the selected face or profile outline. |
| **Use Profile Size** | Copies the sampled profile width and height into the Voronoi dimensions automatically. |
| **Perimeter Margin** | Inset padding distance from the boundary or face outline (in document units). Prevents cells from bleeding directly to the physical edge. Default: `2.0 mm` (`0.1 in`). |
| **Cell Count** | Number of Voronoi seed points (range: 5 to 200, default: `60`). |
| **Cell Gap** | Spacing between adjacent cells (in document units, default: `1.0 mm` / `0.05 in`). |
| **Cell Style** | Basic rendering style: **Curved** (default) or **Straight**. |
| **Open Detailed Editor** | Checkbox (default: **unchecked**). When unchecked, clicking **Generate** runs quick one-click generation. When checked, clicking **Voronoi Editor** opens the interactive visual palette. |

### Voronoi Editor Palette Options

| Control | Description |
| :--- | :--- |
| **Cell Style** | Selects the rendering style: **Curved**, **Straight**, or one of 8 geometric symbol glyphs. |
| **Curve Amount** | *(Curved style only)* Controls edge tension/curvature from 0 (linear segments) to 100 (smooth organic curves). |
| **Cell Count** | Sets the number of generator seed points (range: 2 to 500). *Tip: Keep below 100 for fast sketch solving.* |
| **Cell Gap** | Controls the spacing between adjacent cells (in document units). Scales cells inward. |
| **Shape Scale** | *(Symbol styles only)* Scales symbols from 25% to 125% within their containing Voronoi cells. |
| **Relaxation** | Runs Lloyd's relaxation iterations (0 to 500) to homogenize cell sizes and spacing. |
| **Clip Outside** | *(Profile/Face mode only)* Discards any cell that falls outside the boundary profile. |
| **Clip Intersecting** | *(Profile/Face mode only)* Discards cells that cross or touch the boundary profile for clean internal borders. |
| **Show Border** | Toggles the rectangular bounding box outline in the generated sketch. |
| **Padding** | Adds an offset margin between the outer cells and the bounding border. |
| **Zoom Amount** | Zooms the 2D preview canvas in/out without altering the published sketch dimensions. |
| **Enable Cell Editor** | Activates the experimental vertex and cell repositioning tools. |

---

### Cell Styles & Symbol Library

In addition to traditional Voronoi diagrams, the add-in can inscribe randomized polygonal symbols inside each cell:

- **Curved**: Organic, cellular layout with smooth Bezier tangents.
- **Straight**: Classic polygonal Voronoi tessellation with straight edges.
- **Geometric Symbols**:
  - **Circle**, **Square**, **Rounded Square**
  - **Star** (5-pointed star glyph)
  - **Triangle**, **Pentagon**, **Hexagon**, **Octagon**

Each symbol is centered at the cell's centroid and given a randomized rotational angle.

---

### Cell Gap

The **Cell Gap** slider scales each cell boundary inward, creating uniform webbing or structural walls between adjacent cells.

![Cell Gap between 0 and 4.5mm](./images/VoronoiSketchGenerator_Gap.gif)

---

### Shape Scale

When using symbol styles (such as Stars or Hexagons), the **Shape Scale** control dictates the relative size of each inscribed glyph:

![Shape Scale Animation](./images/VoronoiSketchGenerator-Shape-Scale.gif)

---

### Lloyd's Relaxation

[Lloyd's algorithm](https://en.wikipedia.org/wiki/Lloyd%27s_algorithm) repeatedly calculates the centroid of each Voronoi polygon and moves the seed point toward that centroid. This transforms clustered, uneven distributions into evenly proportioned cells.

<p align="center">
  <img src="./images/VoronoiSketchGenerator-Relaxation.gif" alt="Relaxation Curves from 0 to 500" width="70%" />
</p>

Relaxation is particularly effective when working with symbol styles:

<p align="center">
  <img src="./images/VoronoiSketchGenerator-Relaxation-Stars.gif" alt="Relaxation with Stars" width="70%" />
</p>

Example of a 3D wooden box with relaxed Voronoi stars cut into the lid:

<p align="center">
  <img src="./images/examples/Voronoi_Star_Field_2021_sm.jpg" alt="Voronoi star pattern on top surface" width="60%" />
</p>

---

### Boundary & Profile Clipping

When you select a sketch profile or a body face, the add-in displays the profile outline in blue on the canvas:

![Voronoi Editor with Profile](./images/VoronoiSketchGenerator_Profile.png)

- **`Clip Outside`**: Strips away cells that lie outside the target silhouette.
- **`Clip Intersecting`**: Ensures no cells breach the outer perimeter wall, leaving a solid edge boundary.

---

### Interactive Cell Editor (Beta)

> [!CAUTION]
> The Cell Editor is an experimental feature. There is currently no undo history. Unchecking the editor checkbox will regenerate the pattern and discard manual edits.

When **Enable Cell Editor** is checked, parameter sliders are locked and direct vertex manipulation is enabled:

- **Select Cell**: Hover over any cell to reveal its control points and boundary handles.
- **Move Control Point**: Click and drag any vertex handle to reshape the cell boundary.
- **Add Control Point**: Click along any segment between handles to insert a new vertex.
- **Delete Control Point**: <kbd>Shift</kbd> + Click an existing vertex handle.
- **Move Cell**: Click and drag inside the interior of a cell to relocate it.
- **Delete Cell**: <kbd>Shift</kbd> + Click inside a cell's interior to delete it completely.

---

## Practical CAD Workflows

### Workflow 1: Cut or Emboss a Planar Face

1. Create a 3D solid body in Fusion (e.g. a cylinder with a 4" diameter and 1" height).
2. Launch **Voronoi Sketch Generator**.
3. Select the planar top face of the cylinder.
4. Click **Use Profile Size** to match dimensions to the cylinder face.
5. Click **Voronoi Editor**, tune the pattern, and click **Publish**.
6. The pattern is inserted into a new sketch on the face.
7. Activate the **Extrude** tool (<kbd>E</kbd>). Select the Voronoi cell profiles.
   - Enter a positive distance (e.g. `0.2 in`) for a raised **Join** emboss.
   - Enter a negative distance (e.g. `-0.2 in`) for a recessed **Cut**.

<p align="center">
  <img src="./images/Voronoi_Cylinder_Extrude_Join.png" alt="Voronoi Extrude Join" width="48%" />
  <img src="./images/Voronoi_Cylinder_Extrude_Cut.png" alt="Voronoi Extrude Cut" width="48%" />
</p>

---

### Workflow 2: Clip to a Custom Profile

1. Draw a closed 2D shape (such as an ellipse, heart, or polygon) in a sketch.
2. Launch the Voronoi tool and select the closed profile.
3. In the editor palette, enable **Clip Outside** and **Clip Intersecting**.
4. The Voronoi cells are neatly cropped inside your custom silhouette.
5. Click **Publish** to generate sketch curves aligned to the profile.

![Voronoi Dialog with Profile](./images/VoronoiDialog_Profile.png)

---

### Workflow 3: Projecting onto a Sphere or Curved Body

You can map Voronoi sketches onto spheres, cylinders, and compound curved surfaces:

1. Create a tangent construction plane offset from your curved body.
2. In the Voronoi dialog, select a new sketch on that offset plane with dimensions matching your body's silhouette.
3. Configure your diagram and click **Publish**.
4. Use Fusion's native surface tools:
   - **Emboss tool**: Wraps planar sketch profiles onto cylindrical and conical faces.
   - **Project to Surface tool**: Projects 2D sketch curves along a vector or surface normals directly onto double-curved surfaces like spheres.
   - **Split Face / Extrude Thin**: Cuts the projected curves through the curved body.

For a detailed video walkthrough, see this tutorial:
- 📺 [YouTube: Fusion 360 - Surface Details on a Sphere](https://youtu.be/JYCtPI6A8H4)
- 📺 [YouTube: Fusion Voronoi Sketch Generator Community Tutorials](https://www.youtube.com/results?search_query=fusion+voronoi+sketch+generator)

---

### Workflow 4: Standalone SVG Export for Laser & CNC

1. Open the [Live Web Version](https://hanskellner.github.io/Fusion360Voronoi/Voronoi.html) in any modern browser.
2. Enter your work area dimensions (e.g. `12 in` × `8 in`).
3. Set your desired cell count, gap, and styling.
4. Click **Download SVG** in the top navigation bar.
5. Import the clean vector SVG directly into **LightBurn**, **Inkscape**, **Adobe Illustrator**, or your laser/Cricut software.

---

## Performance & Best Practices

- **Cell Count Guidelines**:
  - **10–50 cells**: Instantaneous import and sketch solve.
  - **50–100 cells**: Generates smoothly (recommended sweet spot for most CAD work).
  - **100–300 cells**: May cause Fusion's sketch constraint solver to pause for 15–60 seconds while building closed profile loops.
  - **300+ cells**: High computational load; consider breaking the design into separate smaller sketches or importing as pure SVG.
- **Straight vs. Curved**: The **Straight** cell style consists of line segments, which solve noticeably faster in Fusion's sketch engine than complex spline curves.
- **Deferred Sketch Computation**: The add-in internally flags `sketch.isComputeDeferred = True` during geometry insertion to prevent Fusion from attempting to recompute the entire sketch on every curve.

---

## Troubleshooting & FAQ

### The add-in does not appear in the Scripts & Add-Ins list
- **Cause**: The folder name inside Fusion's `AddIns` directory must match the add-in name.
- **Fix**: Rename the folder from `Fusion360Voronoi-master` or `Fusion360Voronoi` to **`Voronoi`**. Verify that `Voronoi.manifest` is located directly inside `.../API/AddIns/Voronoi/`.

### The Voronoi Editor palette is completely blank or white
- **Cause**: Fusion's embedded browser renderer (WebView2 on Windows) failed to initialize or security policies blocked local JavaScript assets.
- **Fix**: Ensure your graphics drivers and Windows WebView2 runtime are up to date. Alternatively, run the [Live Web Version](https://hanskellner.github.io/Fusion360Voronoi/Voronoi.html) in your external browser and import the downloaded SVG using Fusion's **Insert > Insert SVG**.

### Generated curves cannot be moved or dimensioned
- **Cause**: By default, SVG curves imported into Fusion are "fixed" in place (locked coordinate constraints).
- **Fix**: The add-in automatically unfixes them (`setFixedSketchPoints`). If any curve remains locked (green color), select the curves, right-click, and toggle **Fix/Unfix**.

### Extrude doesn't recognize closed profiles
- **Cause**: Micro-gaps can occur if `Cell Gap` was set to an extremely small value (< 0.01 mm) or complex spline intersections failed to close cleanly.
- **Fix**: Slightly increase the `Cell Gap` slider or increase the `Relaxation` setting to ensure clear spacing between cell boundaries.

---

## Developer Guide & Architecture

For comprehensive documentation on the internal Python-to-WebView IPC architecture, SVG ingestion pipeline, local browser development, and VS Code debugging, see:

📖 **[DEVELOPMENT.md](./DEVELOPMENT.md)**

---

## Examples Gallery

<p align="center">
  <img src="./images/examples/Voronoi_Table_sm.png" alt="Voronoi Table" width="70%" /><br/>
  <em>Voronoi accent table</em>
</p>

<p align="center">
  <img src="./images/examples/Voronoi-128-Cells-Copper-sm.png" alt="Voronoi 128 Cell Sample Copper" width="45%" />
  <img src="./images/examples/Voronoi-16x4-Cells-Walnut-sm.png" alt="Voronoi 16x4 Walnut Sample" width="45%" />
</p>

<p align="center">
  <img src="./images/examples/Voronoi-256-Cells-Brass-sm.png" alt="Voronoi 256 Cell Brass Sample" width="45%" />
  <img src="https://user-images.githubusercontent.com/130342/45584046-724d1800-b8d5-11e8-9704-364de04b2ef0.jpg" alt="Printed boxes with Voronoi 100 Cell Sample with Lloyd's relaxation" width="45%" />
</p>

Explore additional community creations in the [Autodesk Fusion Project Gallery](https://fusion360.autodesk.com/projects/voronoi-script).

---

## Credits & Acknowledgments

This software is built with the help of outstanding open-source libraries:
- **[d3-delaunay](https://github.com/d3/d3-delaunay)**: High-performance Delaunay triangulation and Voronoi diagram generation.
- **[Paper.js](http://paperjs.org/)**: Vector canvas geometry, path manipulation, and SVG generation.
- **[Bootstrap](https://getbootstrap.com/)** & **[jQuery](https://jquery.com/)**: Responsive UI layout and controls.

Special thanks to community contributors:
- **[Vlad](https://github.com/vladm)**: Significant fixes, profiling refinements, and face-projection enhancements.
- **[LeonFedotov](https://github.com/LeonFedotov)**: Initial implementation of Lloyd's relaxation algorithm for the project.
- **[wassfila](https://github.com/wassfila)**, **Sualp O.**, and **Brian G.**: Testing, bug reports, and feedback.

---

## License

Released under the [MIT License](./LICENSE.md). Copyright (C) 2015-2026 Hans Kellner.
