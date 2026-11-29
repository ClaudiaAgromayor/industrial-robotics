# Welding and pick-and-place with an ABB IRB 6700

Four simulated scenarios in **ABB RobotStudio 2025.5** (RobotWare 7.21) for an
**IRB 6700-200/2.60**: RAPID programs, custom tools, work objects, digital I/O,
Smart Components and multitasking.

| Welding | Static pick and place | Between two conveyors |
|---|---|---|
| ![Robot welding on a tilted work piece](images/welding.png) | ![Robot placing a cube on a table](images/pick-and-place.png) | ![Robot carrying a cube between two conveyors](images/conveyors.png) |

| Scenario | RAPID source | RobotStudio project | Pack & Go | Main ideas |
|---|---|---|---|---|
| 1 · Welding | [`01-welding`](01-welding) | [`Soldadura`](projects/Soldadura) | [`Soldadura.rspag`](pack-and-go/Soldadura.rspag) | Custom torch, two weld seams, circular motion |
| 2 · Welding on two work objects | [`01-welding`](01-welding) | [`Soldadura2`](projects/Soldadura2) | [`Soldadura2.rspag`](pack-and-go/Soldadura2.rspag) | Same routines, work object passed as an argument |
| 3 · Static pick and place | [`02-pick-and-place`](02-pick-and-place) | [`PickPlace`](projects/PickPlace) | [`PickPlace.rspag`](pack-and-go/PickPlace.rspag) | Gripper, sensor handshake, object creation and removal |
| 4 · Pick and place between conveyors | [`03-conveyors`](03-conveyors) | [`PickPlace2Cintas`](projects/PickPlace2Cintas) | [`PickPlace2Cintas.rspag`](pack-and-go/PickPlace2Cintas.rspag) | Two RAPID tasks, conveyors, pusher |

## 1 and 2 · Welding

![Simulation of scenario 2 at 3x speed](images/welding.gif)

*Scenario 2, shown at 3× speed.*

The torch is a custom tool whose TCP Z axis is tilted 30° from `tool0`. Each work
piece is welded with two independent seams:

- `CordonRecto`: an L-shaped seam through three non-aligned points.
- `CordonCurvo`: a straight segment followed by a semicircle (`MoveC`).

Points are not taught one by one. `PuntoCordon(x, y, z, heading)` builds each
target from its position and the direction of travel, keeping the torch at a
constant angle to the corner. `Acercar` and `Alejar` approach and leave each seam
along the torch axis with `RelTool`.

`SoldarJuego` receives a `PERS wobjdata`, so the second set of parts, placed on a
different plane, is welded with exactly the same code:

```text
CONST num ESCENARIO:=2;    ! 1 = first set only, 2 = both sets
...
SoldarJuego wobjJuego1;
IF ESCENARIO=2 THEN
    SoldarJuego wobjJuego2;
ENDIF
```

The module in `01-welding` is set to scenario 2. The `Soldadura` project is saved
with `ESCENARIO:=1` and `Soldadura2` with `ESCENARIO:=2`.

## 3 · Static pick and place

![Simulation of scenario 3 at 1.5x speed](images/pick-and-place.gif)

*Shown at 1.5× speed.*

The robot waits for `diPiezaPreparada`, picks a cube with an animated two-finger
gripper, places it on a second table and returns to rest. In the station logic a
timer and a source create the cubes, a line sensor reports that one is ready, and
attach/detach components move it with the gripper before a sink removes it.

## 4 · Pick and place between two conveyors

![Simulation of scenario 4 at 2x speed](images/conveyors.gif)

*Shown at 2× speed.*

Cubes arrive on an input conveyor and leave on an output conveyor. Two RAPID tasks
run in parallel:

- `T_ROB1` moves the robot, passing through an intermediate joint target so the
  arm goes around the front instead of over the top.
- `T_Aux` drives a pusher once a cube reaches the end of the output conveyor,
  waiting for each end position before continuing.

```mermaid
flowchart LR
    S[Timer + Source] --> C1[Input conveyor]
    C1 -- diCajaPreparada --> R[T_ROB1]
    R -- doPinzaCintas --> G[Gripper: attach / detach]
    G --> C2[Output conveyor]
    C2 -- diCajaSalida --> A[T_Aux]
    A -- doMMA / doMMR --> P[Pusher]
    P -- diBGA / diBGR --> A
    P --> K[Container + Sink]
```

## Digital signals

| Signal | Type | Scenario | Meaning |
|---|---|---|---|
| `doSoldar` | DO | 1, 2 | Welding on |
| `diPiezaPreparada` | DI | 3 | A cube is waiting |
| `doPinza` | DO | 3 | Close gripper |
| `diCajaPreparada` | DI | 4 | A cube is at the pick position |
| `doPinzaCintas` | DO | 4 | Close gripper |
| `diCajaSalida` | DI | 4 | A cube reached the end of the output conveyor |
| `doMMA` / `doMMR` | DO | 4 | Pusher forward / back |
| `diBGA` / `diBGR` | DI | 4 | Pusher fully forward / back |

## How to run it

You need RobotStudio 2025.5 or compatible, with RobotWare 7.21.

> **Use a short folder path.** RobotStudio builds the virtual controller inside the
> project folder. If the path gets too long, the robot starts **without its RAPID
> program**.

**Option A · Pack & Go (one file per scenario)**

1. Download a file from [`pack-and-go`](pack-and-go) and open it in RobotStudio.
2. In the *Unpack & Work* wizard, choose a short destination such as `C:\RS`.
3. Press *Play* in the *Simulation* tab.

**Option B · Project folders**

1. Clone the repository, or download it as a ZIP, into a short path such as
   `C:\RS\industrial-robotics`. Keep the repository folder path under 75 characters.
2. Open one of these files:
   - `projects\Soldadura\Lab3.rsproj`
   - `projects\Soldadura2\Lab3.rsproj`
   - `projects\PickPlace\PickPlace.rsproj`
   - `projects\PickPlace2Cintas\PickPlace2Cintas.rsproj`
3. The first time, wait a minute or two while the controller is built, then press
   *Play*.

Keep everything inside `projects` together: the stations share Smart Component
libraries (`Elementos`, `ComponenteCinta`, `Robot2Cintas`). The empty `.gitkeep`
files are also needed, because without those folders the controller does not load
the program.

## Repository layout

```text
01-welding/          RAPID source: ModSoldadura.mod, CalibData.mod
02-pick-and-place/   RAPID source: ModPickPlace.mod
03-conveyors/        RAPID source: T_ROB1/ and T_Aux/
projects/            RobotStudio projects and shared libraries
pack-and-go/         One packaged station per scenario
images/              Screenshots and animations
```

Comments and identifiers in the code are in Spanish.

---

Coursework project. ABB, RobotStudio and RAPID are trademarks of ABB.
