#!/bin/bash

# find the project parent folder related to the current file
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

# define release folder
SRC=$DIR
# DES="${DIR//-private/-release}"
DES="$DIR-release"
echo "Destination: $DES"
if [ "$SRC" == "$DES" ]; then
  echo "Source and destination are equal!!!"
  exit 1  # Exit with status 1 (or any non-zero value to indicate an error)
fi
read -p "Do you want to proceed? (yes/no): " user_input
# Convert input to lowercase to handle variations like Yes, YES, yEs, etc.
user_input=$(echo "$user_input" | tr '[:upper:]' '[:lower:]')

# Check if the input is "yes"
if [ "$user_input" == "yes" ]; then
  echo "Proceeding with the script..."
  # Place the rest of your script here
else
  echo "Exiting the script."
  exit 0  # Exit with a status code 0 (success)
fi

### The magic starts here 
if [ ! -d "$DES" ]; then
    echo "going to clone into $DES"
    git clone git@gitlab.tuwien.ac.at:lva-iimr/ws2025/root-iimr.git $DES
fi
cd $DES
git pull
make clone

rsync -av --exclude={.git,__pycache__,release.sh,ws*} --delete $SRC/* $DES/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/.devcontainer $DES/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/.vscode $DES/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws01/src/iimr_gz $DES/ws01/src/
rsync -av --exclude={.git,__pycache__,release.sh} --delete  $SRC/ws02/src/iimr/README.md $DES/ws02/src/iimr/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws02/src/iimr/iimr_control $DES/ws02/src/iimr/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws02/src/iimr/iimr_pose_tools $DES/ws02/src/iimr/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws02/src/iimr/iimr_msgs $DES/ws02/src/iimr/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws02/src/iimr/iimr_actions $DES/ws02/src/iimr/
rsync -av --exclude={.git,__pycache__,release.sh} --delete $SRC/ws02/src/iimr/iimr_behavior $DES/ws02/src/iimr/


# replace the color scheme from Dark to Light
find $DES/.vscode/settings.json -type f -exec sed -i 's/Default Dark Modern/Ayu Dark Bordered        /g' {} +
# removes lines between REMOVE_START and REMOVE_END
find $DES -type f -name "*" -exec sed -i '/REMOVE_START/,/REMOVE_END/d' {} + # removes lines
# removes with comment RWC: means all lines with RWC are commented out
find $DES -type f -name "*" -exec sed -i '/RWC:/ s|^|//|' {} + # removes with comment 
# removes the RWC: from the header and source files
find $DES -type f  \( -iname "*" -o -iname "*.cpp" \) -exec sed -i 's|'RWC:'|''|g' {} + # removes the RWC: string
# removes lines with DO_NOT_RELEASE_THIS_LINE commend
find $DES -type f -exec grep -l "DO_NOT_RELEASE_THIS_LINE" {} \; -exec sed -i '/DO_NOT_RELEASE_THIS_LINE/d' {} \;


push_repo () {
      read -p "Do you want push $1? (yes/no): " user_input
      # Convert input to lowercase to handle variations like Yes, YES, yEs, etc.
      user_input=$(echo "$user_input" | tr '[:upper:]' '[:lower:]')

      # Check if the input is "yes"
      if [ "$user_input" == "yes" ]; then
        cd $1
        read -p "Enter your git commit msg: " user_input
        git commit -am "$user_input"
        git push
      fi
}

push_repo $DES
push_repo $DES/ws01/src/iimr_gz
push_repo $DES/ws02/src/iimr

exit 0  # Exit with a status code 0 (success)


