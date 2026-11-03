# Developer & Architecture Guide — Fusion360Voronoi

This document details the internal architecture, inter-process communication (IPC) protocol, computational geometry pipeline, and local development setup for the **Voronoi Sketch Generator for Autodesk Fusion**.

---

## 1. System Architecture

The add-in uses a hybrid architecture combining Fusion 360's native CPython API with an embedded web palette (Chromium/WebKit):

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Fusion as Autodesk Fusion 360
    participant Python as Voronoi.py (CPython Host)
    participant Palette as HTML5/JS Palette (CEF/WebView)
    participant Alg as D3-Delaunay & Paper.js

    User->>Fusion: Click "Voronoi Sketch Generator"
    Fusion->>Python: CommandCreated & CommandExecute
    Python->>Fusion: Create & show Palette ("Voronoi.html")
    Palette->>Python: IPC: {"action": "started"}
    Python->>Palette: sendInfoToHTML("init", {units, width, height, profile})
    Palette->>Alg: Initialize canvas, seed points, compute Voronoi & clip
    User->>Palette: Adjust settings (Style, Count, Gap, Relaxation)
    Palette->>Alg: Recompute Voronoi cells & update Paper.js preview
    User->>Palette: Click "Publish"
    Palette->>Python: IPC: {"action": "publish", "arguments": {"svg": encodedSVG}}
    Python->>Python: Write temporary .svg file
    Python->>Fusion: theSketch.isComputeDeferred = True
    Python->>Fusion: theSketch.importSVG(tempFilePath, xPos, yPos, scale=1)
    Python->>Fusion: setFixedSketchPoints(theSketch.sketchCurves, False)
    Python->>Python: Remove temporary .svg file
    Python->>Palette: Hide palette window
```

### Component Breakdown

1. **Host Layer (`Voronoi.py`)**:
   - Manages command definitions, UI integration into Fusion's `SolidCreatePanel`, target selection inputs, and coordinate transformations.
   - Creates the palette via `_ui.palettes.add(_PALETTE_ID, ...)`.
   - Intercepts palette HTML events via `adsk.core.HTMLEventHandler`.
   - Writes the incoming SVG payload to a temporary file and triggers the core sketch import command.

2. **Presentation & UI Layer (`Voronoi.html`, `css/styles.css`)**:
   - Built on Bootstrap 4 and jQuery.
   - Provides an interactive responsive control panel for configuring cell styling, scaling, clipping, and relaxation.
   - Renders a real-time 2D Paper.js preview canvas.

3. **Geometry Engine (`js/voronoi-editor.js`)**:
   - **`d3-delaunay`**: Computes Voronoi diagrams from randomized seed coordinates and performs Lloyd's relaxation iterations.
   - **`paper.js`**: Vector mathematics engine. Generates smooth Bezier curves, polygon offsets (cell gap), symbol glyphs, and profile boundary containment/clipping checks. Generates the final SVG document on publish.

---

## 2. Inter-Process Communication (IPC) Protocol

Fusion 360 communicates with embedded palettes via stringified JSON payloads.

### Host to Palette (`Python -> JavaScript`)

The host sends messages using `palette.sendInfoToHTML(action, data)`:

| Channel / Action | Data Payload | Purpose |
| :--- | :--- | :--- |
| `'init'` | JSON string: `{"units": string, "width": string, "height": string, "profile": [[{x, y}, ...]], "margin": string, "cellCount": int, "cellGap": string, "cellStyle": int, "quickGenerate": bool}` | Passes document units, dimensions, profile outline points, basic settings, and quickGenerate flag. When `quickGenerate: true`, JS computes the Voronoi diagram headlessly and publishes the SVG immediately without displaying the palette window. |

> [!NOTE]
> All dimensions passed across the IPC boundary are expressed in **centimeters**, conforming to Autodesk Fusion's internal geometric representation.

### Palette to Host (`JavaScript -> Python`)

The palette sends messages via `adsk.fusionSendData('eventHandler', jsonString)`. The incoming payload is parsed in `MyHTMLEventHandler.notify()`:

| Action | Arguments | Handler Behavior |
| :--- | :--- | :--- |
| `'started'` | `{}` | The HTML page has finished loading its DOM and scripts. Triggers Python to call `sendInitInfoToHTML()`. |
| `'close'` | `{}` | User dismissed the palette. Python sets `palette.isVisible = False`. |
| `'publish'` | `{"svg": "<svg>...</svg>"}` (URL-encoded) | Decodes the SVG, persists it to disk via `tempfile.NamedTemporaryFile`, and executes the `CreateVoronoiCoreCmdId` command. |

---

## 3. Computational Geometry Pipeline

### 1. Sampling Boundaries
When a planar face or sketch profile is selected in the Fusion UI:
- Linear curves provide exact start and end points (`adsk.core.Line3D`).
- Non-linear splines/arcs are sampled at ~2 mm intervals (`curve.evaluator.getLengthAtParameter()`).
- Path segments are topologically sorted (`sortProfileCurves`) to guarantee continuous closed loops with shared vertices.

### 2. Voronoi Tessellation & Lloyd's Relaxation
- Coordinates are generated uniformly within the bounding rectangle `[0, width] x [0, height]`.
- Voronoi cells are computed using `d3.Delaunay.from(points).voronoi([0, 0, width, height])`.
- Lloyd's relaxation iteratively moves each seed point toward its cell's polygon centroid:
  $$\vec{p}_{new} = \vec{p}_{old} + \omega \cdot (\vec{C}_{cell} - \vec{p}_{old})$$
  *(where default damping $\omega = 0.2$, running up to 500 iterations).*

### 3. Edge Styling & Offsetting
- **Curved**: Calculates midpoint control tangents between adjacent Voronoi vertices, scaling curvature using the `Curve Amount` tension parameter.
- **Straight**: Creates direct linear polygons.
- **Symbols**: Computes cell centroids using `d3.polygonCentroid`, inscribes chosen geometric glyphs (e.g. 5-point star, hexagons), and applies uniform random rotation.
- **Cell Gap**: Applied via inward vector path offsets.

### 4. Boundary Clipping
- **`Clip Outside`**: Discards any cell whose center or vertices fall completely outside the outer boundary polygon.
- **`Clip Intersecting`**: Uses Paper.js path intersection detection to remove any cell intersecting the boundary curve, guaranteeing clean internal margins.

---

## 4. SVG Import & Sketch Generation

Importing hundreds of individual spline curves into a parametric CAD sketch is computationally expensive. The add-in optimizes performance using the following pattern:

```python
# 1. Defer constraint and profile calculation during mass curve insertion
theSketch.isComputeDeferred = True

