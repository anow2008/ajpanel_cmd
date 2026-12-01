#!/bin/sh
# ==============================================================================
# SCRIPT : Download ajpanel_menu_Haitham.xml & Save as ajpanel_menu.xml
# ==============================================================================

BACKUP_DIR=$(sed -n 's/^config\.plugins\.AJPanel\.backupPath=//p' /etc/enigma2/settings 2>/dev/null | head -n 1)

# Default backup dir if unset
[ -z "$BACKUP_DIR" ] && BACKUP_DIR="/etc/enigma2"
BACKUP_DIR="${BACKUP_DIR%/}/"

# Extra target paths
EXTRA_DIR_1="/etc/enigma2/AJPanel"
EXTRA_DIR_2="/media/hdd/Ajpanel_Eliesatpanel"

EXTRA_DIR_1="${EXTRA_DIR_1%/}/"
EXTRA_DIR_2="${EXTRA_DIR_2%/}/"

if [ ! -d "$BACKUP_DIR" ]; then
	echo "Error: Backup directory '$BACKUP_DIR' does not exist." >&2
	exit 1
fi

for D in "$EXTRA_DIR_1" "$EXTRA_DIR_2"; do
	if ! mkdir -p "$D" 2>/dev/null; then
		echo "Error: Cannot create directory '$D'." >&2
		exit 1
	fi
done

SRC_FNAME="ajpanel_menu_Haitham.xml"
DEST_FNAME="ajpanel_menu.xml"
URL="https://gitlab.com/hmeng80/AjPanel/-/raw/main/${SRC_FNAME}?ref_type=heads"
TARGET="${BACKUP_DIR}${DEST_FNAME}"
TMP_FILE="${TARGET}.tmp.$$"

echo "--------------------------------------------------"
echo ">>>>>  Downloading $SRC_FNAME as $DEST_FNAME  <<<<<"

if wget -q --no-check-certificate -O "$TMP_FILE" "$URL" && [ -s "$TMP_FILE" ]; then
	mv -f "$TMP_FILE" "$TARGET"
	echo "Saved to $TARGET"

	for D in "$EXTRA_DIR_1" "$EXTRA_DIR_2"; do
		DEST="${D}${DEST_FNAME}"
		if cp -f "$TARGET" "$DEST" 2>/dev/null && [ -s "$DEST" ]; then
			echo "Copied to $DEST"
		else
			echo "Warning: Failed to copy to $DEST" >&2
			exit 1
		fi
	done
else
	rm -f "$TMP_FILE"
	echo "Failed to download $SRC_FNAME" >&2
	exit 1
fi
