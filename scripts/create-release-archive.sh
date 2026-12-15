#!/usr/bin/env sh
# Builds a release build, installs it into a staging prefix and zips it.
export TILIX_NG_ARCHIVE_PATH="/tmp/tilix-ng/archive";

rm -rf ${TILIX_NG_ARCHIVE_PATH}

CURRENT_DIR=$(pwd)

echo "Building application..."
cd "$(dirname "$(realpath "$0")")/.."
dub build --build=release --compiler=ldc2
strip tilix-ng

./scripts/install.sh ${TILIX_NG_ARCHIVE_PATH}/usr

# Remove compiled schema
rm ${TILIX_NG_ARCHIVE_PATH}/usr/share/glib-2.0/schemas/gschemas.compiled

echo "Creating archive"
cd ${TILIX_NG_ARCHIVE_PATH}
zip -r tilix-ng.zip *

cp tilix-ng.zip ${CURRENT_DIR}/tilix-ng.zip
cd ${CURRENT_DIR}
