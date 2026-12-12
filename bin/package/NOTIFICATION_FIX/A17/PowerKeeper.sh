work_dir=$(pwd)
source $work_dir/functions.sh
MAIN_FOLDER="$work_dir/build/baserom/images"
deviceTYPE=$(cat $work_dir/bin/ddevice/device_type.txt)
APKEDITOR="java -jar $work_dir/bin/apktool/apke.jar"


patch "Patching PowerKeeper"
#ready for patch
mkdir -p $work_dir/apk_temp
isPowerKeeperDIR=$(find "$MAIN_FOLDER" -type d -name "PowerKeeper")
isPowerKeeper=$(find "$MAIN_FOLDER" -type f -name "PowerKeeper.apk")
$APKEDITOR d -t raw -f -no-dex-debug -i $isPowerKeeper -o $work_dir/apk_temp/isPowerKeeper.apk.out >/dev/null 2>&1
Smali2=$(find "$work_dir/apk_temp/isPowerKeeper.apk.out" -type f -name GmsObserver.smali)
if [ -z "$Smali2" ]; then
    echo "GmsObserver.smali not found"
    exit 1
fi
smali_root="${Smali2%/com/miui/powerkeeper/utils/GmsObserver.smali}"
patch -d "$smali_root" -p2 --forward --batch \
    < "$work_dir/bin/package/NOTIFICATION_FIX/A17/patch/powerkeeper_notiffix.diff"
grep -q "persist.sys.notiffix.keep_gms" "$Smali2"

#Finishing
PowerKeeper=$(basename $isPowerKeeper)
$APKEDITOR b -f -i $work_dir/apk_temp/isPowerKeeper.apk.out -o $work_dir/apk_temp/final/$PowerKeeper >/dev/null 2>&1

if [ -f "$work_dir/apk_temp/final/$PowerKeeper" ]; then
    rm -rf $isPowerKeeperDIR/*
    cp -rf $work_dir/apk_temp/final/$PowerKeeper $isPowerKeeperDIR
fi

rm -rf $work_dir/apk_temp
patch "Done"
