---
title: "ROS2 Setup - Project Root"
documentclass: scrreprt
subtitle: "LVA 191.012 Mobile Robotics 2026 at TU Wien"
author: lva-mr@list.tuwien.ac.at
date: \today
numbersections: false
linkcolor: blue 
geometry: margin=2cm
fontsize: 10pt
papersize: a4
---

## Project root for the [LVA 191.012 Mobile Robotics SS2026](https://tiss.tuwien.ac.at/course/courseDetails.xhtml?courseNr=191012)


To maintain a consistent folder structure, we suggest placing this and similar projects in `$HOME/projects`. 
We will refer to this directory as `PROJECTS_DIR`. 
The actual project should be located at `$HOME/projects/mr2026`, which we will call `PROJECT_ROOT`. 
This document provides detailed installation and setup instructions for the lecture environment.

## System Architecture

The simulated robot is controlled by *ROS2* (version "*jazzy*") which runs inside a docker container emulating *Ubuntu 24.04*.
The docker container is hosted by an *Ubuntu 22.04* or *24.04* system.
This Ubuntu System may run natively (for students willing to set up a machine with Ubuntu) or it may be part of the Windows Subsystem for Linux (as an option for students running Windows 10, build 19044 or newer).

Other operating systems and versions can be used to host the docker container at your own risk, without any support.

If you wish to use a native installation, follow one of the many guides available on the internet to prepare your system before following the instructions under **Installing Docker and ROS2**.

If you instead want to use the Windows Subsystem for Linux, please follow the guide presented in **Addendum A** to prepare the subsystem before proceeding with **Installing Docker and ROS2**.

**Please prepare your system carfully**


---


## Installing Docker and ROS2

