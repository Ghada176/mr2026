# Mobile Robotics 2026 — Project Portfolio
**Author:** Ghada Ahmed | **Student ID:** 12552123 | **TU Wien, 2026S**

A series of robotics implementations built progressively throughout the Mobile Robotics course at TU Vienna, using **C++**, **ROS2 (Jazzy)**, **OpenCV**, and the **TUW robotics library**.

---

## 🤖 Implemented Projects

### 1. Wanderer — Autonomous Robot Navigation
A reactive navigation controller that drives a robot autonomously through an unknown environment.

**What it does:**
- Reads laser scan data in real-time from a LiDAR sensor
- Detects obstacles and free space using polar scan analysis
- Applies a wanderer behavior: drives forward, turns away from obstacles
- Publishes velocity commands (`cmd_vel`) to drive the robot

**Tech:** C++, ROS2, sensor_msgs/LaserScan, geometry_msgs/Twist

---

### 2. Particle Filter Localization (Monte Carlo Localization)
A full implementation of a particle filter for robot self-localization on a known map.

#### 2a. Scan-Based Sensor Model (Likelihood Field)
- Computes a **likelihood field** from the occupancy map using `cv::distanceTransform`
- Converts pixel distances to metric values using map scale
- Applies a **Gaussian PDF** to get per-cell likelihood values
- For each particle, transforms laser beam endpoints to map coordinates and looks up their likelihood
- Weights particles proportionally: `q *= z_hit * likelihood + z_rand / range_max`

#### 2b. Beam-Based Sensor Model (Ray Casting)
- Implements **ray casting** via `cv::LineIterator` to compute expected measurements
- For each beam direction, walks along the ray until hitting an obstacle pixel
- Computes metric distance to obstacle hit point
- Builds a **pseudo-density lookup table** combining:
  - `p_hit`: truncated Gaussian centered at expected range
  - `p_short`: exponential decay for short readings
  - `p_max`: point mass at max range
  - `p_rand`: uniform noise floor
- Weights each particle by looking up `pseudo_density_fnc_[z_exp][z_actual]`

#### 2c. Resampling
- **Keep-Best strategy**: retains top-weighted particles, replaces the rest with uniform random samples
- **Low-Variance resampling**: uses a single random number with uniform stepping through the CDF for diverse, representative sampling

#### 2d. Visualization
- Real-time **likelihood field** rendered as yellow-blue heat map
- Particles color-coded by weight: **blue** (low) → **green** (high)
- Laser scan dots plotted in world frame using TF2 transforms
- Expected beam rays drawn per particle for beam model debugging
- Active sensor model label displayed on screen

---

## 🛠️ Tech Stack

| Tool | Usage |
|------|-------|
| C++17 | Core implementation |
| ROS2 Jazzy | Node communication, TF2, parameters |
| OpenCV | Map processing, distance transform, visualization |
| TUW Library | Pose2D, Tf2D, Figure, MapHeader |
| Stage Simulator | 2D robot simulation |
| rqt_reconfigure | Live parameter tuning |
| CMake / colcon | Build system |

---

## 📊 Results

- Particles successfully **converge near the true robot pose** under both sensor models
- Scan model produces smooth likelihood field with clear wall highlighting
- Beam model ray-casting correctly stops at obstacles with green hit-point markers
- Both resampling strategies tested and validated against professor reference outputs

---

## 🗂️ Repository Structure

```
ws02/src/mr/
├── mr_pf/          # Particle filter node (sensor models, resampling, visualization)
├── mr_move/        # Wanderer navigation controller
├── mr_viz/         # Visualization utilities
└── exercises/      # Exercise questions and documentation
```

---

## 🚀 How to Run

```bash
# Build
cd ~/projects/mr2026/ws02
colcon build
source install/setup.bash

# Launch Stage simulator
ros2 launch stage_ros2 stage.launch.py world:=cave

# Launch particle filter (scan model)
ros2 launch mr_pf pf_launch.py \
  particle_filter_params_file:=particle_filter.yaml \
  particle_filter_map_file:=cave.png \
  sensor_model:=scan \
  level:=0

# Launch particle filter (beam model)
ros2 launch mr_pf pf_launch.py \
  particle_filter_map_file:=cave.png \
  sensor_model:=beam \
  level:=0
```

---

## 📚 References

- Thrun, Burgard, Fox — *Probabilistic Robotics* (2005), Tables 5.1, 6.3
- TU Wien Mobile Robotics Course 2026S