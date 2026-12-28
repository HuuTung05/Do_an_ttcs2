#!/usr/bin/env python3
"""So sánh hai mô hình PRESENT-80 độc lập (Python và C) trên N vector ngẫu nhiên.

Chạy:
    gcc -O2 -Wall -o present_ref present_ref.c
    python compare.py                  # 10000 vector, seed 1
    python compare.py -n 100000 --seed 42
"""
import argparse
import random
import subprocess
import sys

from present_ref import MASK64, MASK80, OFFICIAL, present80_encrypt


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("-n", type=int, default=10000)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--exe", default="./present_ref")
    args = ap.parse_args()

    random.seed(args.seed)
    # 4 vector chuẩn + các trường hợp biên + vector ngẫu nhiên
    vectors = [(p, k) for p, k, _ in OFFICIAL]
    vectors += [(1, 0), (1 << 63, 0), (0, 1), (0, 1 << 79),
                (0xAAAAAAAAAAAAAAAA, 0x5555555555555555AAAA),
                (0x0123456789ABCDEF, 0x0123456789ABCDEF0123)]
    vectors += [(random.getrandbits(64), random.getrandbits(80))
                for _ in range(args.n)]

    stdin_text = "".join(f"{p & MASK64:016X} {k & MASK80:020X}\n" for p, k in vectors)
    res = subprocess.run([args.exe], input=stdin_text, capture_output=True, text=True)
    if res.returncode != 0:
        sys.exit(f"Chạy {args.exe} thất bại: {res.stderr}")

    c_out = res.stdout.split()
    if len(c_out) != len(vectors):
        sys.exit(f"Số dòng không khớp: C trả {len(c_out)}, cần {len(vectors)}")

    errors = 0
    for (p, k), c_ct in zip(vectors, c_out):
        py_ct = present80_encrypt(p, k)
        if int(c_ct, 16) != py_ct:
            errors += 1
            if errors <= 5:
                print(f"LỆCH pt={p:016X} key={k:020X} py={py_ct:016X} c={c_ct}")

    print(f"Đã so sánh {len(vectors)} vector: {errors} lệch")
    sys.exit(1 if errors else 0)


if __name__ == "__main__":
    main()