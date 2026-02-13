ws00/src/Stage:
		git clone -b ros2 https://github.com/tuw-robotics/Stage.git $@

ws01/src/stage_ros2:
		git clone -b jazzy https://github.com/tuw-robotics/stage_ros2.git $@
		
clone-ws00: \
	ws00/src/Stage

clone-ws01: \
	ws01/src/stage_ros2 

clone-ws02: \
	ws02/src/iimr

clone-solutions:
	git clone -b main ssh://git@gitlab.tuwien.ac.at:822/lva-mr/2024-solution/ws-solution.git ws02/src/mr
	git clone -b devel ssh://git@gitlab.tuwien.ac.at:822/lva-mr/2024/ws.git ws02/src/mr-students
	touch ws02/src/mr-students/COLCON_IGNORE

clone: clone-ws00 clone-ws01 clone-ws02 

git-pull:
	git pull origin
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=${PROJECT_DIR}/{}/.. pull origin \;

git-status:
	git status -s
	find . -type d -name .git -exec echo {} \; -exec git --git-dir={} --work-tree=$(PROJECT_DIR)/{}/.. status -s \;
