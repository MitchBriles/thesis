import json
import pathlib


def rotl32(x, s):
    return ((x << s) | (x >> (32 - s))) & 0xFFFFFFFF


def rotr32(x, s):
    return ((x >> s) | (x << (32 - s))) & 0xFFFFFFFF


def mul_by_x(w):
    x = w & 0x7F7F7F7F
    y = w & 0x80808080
    return ((x << 1) ^ ((y >> 7) * 0x1B)) & 0xFFFFFFFF


def mul_by_x2(w):
    x = w & 0x3F3F3F3F
    y = w & 0x80808080
    z = w & 0x40404040
    return ((x << 2) ^ ((y >> 7) * 0x36) ^ ((z >> 6) * 0x1B)) & 0xFFFFFFFF


def mix_columns(x):
    y = mul_by_x(x) ^ rotr32(x, 16)
    return y ^ rotr32(x ^ y, 8)


def aes_inv_mix_columns(x):
    y = mul_by_x2(x)
    return mix_columns(x ^ y ^ rotr32(y, 16))


def orc_b(x):
    out = 0
    for k in range(8):
        if (x >> (8 * k)) & 0xFF:
            out |= 0xFF << (8 * k)
    return out


def sm3_p0(x):
    return x ^ rotl32(x, 9) ^ rotl32(x, 17)


def bgr_to_argb(x):
    return 0xFF000000 | (x & 0x0000FF00) | ((x >> 16) & 0xFF) | ((x & 0xFF) << 16)


def matrix(f, n):
    b = f(0)
    cols = [f(1 << j) ^ b for j in range(n)]
    return [[(cols[n - 1 - c] >> (n - 1 - r)) & 1 for c in range(n)] for r in range(n)]


out = pathlib.Path(__file__).with_suffix(".json")
out.write_text(json.dumps({
    "invmix": matrix(aes_inv_mix_columns, 32),
    "orcb": matrix(orc_b, 64),
    "sm3p0": matrix(sm3_p0, 32),
    "bgr": matrix(bgr_to_argb, 32),
}))
