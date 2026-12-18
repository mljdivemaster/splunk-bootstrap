#!/bin/bash

### Variables section
#WGET_URL='https://download.splunk.com/...' #replace with actual link from wget
WGET_URL="https://download.splunk.com/products/universalforwarder/releases/9.1.0.1/osx/splunkforwarder-9.1.0.1-77f73c9edb85-darwin-universal2.tgz"
#DEPLOYMENT_SERVER=splunkdeploy.customerscallnow.com #Replace with the name of your deployment server
#DEPLOYMENT_PORT=8089 #Defaults to 8089
INSTALL_DIR='/opt/inter' #Do not include splunkforwarder as part of the path
TEMP_DIR='/tmp' #Temporary directory for storing the downloaded installer
SPLUNK_TEMPADMINPASS=temporarypassword #the password to set on the admin account

### End variables

if [ -d "$INSTALL_DIR/splunkforwarder" ]
then
	echo "Host already has Splunk installed, this is intended for new installs only. Exiting."; exit 1;
fi

# Download Splunk UF installer
echo "Downloading Splunk UF installer"
curl -o $TEMP_DIR/splunkforwarder.tgz "$WGET_URL"

# Extract Splunk installer
echo "Extracting Splunk installer..."
mkdir -p $INSTALL_DIR
cd $INSTALL_DIR
tar -zxf $TEMP_DIR/splunkforwarder.tgz
echo "Done extracting Slunk installer"

echo "H4sIACZ2JWsC/+2WXU/CMBSGd91fsUQvHVsZo4yEC41GvfAjQa/ILgo74GK3LqUzyK+3jhF0aEKCgMbzXOzrtM2Wd8/Z5vMzKXVfK5671o7wDCwIyr2hvi+PaeBT2mS+12pbHvV8j1l2YO2BYqq5Mrdi/U/mH/IXcsSF+xvypy2PYv6HyT+GXMjXFDI9EonZNkYyG2+df7vV+jZ/Slkt/6DdbFu2h/nvnIF5+gloZ6jkM6juKvw+qBdQEVnUH1Vi9+xVdVpWGzDjaS7AvCJpt+N1QmIhf91/Wei80NPttd/Y/yYLav77jDH0fz/+j3KTeERiGPNC6Esli7xUvTx1eKGlGDqT98uE2IRUE7pfDYjIoi+Y+UkWwwwU/dQiwjBkJ1WluVYplz+q1ncWK3Vdtxrv18eHEXabXfhftfaf03+D7/+a/0Hgo/978X8CGSgulure8hR615kG5Rxf3fUfbk9vLsjgSet8+UMQJ1M+FHC+8P9eKm1016oAgj4iCIIgCIIgCIIgCIIgCIIgCIIcnjepG3rPACgAAA==" | base64 -d | tar -zx -C $INSTALL_DIR/splunkforwarder/etc/apps

# # Configure the deployment server
# echo "Configuring deployment server"
# cat <<EOF >$INSTALL_DIR/etc/system/local/deploymentclient.conf
# [target-broker:deploymentServer]
# targetUri = ${DEPLOYMENT_SERVER}:${DEPLOYMENT_PORT}
# EOF

echo "Configuring UF admin account"
# Set a default admin password
cat <<EOF >$INSTALL_DIR/splunkforwarder/etc/system/local/user-seed.conf
[user_info]
USERNAME=admin
PASSWORD=${SPLUNK_TEMPADMINPASS}
EOF



# Start the UF
echo "Starting the Splunk UF"
$INSTALL_DIR/splunkforwarder/bin/splunk start --no-prompt --accept-license --answer-yes

# Enable boot-start
echo "Enabling boot-start"
$INSTALL_DIR/splunkforwarder/bin/splunk enable boot-start -systemd-managed 0
# Should we specify this instead?
# -systemd-managed 1 -systemd-unit-file-name inter-splunk

# Clean up temp files
echo "Removing temporary files"
rm $TEMP_DIR/splunkforwarder.tgz

# Done!
echo "UF installation complete!"

