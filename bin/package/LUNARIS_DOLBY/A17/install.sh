#!/usr/bin/env bash
set -e
work_dir=$(pwd)
source "$work_dir/functions.sh"
images="$work_dir/build/baserom/images"
root="$work_dir/bin/package/LUNARIS_DOLBY/A17"

apk="$root/LunarisDolby.apk"
if [[ ! -f "$apk" ]]; then
    patch "LunarisDolby APK not found"
    exit 1
fi

patch "Installing LunarisDolby"
install -D -m 0644 "$apk" "$images/system_ext/priv-app/LunarisDolby/LunarisDolby.apk"
install -D -m 0644 "$root/patch/privapp-permissions-dolby.xml" \
    "$images/system_ext/etc/permissions/privapp-permissions-dolby.xml"
install -D -m 0644 "$root/patch/preinstalled-packages-platform-dolby.xml" \
    "$images/system_ext/etc/sysconfig/preinstalled-packages-platform-dolby.xml"
install -D -m 0644 "$root/patch/lunarisdolby-hiddenapi.xml" \
    "$images/system_ext/etc/sysconfig/lunarisdolby-hiddenapi.xml"
patch "LunarisDolby installed"
