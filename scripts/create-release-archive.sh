#!/usr/bin/env sh
# Builds a release build, installs it into a staging prefix and zips it.
export TILIX_NEXT_ARCHIVE_PATH="/tmp/tilix-next/archive";

rm -rf ${TILIX_NEXT_ARCHIVE_PATH}

CURRENT_DIR=$(pwd)

echo "Building application..."
cd "$(dirname "$(realpath "$0")")/.."
dub build --build=release --compiler=ldc2
strip tilix-next

./scripts/install.sh ${TILIX_NEXT_ARCHIVE_PATH}/usr

# Remove compiled schema
rm ${TILIX_NEXT_ARCHIVE_PATH}/usr/share/glib-2.0/schemas/gschemas.compiled

echo "Creating archive"
cd ${TILIX_NEXT_ARCHIVE_PATH}
zip -r tilix-next.zip *

cp tilix-next.zip ${CURRENT_DIR}/tilix-next.zip
cd ${CURRENT_DIR}
