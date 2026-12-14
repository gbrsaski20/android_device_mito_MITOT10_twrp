# android_device_mito_MITOT10_twrp

> ## ⚠️ UNTESTED WORK IN PROGRESS
>
> This tree has never been built into a recovery image, let alone booted.
> The recovery that currently works on this device is a **prebuilt TWRP
> 3.1.1 binary**, not a product of this repository.

TWRP source-build device tree for the **Mito T10** (MediaTek MT6582, 8"
1280x800, non-Treble).

## Why this exists

The working TWRP 3.1.1 on this device has no brotli support. That means any
ROM shipped as `system.new.dat.br` fails with `E1001` / **ERROR 7** during
`block_image_update`. TWRP 3.3+ added brotli.

Building from source instead of transplanting a recovery from another device
also avoids the failure mode that killed an earlier attempt: a recovery
ported by splicing a donor ramdisk into this device's kernel booted to a
black screen because the load addresses and init imports did not match.

## What is verified

| Item | Value | Source |
|---|---|---|
| `mmcblk0pN` mapping | p5=system p6=cache p7=data p8=fat | live device, TWRP mount test |
| boot / recovery size | 6 MiB each | `MT6582_Android_scatter.txt`, `/proc/dumchar_info` |
| kernel load address | `0x10008000` | stock `boot.img` header |
| ramdisk load address | `0x11000000` | stock `boot.img` header |
| tags address | `0x10000100` | stock `boot.img` header |
| MTK header magic | `88 16 88 58` | stock `boot.img` |
| misc partition exists | `0x2f80000`, 512 KiB | stock scatter |
| `BOARD_HAS_NO_MISC_PARTITION` | **false** | because misc exists |

## What is NOT verified

- Every `TW_*` display/brightness/temperature sysfs path. These were copied
  from the prebuilt TWRP for this device and have not been re-checked.
- `TW_THEME := landscape_mdpi` for a 1280x800 panel.
- Whether TWRP 3.4 (the `twrp-9.0` tree) builds cleanly against a 3.10
  MT6582 kernel. Older TWRP branches assume newer libc/bionic behaviour.

## Trap avoided (from a peer device)

The LG Magna (MT6582, LOS 16.0) TWRP tree sets
`BOARD_HAS_NO_MISC_PARTITION := true`. **Mito T10 does have a misc
partition**, so copying that line would break misc handling. It is `false`
here deliberately.

Likewise the LG tree's load addresses (`kaddr 0x80008000`,
`raddr 0x84000000`) are wrong for this device — Mito's LK loads at
`0x10008000` / `0x11000000`.

## Using it

```bash
# Place an XZ-compressed zImage here first (must fit 6 MiB with the ramdisk)
cp /path/to/zImage device/mito/MITOT10_twrp/prebuilt/kernel

. build/envsetup.sh
lunch twrp_MITOT10-eng
mka recoveryimage
```

`prebuilt/kernel` is gitignored on purpose — never commit a kernel binary it
did not build.

### Size budget

| Component | Approx |
|---|---|
| XZ `zImage` | 3.4 MiB |
| TWRP ramdisk (gzip) | ~2.6 MiB |
| MTK headers | 1 KiB |
| **total** | **~6.0 MiB of 6.0 MiB** |

There is essentially no headroom. If the image overflows, drop
`TW_INCLUDE_CRYPTO` or the SuperSU exclusion assets first.

## Credits

Structure follows `xcore995/android_device_lg_my90ds` branch `twrp-9.0`
(LG Magna, MT6582) with all device-specific values replaced.
