ws00/src/gz-sim:
	git clone -b gz-sim8 git@github.com:gazebosim/gz-sim.git $@
	touch $@/COLCON_IGNORE

ws00/src/tf2_geometry:
	git clone https://github.com/tuw-robotics/tf2_geometry.git $@

ws00/src/ros_gz:
	git clone -b jazzy git@github.com:gazebosim/ros_gz.git  $@
	touch $@/COLCON_IGNORE

#ws00/src/plotjuggler:
#	mkdir  $@ 
#	cd $@;  git clone https://github.com/facontidavide/PlotJuggler.git
#	cd $@;  git clone https://github.com/PlotJuggler/plotjuggler-ros-plugins.git
#	cd $@;  git clone git@github.com:tuw-robotics/plotjuggler_msgs.git

ws00/src/ros_gz_project_template:
	git clone https://github.com/gazebosim/ros_gz_project_template.git  $@
	touch $@/COLCON_IGNORE

ws00/src/ros_gz_project_template-ssl:
	git clone git@github.com:gazebosim/ros_gz_project_template.git  $@
	touch $@/COLCON_IGNORE

ws00/src/behaviortree_ros2:
	git clone https://github.com/BehaviorTree/BehaviorTree.ROS2.git  $@

ws00/src/teleop_tools:
	git clone https://github.com/tuw-robotics/teleop_tools.git  $@

ws00/src/teleop_tools-ssl:
	git clone git@github.com:tuw-robotics/teleop_tools.git  $@

ws01/src/tf2_geometry:
	git clone -b git@github.com:tuw-robotics/tf2_geometry.git $@

ws01/src/iimr_gz:
	git clone -b jazzy git@gitlab.tuwien.ac.at:lva-iimr/ws2025/iimr_gz.git  $@

ws01/src/iimr_gz-solution:
	git clone -b jazzy git@gitlab.tuwien.ac.at:lva-iimr/ws2025-solution/iimr_gz.git  ws01/src/iimr_gz

ws02/src/iimr:
	git clone -b jazzy git@gitlab.tuwien.ac.at:lva-iimr/ws2025/iimr-ws.git  $@

ws02/src/iimr-solution:
	git clone -b jazzy git@gitlab.tuwien.ac.at:lva-iimr/ws2025-solution/iimr-ws.git  ws02/src/iimr

clone-ws00: \
	ws00/src/teleop_tools \
	ws00/src/tf2_geometry \
	ws00/src/behaviortree_ros2 

clone-ws01: \
	ws01/src/iimr_gz 

clone-ws02: \
	ws02/src/iimr

clone: clone-ws00 clone-ws01 clone-ws02 

pull:
	git pull origin
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=${PROJECT_DIR}/{}/.. pull origin \;

status:
	git status -s
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=$(PROJECT_DIR)/{}/.. status -s \;
