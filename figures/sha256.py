import json
import pathlib

N = 32
MASK = (1 << N) - 1


def rotr(x, s):
    return ((x >> s) | (x << (N - s))) & MASK


def big_sigma0(x):
    return rotr(x, 2) ^ rotr(x, 13) ^ rotr(x, 22)


def big_sigma1(x):
    return rotr(x, 6) ^ rotr(x, 11) ^ rotr(x, 25)


def small_sigma0(x):
    return rotr(x, 7) ^ rotr(x, 18) ^ (x >> 3)


def small_sigma1(x):
    return rotr(x, 17) ^ rotr(x, 19) ^ (x >> 10)


def matrix(f, n):
    cols = [f(1 << j) for j in range(n)]
    return [[(cols[n - 1 - c] >> (n - 1 - r)) & 1 for c in range(n)] for r in range(n)]


out = pathlib.Path(__file__).with_suffix(".json")
out.write_text(json.dumps({
    "Sigma0": matrix(big_sigma0, N),
    "Sigma1": matrix(big_sigma1, N),
    "sigma0": matrix(small_sigma0, N),
    "sigma1": matrix(small_sigma1, N),
}))
