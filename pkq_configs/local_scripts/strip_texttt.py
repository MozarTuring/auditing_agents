"""Replace every \\texttt{X} in a .tex file by X (brace-balanced), writing the result to another file.

Usage: python3 strip_texttt.py <in.tex> <out.tex>
"""
import sys

TOKEN = "\\texttt{"


def strip(s):
    out = []
    i = 0
    while True:
        j = s.find(TOKEN, i)
        if j < 0:
            out.append(s[i:])
            return "".join(out)
        out.append(s[i:j])
        k = j + len(TOKEN)
        depth = 1
        m = k
        while depth:
            c = s[m]
            if c == "\\":
                m += 2
                continue
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
            m += 1
        out.append(strip(s[k:m - 1]))
        i = m


src, dst = sys.argv[1], sys.argv[2]
with open(src) as f:
    text = f.read()
with open(dst, "w") as f:
    f.write(strip(text))
