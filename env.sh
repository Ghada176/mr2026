# script to source a ros2 project
if [ ! -f $PWD/.env.local ]; then
    PROJECTS_DIR=$(dirname "$PWD")
    PROJECT_NAME=$(basename "$PWD")
    CONTAINER_REGISTRY=registry.it.tuwien.ac.at/lva-mr/2026/root-mr
    touch .env.local
    echo "An '.env.local' did not exist and will be created."
    echo "export ROS_DISTRO=jazzy                         # defines your ROS distro" >> .env.local
    echo "export GZ_VERSION=harmonic                      # defines your GAZEBO version" >> .env.local
    echo "export CONTAINER_ENGINE=docker                  # defines the container engine docker or podman" >> .env.local
    echo "export PROJECT_NAME=$PROJECT_NAME               # defines your project name" >> .env.local
    echo "export PROJECTS_DIR=$PROJECTS_DIR               # defines your project folder" >> .env.local
    echo "export PROJECT_ROOT=$PWD                        # defines your project root" >> .env.local
    echo "export CONTAINER_REGISTRY=$CONTAINER_REGISTRY   # used to name container owner and defines registry" >> .env.local
    echo "export CONTAINER_PREFIX=mr2026                  # used to name container images" >> .env.local
    echo 'export USER_ID=$(id -u)                         # user id' >> .env.local
    echo 'export GROUP_ID=$(id -g)                        # group id' >> .env.local
    echo "export ROS_DOMAIN_ID=0                          # Can be used to avoid interference"  >> .env.local
    echo "export ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST  # nodes will only try to discover other nodes on the same machine "  >> .env.local
fi

source $PWD/.env.local # single quotes to do substitution when sourced -> other user can use same .env.local

if [ -f /.dockerenv ]; then
    export CONTAINER_ENGINE=docker
elif [ -f /run/.containerenv ]; then
    export CONTAINER_ENGINE=podman
else
    echo -e "\e[31mYou are not inside a container!\e[0m"
    return 0  # Exit with a status code 0 (success)
fi
echo -e "Welcome to the project \e[43;34m'$PROJECT_NAME'\e[0m (running in $CONTAINER_ENGINE)"

if [ ! -f /opt/ros/$ROS_DISTRO/setup.bash ]; then
    echo "ROS_DISTRO '$ROS_DISTRO' not installed!"
    return 0  # Exit with a status code 0 (success)
fi

source_ws () {
    if [ -f "$1" ]; then
        source $1
        echo "sourced $1"
    else 
        echo "$1 does not exist."
    fi
}

echo "** ROS2 $ROS_DISTRO initialized with GazeboSim $GZ_VERSION**"
source_ws /opt/ros/$ROS_DISTRO/setup.bash
source_ws ${PROJECT_ROOT}/ws00/install/setup.bash
source_ws ${PROJECT_ROOT}/ws01/install/setup.bash
source_ws ${PROJECT_ROOT}/ws02/install/setup.bash