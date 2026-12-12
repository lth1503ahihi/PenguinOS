#!/usr/bin/env python3
import re
import shutil
import subprocess
import sys
from pathlib import Path


def main(work_dir: Path, patch_file: Path, hook_file: Path) -> None:
    jar_dir = work_dir / "jar_temp" / "miui-services.jar.out"
    roots = list(jar_dir.glob("*.out/smali"))
    if not roots:
        raise SystemExit("No disassembled miui-services smali roots found")

    sections = re.split(r"(?=^--- a/)", patch_file.read_text(), flags=re.MULTILINE)
    sections = [section for section in sections if section.startswith("--- a/")]
    applied = 0
    for section in sections:
        rel = section.splitlines()[0][len("--- a/"):]
        matches = [root for root in roots if (root / rel).is_file()]
        if len(matches) != 1:
            raise SystemExit(f"Expected one target for {rel}, found {len(matches)}")
        result = subprocess.run(
            ["patch", "-p1", "--forward", "--batch"],
            cwd=matches[0],
            input=section,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        if result.returncode:
            raise SystemExit(f"Failed to patch {rel}:\n{result.stdout}")
        applied += 1

    hook_targets = [root for root in roots if (root / "com/miui/server/greeze/PolicyManagerConfig.smali").is_file()]
    if len(hook_targets) != 1:
        raise SystemExit("Could not locate classes.dex containing greeze policy classes")
    hook_dst = hook_targets[0] / "com/miui/server/notiffix/CnNotifFixHook.smali"
    hook_dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(hook_file, hook_dst)

    if applied != len(sections) or not hook_dst.is_file():
        raise SystemExit("Notification fix patch verification failed")
    print(f"Applied {applied} miui-services notification patch sections")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]))