# 2. Insert vector geometry directly through Fusion's C++ SVG importer
retValue = theSketch.importSVG(_svgFilePath, xPos, yPos, scale=1)

# 3. Clean up the disk artifact immediately
os.unlink(_svgFilePath)

# 4. Fusion automatically fixes imported SVG points.
# Unfix them so users can edit, dimension, or pattern them freely.
setFixedSketchPoints(theSketch.sketchCurves, False)

# 5. Re-enable computation to allow Fusion to solve profiles once
theSketch.isComputeDeferred = False
```

---

## 5. Local Development Workflow

### Standalone Web Browser Mode (Fast UI Iteration)
You do not need to launch Fusion 360 to develop the palette UI or refine Paper.js algorithms:

1. Launch a static HTTP server in the repository root:
   ```bash
   python -m http.server 8000
   ```
2. Open `http://localhost:8000/Voronoi.html` in Chrome, Firefox, or Edge.
3. The script detects that `window.adsk` is undefined and initializes with mock document units and boundaries.
4. The **"Download SVG"** button in the header is enabled exclusively in standalone mode, allowing direct inspection of generated SVG vector assets.

### Live Add-in Testing in Autodesk Fusion
1. Ensure the repository folder inside Fusion's `AddIns` directory is named **`Voronoi`** (see [README.md](file:///D:/AI%20Sandbox/Git/Fusion360Voronoi/README.md) for symlinking or cloning instructions).
2. In Fusion, press <kbd>Shift</kbd> + <kbd>S</kbd> to open the **Scripts and Add-Ins** dialog.
3. Select **Voronoi** under the **Add-Ins** tab. Click **Stop**, then **Start** to reload code changes without restarting Fusion.

### Attaching the VS Code Python Debugger
The repository includes a ready-to-use launch configuration ([.vscode/launch.json](file:///D:/AI%20Sandbox/Git/Fusion360Voronoi/.vscode/launch.json)):

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Fusion 360 Debugger Attach",
            "type": "python",
            "request": "attach",
            "port": 9000,
            "host": "localhost"
        }
    ]
}
```

1. In Fusion 360, open the **Scripts and Add-Ins** dialog (<kbd>Shift</kbd> + <kbd>S</kbd>).
2. Right-click **Voronoi** and select **Edit** (or attach your debugger using Fusion's debug hook on port 9000).
3. In VS Code, select the **Fusion 360 Debugger Attach** configuration and press <kbd>F5</kbd>.

### Code Quality & Tooling
Per [CLAUDE.md](file:///D:/AI%20Sandbox/Git/Fusion360Voronoi/CLAUDE.md), the repository uses `ruff` and `pre-commit`:

```bash
# Check and format Python code
ruff check --fix
ruff format

# Install pre-commit hooks
pip install pre-commit
pre-commit install
```

When authoring commits, follow [Conventional Commits](https://www.conventionalcommits.org/):
- `feat(palette): add new polygon cell style`
- `fix(ipc): handle empty profile array gracefully`
- `docs(readme): clarify macos installation path`
