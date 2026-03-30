ARG CONTAINER_REGISTRY
ARG CONTAINER_PREFIX
ARG ROS_DISTRO
ARG GZ_VERSION
ARG ROOT_CONTAINER=${CONTAINER_REGISTRY}/${CONTAINER_PREFIX}-${ROS_DISTRO}
FROM $ROOT_CONTAINER

ARG USERNAME
ARG USER_UID
ARG USER_GID
ARG PROJECTS_DIR

# Delete user if it exists in container (e.g Ubuntu Noble: ubuntu)
RUN if id -u $USER_UID ; then userdel `id -un $USER_UID` ; fi

# Create the user
RUN groupadd --gid $USER_GID $USERNAME \
    && useradd --uid $USER_UID --gid $USER_GID -m $USERNAME \
    #
    # [Optional] Add sudo support. Omit if you don't need to install software after connecting.
    && apt-get update \
    && apt-get install -y sudo \
    && echo $USERNAME ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/$USERNAME \
    && chmod 0440 /etc/sudoers.d/$USERNAME
RUN usermod -a -G dialout $USERNAME
RUN usermod -a -G tty $USERNAME
RUN usermod -a -G video $USERNAME
RUN mkdir -p $PROJECTS_DIR \
    && chown -R  $USERNAME:$USERNAME $PROJECTS_DIR 
RUN apt-get update && apt-get upgrade -y
ENV SHELL=/bin/bash

# ********************************************************
# * Anything else you want to do like clean up goes here *
# ********************************************************

# [Optional] Set the default user. Omit if you want to keep the default as root.
USER $USERNAME
# change bash colour in container
RUN sed -i 's|\\\[\\033\[01;32m\\\]\\u@\\h|\\\[\\033\[01;43m\\\]\\u@\\h|g' ~/.bashrc 
CMD ["/bin/bash"]
