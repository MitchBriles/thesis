import json
import pathlib

M32 = (1 << 32) - 1
M64 = (1 << 64) - 1


def temper32(y):
    y ^= y >> 11
    y ^= (y << 7) & 0x9D2C5680
    y ^= (y << 15) & 0xEFC60000
    y ^= y >> 18
    return y & M32


def temper64(y):
    y ^= (y >> 29) & 0x5555555555555555
    y ^= (y << 17) & 0x71D67FFFEDA60000
    y ^= (y << 37) & 0xFFF7EEE000000000
    y ^= y >> 43
    return y & M64


def matrix(f, n):
    cols = [f(1 << j) for j in range(n)]
    return [[(cols[n - 1 - c] >> (n - 1 - r)) & 1 for c in range(n)] for r in range(n)]


out = pathlib.Path(__file__).with_suffix(".json")
out.write_text(json.dumps({"temper": matrix(temper32, 32), "temper64": matrix(temper64, 64)}))
