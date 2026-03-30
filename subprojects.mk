ws00/src/Stage:
		git clone -b ros2 https://github.com/tuw-robotics/Stage.git $@
		
ws00/src/marker_msgs:
		git clone -b ros2 https://github.com/tuw-robotics/marker_msgs.git $@

ws00/src/marker_rviz_plugin:
		git clone -b jazzy https://github.com/tuw-robotics/marker_rviz_plugin.git $@

ws01/src/tuw_geometry:
		git clone -b jazzy https://github.com/tuw-robotics/tuw_geometry.git $@

ws01/src/stage_ros2:
		git clone -b jazzy https://github.com/tuw-robotics/stage_ros2.git $@

ws02/src/mr:
		git clone -b jazzy git@gitlab.tuwien.ac.at:lva-mr/2026/mr.git $@

clone-ws00: \
	ws00/src/Stage \
	ws00/src/marker_msgs \
	ws00/src/marker_rviz_plugin

clone-ws01: \
	ws01/src/tuw_geometry \
	ws01/src/stage_ros2

clone-ws02: \
	ws02/src/mr


clone: clone-ws00 clone-ws01 clone-ws02 

git-pull:
	git pull origin
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=${PROJECT_DIR}/{}/.. pull origin \;

git-status:
	git status -s
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=$(PROJECT_DIR)/{}/.. status -s \;
