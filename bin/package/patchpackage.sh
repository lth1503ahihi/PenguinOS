work_dir=$(pwd)
source $work_dir/functions.sh

mods "Add Package..."
target_dir="$work_dir/bin/package/"

run_step() {
    bash "$1" || { error "Add Package failed: $1"; exit 1; }
}

run_step $target_dir/COREPATCH/update.sh
run_step $target_dir/DISABLE_AVB/DISABLEavb.sh
run_step $target_dir/KouseiPatcher/update.sh
run_step $target_dir/NOTIFICATION_FIX/notificationFIX.sh
run_step $target_dir/LUNARIS_DOLBY/A17/install.sh
run_step $target_dir/RefreshRate/1hz.sh
mods "Add Package Done"
