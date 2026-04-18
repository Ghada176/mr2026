# Mobile Robotics 2026 — Project Portfolio
**Author:** Ghada Ahmed | **Student ID:** 12552123 | **TU Wien, 2026S**

A series of robotics implementations built progressively throughout the Mobile Robotics course at TU Vienna, using **C++**, **ROS2 (Jazzy)**, **OpenCV**, and the **TUW robotics library**.

---

## 🗺️ Exercise 1 — ROS2 Environment & Navigation Stack

### Environment Setup & Tooling
- Configured a full **ROS2 Jazzy dev container** using Docker and VS Code `.devcontainer`
- Mastered **tmux** for multi-terminal robotics workflows (5+ concurrent terminals)
- Learned ROS2 sourcing, workspace overlays, and the `colcon` build system

### Stage Simulation
- Launched the **Stage 2D simulator** with a cave world environment
- Drove a simulated robot using `teleop_twist_keyboard`
- **Created a custom world file** — designed a personalized environment from scratch
- Modified the robot: changed color, added a **second laser scanner**, **camera**, and **fiducial sensor**

### RViz Visualization
- Configured RViz with `base_scan` LaserScan topic and TF frames
- Understood and documented **ROS2 QoS profiles** (reliability, durability, history)
- Visualized multi-sensor data including dual laser scanners

### SLAM & Mapping
- Used **slam_toolbox** to build a map of the custom environment in real-time
- Saved the map using `nav2_map_server` (`.pgm` + `.yaml`)
- Post-processed the map image to fix holes and artifacts

### Nav2 Navigation Stack
- Published the map statically and configured **AMCL** for particle-filter-based self-localization
- Initialized robot pose using RViz 2D Pose Estimate
- Achieved **autonomous navigation** using Nav2 with 2D Nav Goal
- Visualized **costmaps** and **planned paths** in RViz
- Tuned navigation parameters (costmap inflation, planner settings)
- Drove robot using **mouse_teleop**

### Launch File
- Wrote a **Python ROS2 launch file** to bring up the full navigation stack in one command

---

## 🤖 Exercise 2 — Wanderer: Autonomous Reactive Navigation

A reactive navigation controller that drives a robot autonomously through an unknown environment without a map.

- Reads laser scan data in real-time from a LiDAR sensor
- Detects obstacles and free space using polar scan analysis
- Applies a wanderer behavior: drives forward, turns away from obstacles
- Publishes velocity commands (`cmd_vel`) to drive the robot

**Tech:** C++, ROS2, `sensor_msgs/LaserScan`, `geometry_msgs/Twist`

---

## 🧭 Exercise 3 — Particle Filter Localization (Monte Carlo Localization)

A full implementation of a particle filter for robot self-localization on a known map.

### Scan-Based Sensor Model (Likelihood Field)
- Computes a **likelihood field** from the occupancy map using `cv::distanceTransform`
- Converts pixel distances to metric values using map scale
- Applies a **Gaussian PDF** to get per-cell likelihood values
- Weights particles: `q *= z_hit * likelihood + z_rand / range_max`

### Beam-Based Sensor Model (Ray Casting)
- Implements **ray casting** via `cv::LineIterator` to compute expected measurements
- Builds a **pseudo-density lookup table** combining p_hit, p_short, p_max, p_rand
- Weights each particle by looking up `pseudo_density_fnc_[z_exp][z_actual]`

### Resampling
- **Keep-Best strategy**: retains top-weighted particles, replaces rest with random samples
- **Low-Variance resampling**: uniform stepping through CDF for diverse sampling

### Visualization
- Real-time **likelihood field** heat map
- Particles color-coded: **blue** (low weight) → **green** (high weight)
- Expected beam rays drawn per particle for beam model debugging
- Active sensor model label displayed on screen

### TF2 & ROS2 Integration
- Dynamic laser pose lookup via `tf2_ros::Buffer::lookupTransform`
- Correct coordinate frame chaining: sensor → base → world → map pixels

---

## 🛠️ Tech Stack

| Tool | Usage |
|------|-------|
| C++17 | Core implementation |
| ROS2 Jazzy | Node communication, TF2, parameters |
| OpenCV | Map processing, distance transform, visualization |
| TUW Library | Pose2D, Tf2D, Figure, MapHeader |
| Nav2 | SLAM, AMCL, autonomous navigation |
| Stage Simulator | 2D robot simulation |
| slam_toolbox | Real-time mapping |
| rqt_reconfigure | Live parameter tuning |
| Docker / devcontainer | Reproducible ROS2 environment |

---

## 📊 Results

- Built and navigated a **custom simulated environment** from scratch
- Achieved **full autonomous navigation** with Nav2 + AMCL
- Particles successfully **converge near the true robot pose** under both sensor models
- Scan model produces smooth likelihood field with clear wall highlighting
- Beam model ray-casting correctly stops at obstacles with green hit-point markers

---

## 🗂️ Repository Structure

```
ws02/src/mr/
├── mr_pf/          # Particle filter (sensor models, resampling, visualization)
├── mr_move/        # Wanderer navigation controller
├── mr_nav/         # Nav2 launch files and configuration
├── mr_viz/         # Visualization utilities
└── exercises/      # Exercise questions and documentation
```

---

## 🚀 How to Run

```bash
# Build
cd ~/projects/mr2026/ws02
colcon build && source install/setup.bash

# Launch Stage simulator
ros2 launch stage_ros2 stage.launch.py world:=cave

# Full navigation stack (Ex1)
ros2 launch mr_nav navigation_launch.py

# Particle filter — scan model (Ex3)
ros2 launch mr_pf pf_launch.py particle_filter_map_file:=cave.png sensor_model:=scan level:=0

# Particle filter — beam model (Ex3)
ros2 launch mr_pf pf_launch.py particle_filter_map_file:=cave.png sensor_model:=beam level:=0
```

---

## 📚 References
- Thrun, Burgard, Fox — *Probabilistic Robotics* (2005), Tables 5.1, 6.3
- TU Wien Mobile Robotics Course 2026S
- Nav2 Documentation: https://docs.nav2.org
