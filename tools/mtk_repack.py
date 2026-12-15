#!/usr/bin/env python3
"""Make a stock-format MT6582 recovery image out of a plain Android boot image.

The MediaTek LK on this device expects a 512-byte header (magic 0x58881688, size,
32-byte name, 0xFF fill) in front of both the kernel ("KERNEL") and the ramdisk
("ROOTFS") inside the Android boot image. The prebuilt kernel already carries its
header; the AOSP build produces a ramdisk without one. This tool adds it and
rewrites the boot image (v0 header, same fields, new sizes and sha1 id).

The ramdisk header name is RECOVERY with 0x00 fill by default: that is what the
working prebuilt TWRP 3.1.1 for this device uses (the stock boot.img uses ROOTFS with
0xFF fill; pass --name ROOTFS --fill ff to reproduce that one byte for byte).

usage: mtk_repack.py IN.img OUT.img [--limit BYTES] [--name RECOVERY] [--fill 00]
"""
import hashlib
import struct
import sys

MTK_MAGIC = 0x58881688
HDR_FMT = '<8s10I16s512s32s1024s'
HDR_SIZE = struct.calcsize(HDR_FMT)


def pad(data, page):
    return data + b'\0' * (-len(data) % page)


def mtk_wrap(payload, name, fill=b'\0'):
    hdr = struct.pack('<II', MTK_MAGIC, len(payload)) + name.encode().ljust(32, b'\0')
    return hdr.ljust(512, fill) + payload


def has_mtk(blob):
    return len(blob) >= 4 and struct.unpack('<I', blob[:4])[0] == MTK_MAGIC


def main():
    args = sys.argv[1:]
    opts = {'--limit': None, '--name': 'RECOVERY', '--fill': '00'}
    for k in opts:
        if k in args:
            i = args.index(k)
            opts[k] = args[i + 1]
            del args[i:i + 2]
    limit = int(opts['--limit']) if opts['--limit'] else None
    fill = bytes([int(opts['--fill'], 16)])
    src, dst = args
    d = open(src, 'rb').read()
    (magic, ksz, kaddr, rsz, raddr, ssz, saddr, taddr, page, hver, osver,
     name, cmdline, _id, extra) = struct.unpack(HDR_FMT, d[:HDR_SIZE])
    if magic != b'ANDROID!':
        sys.exit('not an Android boot image')
    if hver != 0:
        sys.exit('only boot image header v0 is supported (got %d)' % hver)

    koff = page
    roff = koff + len(pad(b'\0' * ksz, page))
    soff = roff + len(pad(b'\0' * rsz, page))
    kernel = d[koff:koff + ksz]
    ramdisk = d[roff:roff + rsz]
    second = d[soff:soff + ssz]

    if not has_mtk(kernel):
        sys.exit('kernel has no MTK KERNEL header; use the stock zImage as prebuilt/kernel')
    if not has_mtk(ramdisk):
        ramdisk = mtk_wrap(ramdisk, opts['--name'], fill)
    if ramdisk[512:514] != b'\x1f\x8b':
        sys.exit('ramdisk is not gzip: the stock 3.4.67 kernel cannot unpack anything else')

    sha = hashlib.sha1()
    for blob in (kernel, ramdisk, second):
        sha.update(blob)
        sha.update(struct.pack('<I', len(blob)))
    img_id = sha.digest().ljust(32, b'\0')

    hdr = struct.pack(HDR_FMT, b'ANDROID!', len(kernel), kaddr, len(ramdisk), raddr,
                      len(second), saddr, taddr, page, hver, osver, name, cmdline,
                      img_id, extra)
    out = pad(hdr, page) + pad(kernel, page) + pad(ramdisk, page)
    if second:
        out += pad(second, page)
    open(dst, 'wb').write(out)

    print('kernel  %9d bytes' % len(kernel))
    print('ramdisk %9d bytes (incl. 512-byte ROOTFS header)' % len(ramdisk))
    print('image   %9d bytes' % len(out))
    if limit:
        free = limit - len(out)
        print('limit   %9d bytes -> %s' % (limit, ('%d bytes free' % free) if free >= 0
                                          else 'OVERSIZE by %d bytes, DO NOT FLASH' % -free))


if __name__ == '__main__':
    main()
