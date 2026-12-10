#!/usr/bin/env python3
import sys
import os
import struct
import base64

EMBEDDED_HOOK_B64 = (
    "/Xu8qf0DAJHgBwGp4g8CqeQXA6mgBwC0gQcAtAIAQDmCAAA3AwQAkUL8QdMDAAAUAwhA+QIEQPmCBgC0"
    "YwYAtAoHABBLAUA5CwYANEwFQDlNCQCRrgELi18AC+vjBABURAALywUAgNIGAIDSZ2hlOKgBBosJAUA5"
    "/wAJa8EAAFSlBACRxgQAkd8AC+vgAABU9///F6UABsulBACRvwAE60n+/1QVAAAUJABAOeQAADc/fACp"
    "PwgA+YR5H1MkAAA5JAQAkQMAABQkCED5LAQA+cQBALQFAIDSvwAM66AAAFTGaWU4hmglOKUEAJH7//8X"
    "n2gsOAUAABRrAQwLawkAEUoBC4vQ//8X5BdDqeIPQqngB0Gp/XvEqD8jA9UAAAAUEQV2ZXJpZmllZGJv"
    "b3RzdGF0ZWdyZWVuEwZ2Ym1ldGEuZGV2aWNlX3N0YXRlbG9ja2VkCQZsb2Nrc3RhdGVsb2NrZWQKCXZl"
    "cml0eW1vZGVlbmZvcmNpbmcMAWZsYXNoLmxvY2tlZDEMAXdhcnJhbnR5X2JpdDASAW9lbV91bmxvY2tf"
    "YWxsb3dlZDAAAFBFTkdVSU5fRkFLRUxPQ0s="
)

HOOK_RETURN_BRANCH_OFFSET = 0x11C
FAKELOCK_PAYLOAD_SIGNATURE = b"PENGUIN_FAKELOCK"

def encode_arm64_branch(src_addr, dst_addr):
    diff = dst_addr - src_addr
    if diff % 4 != 0:
        raise ValueError(f"Offset not 4-byte aligned: {diff}")
    imm26 = (diff >> 2) & 0x03FFFFFF
    return 0x14000000 | imm26

