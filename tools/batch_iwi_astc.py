#!/usr/bin/env python3
"""Transcode every .IWI texture in every .iwd from BC to ASTC 4x4.

The iPhone GPU cannot use the PC game's BC (DXT) textures, so each .iwd
archive is unpacked, every .iwi inside is rewritten as ASTC by the
iwi_to_astc tool, and the archive is re-zipped into the output folder.
One .iwd at a time (bounded disk). Resumable: an .iwd already present in
the output folder is skipped. A single bad .iwi does not stop the batch;
it is logged and the original texture is kept.

Usage: batch_iwi_astc.py <steam_main_dir> <out_main_dir> <iwi_to_astc_tool>
"""
import os
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile


def log(msg):
    print(f"{time.strftime('%H:%M:%S')} {msg}", flush=True)


def main():
    if len(sys.argv) != 4:
        print(__doc__)
        return 2
    src_dir, out_dir, tool = sys.argv[1], sys.argv[2], sys.argv[3]
    if not os.path.isdir(src_dir):
        log(f"main folder not found: {src_dir}")
        return 1
    if not os.path.isfile(tool):
        log(f"iwi_to_astc tool not found: {tool}")
        return 1
    os.makedirs(out_dir, exist_ok=True)
    iwd_files = sorted(
        f for f in os.listdir(src_dir) if f.lower().endswith(".iwd"))
    log(f"found {len(iwd_files)} .iwd files in {src_dir}")
    total_ok = total_fail = 0
    for i, name in enumerate(iwd_files):
        out_iwd = os.path.join(out_dir, name)
        if os.path.exists(out_iwd):
            log(f"[{i + 1}/{len(iwd_files)}] {name}: already done, skipping")
            continue
        with tempfile.TemporaryDirectory(prefix="iwd-") as work:
            try:
                with zipfile.ZipFile(os.path.join(src_dir, name)) as z:
                    z.extractall(work)
            except zipfile.BadZipFile:
                log(f"[{i + 1}/{len(iwd_files)}] {name}: FAILED to unzip .iwd")
                continue
            iwi_files = []
            for root, _dirs, files in os.walk(work):
                for fn in files:
                    if fn.lower().endswith(".iwi"):
                        iwi_files.append(os.path.join(root, fn))
            log(f"[{i + 1}/{len(iwd_files)}] {name}: {len(iwi_files)} .iwi files")
            ok = fail = 0
            for iwi in iwi_files:
                tmp_out = iwi + ".astc"
                r = subprocess.run([tool, iwi, tmp_out],
                                   capture_output=True, text=True)
                if r.returncode == 0 and os.path.exists(tmp_out):
                    os.replace(tmp_out, iwi)
                    ok += 1
                else:
                    if os.path.exists(tmp_out):
                        os.remove(tmp_out)
                    fail += 1
                    log(f"  FAIL {os.path.relpath(iwi, work)}: "
                        f"{r.stderr.strip()[:120]}")
            total_ok += ok
            total_fail += fail
            tmp_iwd = out_iwd + ".tmp"
            with zipfile.ZipFile(tmp_iwd, "w", zipfile.ZIP_DEFLATED,
                                 compresslevel=6) as z:
                for root, _dirs, files in os.walk(work):
                    for fn in files:
                        full = os.path.join(root, fn)
                        z.write(full, os.path.relpath(full, work))
            os.replace(tmp_iwd, out_iwd)
            log(f"[{i + 1}/{len(iwd_files)}] {name}: done ok={ok} fail={fail} "
                f"-> {out_iwd} ({os.path.getsize(out_iwd)} B)")
    log(f"ALL DONE: {len(iwd_files)} .iwd, .iwi transcoded "
        f"ok={total_ok} fail={total_fail}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
