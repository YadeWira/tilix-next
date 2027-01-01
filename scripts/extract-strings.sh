#!/bin/sh
set -e

DOMAIN=tilix-next
BASEDIR=$(cd "$(dirname "$0")/.." && pwd)
OUTPUT_FILE=${BASEDIR}/po/${DOMAIN}.pot

# Relative paths keep the location of this checkout out of the catalogs
cd "$BASEDIR"

echo "Extracting translatable strings... "

# Extract the strings from D source code. Since xgettext does not support D
# as a language we use Vala, which works reasonable well.
find source -name '*.d' | xgettext \
  --output $OUTPUT_FILE \
  --files-from=- \
  --directory=$BASEDIR \
  --language=Vala \
  --keyword=C_:1c,2 \
  --from-code=utf-8 \
  --add-comments=TRANSLATORS

xgettext \
  --join-existing \
  --output $OUTPUT_FILE \
  --directory=$BASEDIR \
  data/nautilus/open-tilix-next.py

# Glade UI Files
find data/resources/ui -name '*.ui' | xgettext \
  --join-existing \
  --output $OUTPUT_FILE \
  --files-from=- \
  --directory=$BASEDIR \
  --language=Glade \
  --from-code=utf-8

xgettext \
  --join-existing \
  --output $OUTPUT_FILE \
  --default-domain=$DOMAIN \
  --package-name=$DOMAIN \
  --directory=$BASEDIR \
  --foreign-user \
  --language=Desktop \
  data/desktop/com.gexperts.TilixNext.desktop.in

TMP_METAINFO_FILE=${BASEDIR}/data/metainfo/com.gexperts.TilixNext.appdata.xml.rel.in
appstreamcli news-to-metainfo ${BASEDIR}/NEWS \
  ${BASEDIR}/data/metainfo/com.gexperts.TilixNext.appdata.xml.in \
  data/metainfo/com.gexperts.TilixNext.appdata.xml.rel.in
xgettext \
  --join-existing \
  --output $OUTPUT_FILE \
  --default-domain=$DOMAIN \
  --package-name=$DOMAIN \
  --directory=$BASEDIR \
  --foreign-user \
  --language=appdata \
  data/metainfo/com.gexperts.TilixNext.appdata.xml.rel.in
rm -f ${TMP_METAINFO_FILE}

# Merge the messages with existing po files
echo "Merging with existing translations... "
for file in ${BASEDIR}/po/*.po
do
  echo -n $file
  msgmerge -F --update $file $OUTPUT_FILE
done

echo "Updating LINGUAS file..."
find ${BASEDIR}/po \
        -type f \
        -iname "*.po" \
        -printf '%f\n' \
        | grep -oP '.*(?=[.])' | sort \
        > ${BASEDIR}/po/LINGUAS

# Update manpage translations
echo "Updating manpage translations..."
if type po4a-updatepo >/dev/null 2>&1; then
  MANDIR=${BASEDIR}/data/man
  po4a-gettextize -f man -m ${MANDIR}/tilix-next.1 -p ${MANDIR}/po/tilix-next.1.man.pot
  for file in ${MANDIR}/po/*.man.po
  do
    echo -n $file
    po4a-updatepo -f man -m ${MANDIR}/tilix-next.1 -p $file
  done
fi