def patch_init(init_path, output_path=None, force=False):
    init_path = os.path.abspath(init_path)
    if not os.path.isfile(init_path):
        print(f"[ERROR] File not found: {init_path}")
        return False

    if not output_path:
        out_dir = os.path.join(os.path.dirname(init_path), "patched_fakelock")
        os.makedirs(out_dir, exist_ok=True)
        output_path = os.path.join(out_dir, "init")
    else:
        if os.path.isdir(output_path):
            output_path = os.path.join(output_path, "init")
        else:
            os.makedirs(os.path.dirname(os.path.abspath(output_path)), exist_ok=True)

    with open(init_path, "rb") as f:
        data = bytearray(f.read())

    if data[:4] != b"\x7fELF" or data[4] != 2:
        print("[ERROR] Not ELF64!")
        return False

    if FAKELOCK_PAYLOAD_SIGNATURE in data and not force:
        print("[INFO] Already patched!")
        return True

    e_phoff = struct.unpack("<Q", data[32:40])[0]
    e_phentsize = struct.unpack("<H", data[54:56])[0]
    e_phnum = struct.unpack("<H", data[56:58])[0]

    exec_seg = None
    next_seg_offset = len(data)
    max_vaddr = 0

    for i in range(e_phnum):
        ph_raw = data[e_phoff + i * e_phentsize : e_phoff + (i + 1) * e_phentsize]
        p_type, p_flags, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_align = struct.unpack("<IIQQQQQQ", ph_raw)
        end_v = p_vaddr + p_memsz
        if end_v > max_vaddr:
            max_vaddr = end_v
        if p_type == 1 and (p_flags & 1):
            exec_seg = (p_offset, p_filesz, p_vaddr)
        elif p_type == 1 and exec_seg and p_offset > exec_seg[0]:
            if p_offset < next_seg_offset:
                next_seg_offset = p_offset

    if not exec_seg:
        print("[ERROR] No RX PT_LOAD segment!")
        return False

    exec_start, exec_len, exec_vaddr = exec_seg
    exec_end = exec_start + exec_len
    cave_offset = (exec_end + 0xF) & ~0xF
    available_cave_space = next_seg_offset - cave_offset
    cave_vaddr = exec_vaddr + (cave_offset - exec_start)

    hook_bin = bytearray(base64.b64decode(EMBEDDED_HOOK_B64))
    payload_len = len(hook_bin)

    if payload_len > available_cave_space:
        new_vaddr = (max_vaddr + 0xFFFF) & ~0xFFFF
        new_offset = (len(data) + 0xFFF) & ~0xFFF
        if len(data) < new_offset + 0x1000:
            data.extend(b"\x00" * (new_offset + 0x1000 - len(data)))

        target_ph_idx = None
        note_count = 0
        for i in range(e_phnum):
            ph_raw = data[e_phoff + i * e_phentsize : e_phoff + (i + 1) * e_phentsize]
            p_t, = struct.unpack("<I", ph_raw[:4])
            if p_t == 4:
                note_count += 1
                if note_count > 1:
                    target_ph_idx = i
                    break
        if target_ph_idx is None:
            for i in range(e_phnum):
                ph_raw = data[e_phoff + i * e_phentsize : e_phoff + (i + 1) * e_phentsize]
                p_t, = struct.unpack("<I", ph_raw[:4])
                if p_t == 0x6474E551:
                    target_ph_idx = i
                    break
        if target_ph_idx is None:
            print("[ERROR] No spare PHDR!")
            return False

        new_ph = struct.pack("<IIQQQQQQ", 1, 5, new_offset, new_vaddr, new_vaddr, 0x1000, 0x1000, 0x1000)
        data[e_phoff + target_ph_idx * e_phentsize : e_phoff + (target_ph_idx + 1) * e_phentsize] = new_ph
        cave_offset = new_offset
        cave_vaddr = new_vaddr

    markers = [b"Received sys.powerctl", b"sys.powerctl", b"ro.boot.verifiedbootstate"]
    marker_pos = -1
    for m in markers:
        pos = data.find(m)
        if pos != -1:
            marker_pos = data.rfind(b"\x00", 0, pos) + 1
            break
    if marker_pos == -1:
        print("[ERROR] Marker not found!")
        return False

    marker_page = marker_pos & ~0xFFF
    marker_off = marker_pos & 0xFFF
    ref_offset = None
    for off in range(exec_start, exec_end, 4):
        word = struct.unpack("<I", data[off:off+4])[0]
        if (word & 0x9F000000) == 0x90000000:
            immlo = (word >> 29) & 3
            immhi = (word >> 5) & 0x7FFFF
            imm = (immhi << 2) | immlo
            if imm & 0x100000:
                imm -= 0x200000
            pc_page = off & ~0xFFF
            if pc_page + (imm << 12) == marker_page:
                next_word = struct.unpack("<I", data[off+4:off+8])[0]
                if (next_word & 0xFFC00000) == 0x91000000:
                    if ((next_word >> 10) & 0xFFF) == marker_off:
                        ref_offset = off
                        break
    if not ref_offset:
        print("[ERROR] ADRP+ADD ref not found!")
        return False

    func_entry_offset = None
    for off in range(ref_offset, max(exec_start, ref_offset - 3000), -4):
        word = struct.unpack("<I", data[off:off+4])[0]
        if word == 0xD503233F:
            func_entry_offset = off
            break
        if (word & 0xFC000000) == 0x14000000:
            imm26 = word & 0x03FFFFFF
            if imm26 & 0x02000000:
                imm26 -= 0x04000000
            if off + (imm26 << 2) == cave_vaddr:
                func_entry_offset = off
                break
    if not func_entry_offset:
        print("[ERROR] HandlePropertySet entry not found!")
        return False

    func_entry_vaddr = exec_vaddr + (func_entry_offset - exec_start)
    struct.pack_into("<I", data, func_entry_offset, encode_arm64_branch(func_entry_vaddr, cave_vaddr))
    struct.pack_into("<I", hook_bin, HOOK_RETURN_BRANCH_OFFSET, encode_arm64_branch(cave_vaddr + HOOK_RETURN_BRANCH_OFFSET, func_entry_vaddr + 4))
    data[cave_offset : cave_offset + len(hook_bin)] = hook_bin

    with open(output_path, "wb") as f:
        f.write(data)
    print(f"[SUCCESS] Patched FakeLock -> {output_path}")
    return True

if __name__ == "__main__":
    patch_init(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None, "--force" in sys.argv)
