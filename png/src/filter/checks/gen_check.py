#!/usr/bin/env python3
"""Writes filter_check.npk from filter_check.head (fills the zero arrays;
the language has no array-fill syntax at the pin)."""
import os
d = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(d, "filter_check.head")).read()
s = s.replace("@Z64@", ", ".join(["0u8"] * 64)).replace("@Z8@", ", ".join(["0u8"] * 8))
open(os.path.join(d, "filter_check.npk"), "w").write(s)
