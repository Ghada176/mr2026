ws00/src/Stage:
		git clone -b ros2 git@github.com:tuw-robotics/Stage.git $@

ws01/src/stage_ros2:
		git clone -b jazzy git@github.com:tuw-robotics/stage_ros2.git $@
		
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
