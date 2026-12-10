work_dir=$(pwd)
source $work_dir/functions.sh
rom_os=$(cat $work_dir/bin/ddevice/rom_os.txt)
androidVER=$(cat $work_dir/bin/ddevice/androidver.txt)
MAIN_FOLDER="$work_dir/build/baserom/images"

isOriginGallery=$(find "$MAIN_FOLDER" -type d \( -name "MIUIGallery" -o -name "Gallery_T_CN" -o -name "MIUIGalleryT" -o -name "MiuiGallery" -o -name "MIUIGalleryGlobalT" -name "MIUIGallery" -o -name "MIUIGalleryGlobal" \))
rm -rf $isOriginGallery
# Keep stock install dir when present, else fall back to product/app/Gallery
gallery_dir=$(echo "$isOriginGallery" | head -n1)
[[ -z "$gallery_dir" ]] && gallery_dir=$work_dir/build/baserom/images/product/app/Gallery
mkdir -p "$gallery_dir"
cp -rf $work_dir/bin/modfile/OS4/gallery/MIUIGallery/* "$gallery_dir"
cp -rf $work_dir/bin/modfile/OS4/gallery/permissions/privapp_whitelist_com.miui.gallery.xml $work_dir/build/baserom/images/product/etc/permissions/
mods "Added MIUIGallery Done!"
