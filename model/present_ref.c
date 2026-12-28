/*
 * Mo hinh tham chieu PRESENT-80 (C).
 *   - Khoa 80 bit tach thanh hi (16 bit) + lo (64 bit), khong dung so nguyen lon.
 *   - P-layer la BANG 64 phan tu tra san (bang trong bai bao), khong dung cong thuc.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <inttypes.h>

static const uint8_t SBOX[16] = {
    0xC, 0x5, 0x6, 0xB, 0x9, 0x0, 0xA, 0xD,
    0x3, 0xE, 0xF, 0x8, 0x4, 0x7, 0x1, 0x2
};

/* Bang hoan vi P: bit i cua dau vao di toi vi tri P_TABLE[i] */
static const uint8_t P_TABLE[64] = {
     0, 16, 32, 48,  1, 17, 33, 49,  2, 18, 34, 50,  3, 19, 35, 51,
     4, 20, 36, 52,  5, 21, 37, 53,  6, 22, 38, 54,  7, 23, 39, 55,
     8, 24, 40, 56,  9, 25, 41, 57, 10, 26, 42, 58, 11, 27, 43, 59,
    12, 28, 44, 60, 13, 29, 45, 61, 14, 30, 46, 62, 15, 31, 47, 63
};

static uint64_t sbox_layer(uint64_t x)
{
    uint64_t out = 0;
    for (int i = 0; i < 16; i++)
        out |= (uint64_t)SBOX[(x >> (4 * i)) & 0xF] << (4 * i);
    return out;
}

static uint64_t p_layer(uint64_t x)
{
    uint64_t out = 0;
    for (int i = 0; i < 64; i++)
        if ((x >> i) & 1)
            out |= (uint64_t)1 << P_TABLE[i];
    return out;
}

/* Khoa 80 bit: V = hi * 2^64 + lo, hi chi dung 16 bit thap */
static uint64_t present80_encrypt(uint64_t pt, uint16_t hi, uint64_t lo)
{
    uint64_t state = pt;

    for (unsigned rnd = 1; rnd <= 31; rnd++) {
        /* K_i = 64 bit cao cua V = V[79:16] */
        uint64_t round_key = ((uint64_t)hi << 48) | (lo >> 16);
        state ^= round_key;
        state = p_layer(sbox_layer(state));

        /* Xoay trai 61 bit == xoay phai 19 bit tren 80 bit */
        uint64_t new_lo = (lo >> 19) | ((uint64_t)hi << 45) | ((lo & 0x7) << 61);
        uint16_t new_hi = (uint16_t)((lo >> 3) & 0xFFFF);
        lo = new_lo;
        hi = new_hi;

        /* S-box tren 4 bit cao nhat V[79:76] */
        hi = (uint16_t)((hi & 0x0FFF) | ((uint16_t)SBOX[hi >> 12] << 12));

        /* XOR so vong vao V[19:15] */
        lo ^= (uint64_t)rnd << 15;
    }
    /* K_32 */
    return state ^ (((uint64_t)hi << 48) | (lo >> 16));
}

static int parse_hex(const char *s, size_t ndigits, uint64_t *out)
{
    uint64_t v = 0;
    for (size_t i = 0; i < ndigits; i++) {
        char c = s[i];
        int d;
        if (c >= '0' && c <= '9')      d = c - '0';
        else if (c >= 'a' && c <= 'f') d = c - 'a' + 10;
        else if (c >= 'A' && c <= 'F') d = c - 'A' + 10;
        else return -1;
        v = (v << 4) | (uint64_t)d;
    }
    *out = v;
    return 0;
}

static int selftest(void)
{
    struct { uint64_t pt; uint16_t hi; uint64_t lo; uint64_t ct; } t[4] = {
        { 0x0000000000000000ULL, 0x0000, 0x0000000000000000ULL, 0x5579C1387B228445ULL },
        { 0x0000000000000000ULL, 0xFFFF, 0xFFFFFFFFFFFFFFFFULL, 0xE72C46C0F5945049ULL },
        { 0xFFFFFFFFFFFFFFFFULL, 0x0000, 0x0000000000000000ULL, 0xA112FFC72F68417BULL },
        { 0xFFFFFFFFFFFFFFFFULL, 0xFFFF, 0xFFFFFFFFFFFFFFFFULL, 0x3333DCD3213210D2ULL },
    };
    int ok = 1;
    for (int i = 0; i < 4; i++) {
        uint64_t got = present80_encrypt(t[i].pt, t[i].hi, t[i].lo);
        int good = (got == t[i].ct);
        ok &= good;
        printf("%s  pt=%016" PRIX64 " key=%04X%016" PRIX64 " ct=%016" PRIX64 "\n",
               good ? "PASS" : "FAIL", t[i].pt, t[i].hi, t[i].lo, got);
    }
    return ok ? 0 : 1;
}

int main(int argc, char **argv)
{
    if (argc > 1 && strcmp(argv[1], "--selftest") == 0)
        return selftest();

    char line[256];
    while (fgets(line, sizeof line, stdin)) {
        char pt_s[17], key_s[21];
        if (sscanf(line, "%16s %20s", pt_s, key_s) != 2)
            continue;
        if (strlen(pt_s) != 16 || strlen(key_s) != 20) {
            fprintf(stderr, "Sai do dai: %s", line);
            return 2;
        }
        uint64_t pt, hi, lo;
        if (parse_hex(pt_s, 16, &pt) || parse_hex(key_s, 4, &hi) ||
            parse_hex(key_s + 4, 16, &lo)) {
            fprintf(stderr, "Ky tu hex khong hop le: %s", line);
            return 2;
        }
        printf("%016" PRIX64 "\n", present80_encrypt(pt, (uint16_t)hi, lo));
    }
    return 0;
}