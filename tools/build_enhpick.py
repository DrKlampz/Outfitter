#!/usr/bin/env python3
"""Builds EnhPick.lua (the best enchant, armor kit, spike or scope per class, spec and slot) from ForeverDB's Data/Enhance.lua.
usage: build_enhpick.py <path to ForeverDB Data/Enhance.lua> <out EnhPick.lua>"""
import re, sys
src = open(sys.argv[1], encoding="utf8").read()
m = re.search(r"local FDB_text = \[=====\[\n(.*?)\n\]=====\]", src, re.S)
body = m.group(1)
body = body.replace("ns.gfEnhInfo", "ns.EnhPickInfo").replace("ns.gfEnh", "ns.EnhPick")
open(sys.argv[2], "w", encoding="utf8", newline="\n").write(body + "\n")