### Docker
1. First install docker on your system <br> Details can be found under [Install using the apt repository](https://docs.docker.com/engine/install/ubuntu/#install-using-the-repository)
2. Setup your user to manage Docker <br> Details can be found under [Manage Docker as a non-root user](https://docs.docker.com/engine/install/linux-postinstall/#manage-docker-as-a-non-root-user) 

### Directories
We distinguish between

* Projects directory - place with all projects you are working on (`~/projects`)
* Project root - a single project (`~/projects/mr2026`)
* Workspace directory - defined by the ROS-Ecosystem to host nodes with sources and binaries. <br> A single project can host multiply workspaces. (`~/projects/mr2026/ws00`, `~/projects/mr2026/ws01`, `~/projects/mr2026/ws02`)

#### Projects directory:
Create a projects directory somewhere in your home directory on the docker host, e.g. in `~/projects`. It will be used to host your projects.

##### `.bashrc`

Prepare your _.bashrc_ so that your work space get sourced if you open a terminal in work space with an _env.sh_ file. All other ROS project sourcing commands in your _.bashrc_ should be removed! 
```
echo 'export PROJECTS_DIR=${HOME}/projects' >> ~/.bashrc           # defines your projects base
echo "if [ -f "env.sh" ]; then source env.sh; fi" >> ~/.bashrc     # forces your bash to source env.sh if it exists
source ~/.bashrc                                                   # reloads/sources your bash
mkdir ${PROJECTS_DIR}                                              # creates the PROJECTS_DIR folder
```

#### Project root
The project root will host our project. The directory structure is available as a git repository ready for you to clone.

##### Clone Project Root repository

Configure and add your SSH key to our gitlab server at [gitlab.tuwien.ac.at](gitlab.tuwien.ac.at). A tutorial is available at [https://docs.gitlab.com/ee/user/ssh.html](https://docs.gitlab.com/ee/user/ssh.html)
We are also suggesting creating a GitHub account and to upload ssh keys as well (https://github.com/settings/keys).

If the .bashrc is ready, we can source it and clone the project root into a directory named "mr2026".
``` bash
source ~/.bashrc
git clone git@gitlab.tuwien.ac.at:lva-mr/2026/root-mr.git ${PROJECTS_DIR}/mr2026
```

##### `.env.local`
To host multiple mobile robotics projects, we introduced a `.env.local` file. It configures your project and is used by `env.sh`
It will be created when env.sh is sourced for the first time and it should not be commited into any repository.

``` bash
cd ${PROJECTS_DIR}/mr2026
source ~/.bashrc    
```

On a system with a native ROS installation or inside your docker container, you will see

``` bash
Welcome to the project ' ... '
** ROS2 ... initialized with GazeboSim ... **
sourced /opt/ros/ ... /setup.bash
... ws00/install/setup.bash does not exist.
... ws01/install/setup.bash does not exist.
... ws02/install/setup.bash does not exist.
```

On a docker host without ROS, you will instead see
``` bash
An '.env.local' did not exist and will be created.
You are not inside a docker container!
```

#### Workspace directories:

We are using two workspaces, `ws01` and `ws02`. `ws01` holds existing stuff like our simulation environment. `ws02` holds your things. There is also a `ws00` but this one is only for people interested in details to ROS2 navigation.

##### Clone 
If the .bashrc and the project root is ready we can source it and use the probided Makefile to clone the repos containing the packages we want to use into the correct workspaces.

``` bash
cd ${PROJECT_ROOT}
make clone-ws00
make clone-ws01
```

#### VSCode:
Install vscode with the Remote Development Extension on your docker host machine. More details can be found under [Setup ROS 2 with VSCode and Docker](https://docs.ros.org/en/jazzy/How-To-Guides/Setup-ROS-2-with-VSCode-and-Docker-Container.html). Note that this codeblock can be skipped if you are using the WSL and have installed VSCode on Windows.
``` bash
# Install VSCode on your docker host 
sudo apt-get update
sudo apt-get install -y  wget apt-transport-https software-properties-common
wget -q https://packages.microsoft.com/keys/microsoft.asc -O- | sudo apt-key add -
sudo add-apt-repository \
  "deb [arch=amd64] https://packages.microsoft.com/repos/vscode stable main"
sudo apt-get update
sudo apt-get install -y code

# Install Remote Development Extension
code --install-extension ms-vscode-remote.vscode-remote-extensionpack
# Other useful extensions
code --install-extension ms-vscode.cpptools
code --install-extension ms-vscode.cmake-tools
code --install-extension ms-python.python
code --install-extension ms-vscode.makefile-tools
```
##### Open and Build Development Container using vscode

##### Base Container #### 
You can download the image or build it on your own, both take time.
The download is the faster choice if you are in the university network with your computer.

1. You can build the base container.
2. You can download the base container.

If you have a slow network, you should build it.

###### Option 1. Build Container ##### 
Run the following commands and get a coffee.
``` bash
cd ${PROJECT_ROOT}
source env.sh
make base
```
###### Option 2. Download Container ##### 
Create [Personal access tokens](https://gitlab.tuwien.ac.at/-/user_settings/personal_access_tokens) as shown on the screenshot.

![image](./res/screenshot_gitlab_create_access_token.png){width=300px}

With the token you can login on the registry.
``` bash
source env.sh
docker login registry.it.tuwien.ac.at -u YOUR-GITLAB-USERNAME 
make pull
```
![image](./res/screenshot_gitlab_login_docker_pull.png){width=300px}


##### Development Container #### 

Open VSCode by runnig the following lines on the docker host
``` bash
cd ${PROJECT_ROOT}
code .
```
Use ``View->Command Palette...`` or ``Ctrl+Shift+P`` to open the command palette.
Search for the command ``Dev Containers: Reopen in Container`` and execute it.<br>
![image](./res/screenshot_vscode_first_launch_host.png){width=300px}

This will build your development Docker container for you.
It will be quick because most things were already prepared in the base container (If you get stuck here, have a look at **Addendum C**).
You are now inside the container.<br>
![image](./res/screenshot_vscode_first_launch_container.png){width=300px}


##### Terminal in your container
###### VSCode terminal
Now you can use the terminal inside VSCode to run commands. We customized the container image for you so that it is easier for you to distinguish between a host and a container terminal.
These changes are:

* The running container host name is mr2026
* The user and the host name in the terminal have a yellow background.<br>
![image](./res/screenshot_vscode_terminal_open.png){width=300px}
![image](./res/screenshot_vscode_new_terminal.png){width=300px}
###### Attached terminal

Another way to connect to a running Docker container is via a standard terminal. You can use the following command to do so:
``` bash
cd ${PROJECT_ROOT}
# it runs: docker exec -it -e TERM=xterm-256color -w $(PROJECT_ROOT) $(PROJECT_NAME) bash
make attach
```
We __strongly suggest__ using a terminal attached to the Docker container to run commands rather than the built-in VS Code terminal, as VS Code does not forward all keyboard shortcuts. 

![image](./res/screenshot_ubuntu_terminal_attached.png){width=300px}


##### building ws00
ws00 only needs to be built once. It typically contains external tools that do not require modification.

``` bash
cd ${PROJECT_ROOT}
make clone-ws00  # clones repositories
make rosdep      # is only needed once to install dependencies inside your docker container
make build-ws00  # builds ws00
```

##### building ws01
ws01 holds the interface to the simulation eviroment used.

``` bash
# builds ws01
make clone-ws01  # clones repositories
make rosdep      # is only needed once to install dependencies inside your docker container
make build-ws01  # builds ws00
```

##### building ws02
ws02 is the workspace for your code.
It will be installed and tested truing the first exercise.


###### Test ws00 and ws01

In order to test ws00 and ws01 let us launch Stage and a keyboard control node in two bashes using tmux.<br>

``` bash
 tmux new-session \; split-window -v
```
__HINT__: To use copy and paste with your mouse in tmux, hold down the **Shift** key while performing the action.


``` bash
# launches stage with a vehicle
ros2 launch stage_ros2 stage.launch.py world:=cave
```

``` bash
ros2 run teleop_twist_keyboard teleop_twist_keyboard
```

![image](./res/screenshot_stage_keyboard_control.png){width=600px}

---


## Addendum
### A: Windows Subsystem for Linux
If you are running either Windows 10 (Build 19044 or newer) or Windows 11, you can make use of the Windows Subsystem for Linux as a host for your docker container instead of a native Ubuntu installation. This part of the instructions is designed to get this subsystem set up, so you can follow along with Section .

#### VSCode
VSCode is the only piece of software which can not be installed inside the WSL. Luckily, tt will be made be available to the Linux subsystem automatically if it is installed under windows.
Start off by installing VSCode on your Windows-system [here](https://code.visualstudio.com/download).
After finishing the installation, use the GUI to search for and install the following useful extensions:
* Dev Containers
* C/C++
* CMake Tools
* Makefile Tools
* Python

#### WSL Setup
Run powershell as an administrator and use the command below to install WSL with an image of the default distribution (which conveniently happens to be Ubuntu Jammy!).
```
wsl --install
```
After successfully installing WSL, reboot your machine. 
You should now see a terminal which is in the process of decompressing the downloaded files. After a while, it will ask you to set up a UNIX user account. Follow along with the instructions, and your Ubuntu environment is ready.

![image](./res/screenshot_wsl_user.png){width=300px}

To finish the setup, install the make-package needed to work with Makefiles.

```
sudo apt install make
```

Thats all the setup required to prepare the WSL for this course.

Some useful tips at the end:
* To launch another WSL terminal, use the shortcut found in your start menu. Alternatively, you can use the [Windows Terminal](https://apps.microsoft.com/detail/9n0dx20hk701) which provides convenient access to the Linux Subsystem.
* You can use the Windows file browser to view the files of the Linux subsystem if you want to get a quick overview outside of the terminal.

You are now ready to follow along with part A of these instructions. However, since you have already set up VSCode and all required extensions, you can skip the first code block of the VSCode chapter.

#### WSL Issues
##### missing `/dev/dri`
The container fails to start because the `/dev/dri` folder is missing, preventing the bind mount. The error appears as follows:  
`Error response from daemon: invalid mount config for type "bind": bind source path does not exist: /dev/dri`

__Solution:__  
Create the directory in the subsystem before launching VS Code:

```bash
sudo mkdir -p /dev/dri
```

### B: Helpful Tips

* Increase the `HISTSIZE` and `HISTFILESIZE` within the `.bashrc` by a factor of 10 (already done in the virtual box).
* Use bash-completion using the Tab key! 
* Search for old commands in bash using `Ctrl`+`R`.
* Checkout the program tmux 


### C: Common Issues
####  The authenticity of host 'github.com (....)' can't be established
```
Cloning into 'ws01/src/Stage'...
The authenticity of host 'github.com (140.82.121.4)' can't be established.
ED25519 key fingerprint is SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU.
This key is not known by any other names
Are you sure you want to continue connecting (yes/no/[fingerprint])? ^Cmake: *** wait: No child processes.  Stop.
make: *** Waiting for unfinished jobs....
make: *** wait: No child processes.  Stop.
```
__Solution:__
Change to https or upload your SSL key on github (or gitlab, should you get a similar error when cloning from there)!

Changing the entries in the Makefile
```
sed -i 's/ssh:\/\/git@gitlab.tuwien.ac.at:822\//https:\/\/gitlab.tuwien.ac.at\//g' subprojects.mk  # key -> https
sed -i 's/https:\/\/gitlab.tuwien.ac.at\//ssh:\/\/git@gitlab.tuwien.ac.at:822\//g' subprojects.mk  # https -> key
```
Changing existing repos
```
find -path */.git/config -exec sed -i 's/ssh:\/\/git@gitlab.tuwien.ac.at:822\//https:\/\/gitlab.tuwien.ac.at\//g' {} + # key -> https
find -path */.git/config -exec sed -i 's/https:\/\/gitlab.tuwien.ac.at\//ssh:\/\/git@gitlab.tuwien.ac.at:822\//g' {} + # https -> key
```

####  Devcontainer Build/Attach stuck at "Connection to container"
On certain version combinations of involved software, the VScode devcontainer extension is prone to locking up when trying to connect to a container after successfully starting it (to see if the container was successfully started, you can run `docker ps`).

You can work around this issue by using the `Ctrl` + `Shift` + `P` shortcut to bring up the command pallete and running the `Developer:Reload Window`-command.

For more info, see [this github issue](https://github.com/microsoft/vscode-remote-release/issues/11306).

####  Failure to build a workspace due to CMake error
Should you be unable to build a package due to missing dependencies, the build process of the entire workspace will be aborted.
![image](./res/screenshot_build_fail_no_container.png){width=300px}

__Solution:__
Make sure you have started the Docker container and that VSCode or the terminal which you are currently using is connected to the container.


####  GUI applications fail to start inside the Docker container
If GUI applications are not working from inside the container, your display manager may not be configured to work with Docker.

__Solution:__
If you are running X11 (as is the default on Ubuntu systems), you can explicitly enable X11 forwarding for Docker by running the command below.
```
xhost +local:docker
```
If this command does not solve the issue, you might have to play around with your `$DISPLAY` environment variable inside the container.


#### Issues running docker on WSL
Some students have reported issues when running docker on the WSL.
Using a [setup guide for the appropriate Ubuntu version](https://dev.to/0xkoji/setting-up-docker-on-wsl2-with-ubuntu-2404-an-easy-guide-59cd), granting the windows user full administrator privileges and disabling any VPNs was able to solve these issues in the past.


### D: Unsupported installations
#### Running ROS natively without Docker
If you do not want to work with the provided Docker Container, you can install all required packages natively on your *Ubuntu 24.04* system.
First, you will have to install ROS2 *jazzy*, a guide can be found [here](https://docs.ros.org/en/jazzy/Installation/Ubuntu-Install-Debs.html) (make sure to pick the bare-bones 'ros-jazzy-ros-base'-package).

Then, take a look at "Dockerfile-base" located in this repository. This file is contains the instructions Docker requires to download all other required packages. Luckily, it is human-readable, so you can manually install the listed packages by executing the listed commands in the terminal.
Make sure to remove `RUN` from every command, preface them with `sudo` instead and substitute all occurences of `$ROS_DISTRO` with `jazzy`.

Finally, install VSCode and the required extensions.


### Podman

To use **Podman** instead of Docker, you must modify your environment files and your local VS Code configuration.

#### CONTAINER_ENGINE
In `.env.local` or `env.sh`, set the `CONTAINER_ENGINE` variable to `podman`.

#### Local VS Code Settings
Update `~/.config/Code/User/settings.json` with the following lines:

```json
{
  "dev.containers.dockerPath": "podman",
  "dev.containers.dockerComposePath": "podman-compose",
  "docker.host": "unix:///run/user/1000/podman/podman.sock"
}
```
#### Troubleshooting Permissions
If you encounter permission issues, add `--userns=keep-id` to the runArgs in `devcontainer.json`. If you use `make run`, also add this flag to the run command in `.devcontainer/Makefile`.


### General Issues

#### Permissions on `.devcontainer/users/projects`

The container engine mounts the project folder `${PROJECT_ROOT}` and the `.ssh` directory into the devcontainer, creating these folders automatically for the mount.

Currently, these folders are created with `root` ownership when using Docker, or with UID `100000` when using Podman. This causes permission issues when trying to move or remove the `.devcontainer/users` folder later. You can solve this by updating the permissions with:

```bash
sudo chown -R $(id -u):$(id -g) ${PROJECT_ROOT}/.devcontainer/users
```