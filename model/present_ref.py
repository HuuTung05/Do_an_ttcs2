#!/usr/bin/env python3
"""Mô hình tham chiếu PRESENT-80 (Python).

P-layer tính bằng CÔNG THỨC P(i) = 16*i mod 63.

"""
import argparse
import random

SBOX = [0xC, 0x5, 0x6, 0xB, 0x9, 0x0, 0xA, 0xD,
        0x3, 0xE, 0xF, 0x8, 0x4, 0x7, 0x1, 0x2]

MASK64 = (1 << 64) - 1
MASK80 = (1 << 80) - 1


def sbox_layer(x):
    out = 0
    for i in range(16):
        out |= SBOX[(x >> (4 * i)) & 0xF] << (4 * i)
    return out


def p_layer(x):
    out = 0
    for i in range(64):
        dst = 63 if i == 63 else (16 * i) % 63
        out |= ((x >> i) & 1) << dst
    return out


def present80_encrypt(pt, key):
    state, k = pt & MASK64, key & MASK80
    for rnd in range(1, 32):
        state ^= k >> 16                                   # K_i = 64 bit cao
        state = p_layer(sbox_layer(state))
        k = ((k << 61) | (k >> 19)) & MASK80               # xoay trái 61
        k = (SBOX[k >> 76] << 76) | (k & ((1 << 76) - 1))  # S-box 4 bit cao
        k ^= rnd << 15                                     # XOR số vòng vào [19:15]
    return state ^ (k >> 16)                               # K_32


# 4 vector chuẩn (CHES 2007) 
OFFICIAL = [
    (0x0000000000000000, 0x00000000000000000000, 0x5579C1387B228445),
    (0x0000000000000000, MASK80,                 0xE72C46C0F5945049),
    (MASK64,             0x00000000000000000000, 0xA112FFC72F68417B),
    (MASK64,             MASK80,                 0x3333DCD3213210D2),
]


def selftest():
    ok = True
    for pt, key, exp in OFFICIAL:
        got = present80_encrypt(pt, key)
        good = got == exp
        ok &= good
        print(f"{'PASS' if good else 'FAIL'}  pt={pt:016X} key={key:020X} ct={got:016X}")
    return ok


def gen_vectors(n, seed):
    random.seed(seed)
    with open("pt.mem", "w") as f_pt, open("key.mem", "w") as f_key, \
         open("ct.mem", "w") as f_ct:
        for _ in range(n):
            pt, key = random.getrandbits(64), random.getrandbits(80)
            f_pt.write(f"{pt:016X}\n")
            f_key.write(f"{key:020X}\n")
            f_ct.write(f"{present80_encrypt(pt, key):016X}\n")
    print(f"Đã ghi {n} vector vào pt.mem, key.mem, ct.mem (seed={seed})")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--gen", type=int, metavar="N", help="sinh N vector ngẫu nhiên")
    ap.add_argument("--seed", type=int, default=1)
    args = ap.parse_args()
    if args.gen:
        gen_vectors(args.gen, args.seed)
    else:
        raise SystemExit(0 if selftest() else 1)