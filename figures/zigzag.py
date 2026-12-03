import json
import pathlib

N = 32
MASK = (1 << N) - 1


def sar(x, s):
    if x >> (N - 1):
        x -= 1 << N
    return (x >> s) & MASK


def encode(x):
    return ((x << 1) ^ sar(x, N - 1)) & MASK


def decode(x):
    return ((x >> 1) ^ (-(x & 1))) & MASK


def matrix(f, n):
    cols = [f(1 << j) for j in range(n)]
    return [[(cols[n - 1 - c] >> (n - 1 - r)) & 1 for c in range(n)] for r in range(n)]


out = pathlib.Path(__file__).with_suffix(".json")
out.write_text(json.dumps({"encode": matrix(encode, N), "decode": matrix(decode, N)}))
