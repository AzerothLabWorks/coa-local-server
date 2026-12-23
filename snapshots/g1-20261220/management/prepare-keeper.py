#!/usr/bin/env python3
"""Bind the preserved keeper template into a new file; never install or start it."""
import argparse
import ast
import os
from pathlib import Path
import re


def render(template, owner, uid, distro):
    if not re.fullmatch(r"[a-z_][a-z0-9_-]*", owner):
        raise ValueError("Use a simple Linux owner name; other layouts need separate review")
    if isinstance(uid, bool) or not isinstance(uid, int) or not 0 < uid < 4294967295:
        raise ValueError("Use the non-root owner's numeric UID")
    if not re.fullmatch(r"[A-Za-z0-9_.-]+", distro):
        raise ValueError("Use a simple WSL distribution name; names with spaces need separate review")
    bindings = {
        "__G1_OWNER_HOME__": "/home/" + owner,
        "__G1_OWNER_NAME__": owner,
        "__G1_OWNER_UID__": str(uid),
        "__G1_DISTRO__": distro,
    }
    for token, value in bindings.items():
        if token not in template:
            raise ValueError("Incomplete keeper template: " + token)
        template = template.replace(token, value)
    if "__G1_" in template:
        raise ValueError("Unknown keeper template token")
    ast.parse(template)
    return template


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--owner", required=True)
    parser.add_argument("--uid", type=int, required=True)
    parser.add_argument("--distro", required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    source = Path(__file__).with_name("coa-g1-wsl-keepalive.py.in")
    content = render(source.read_text(), args.owner, args.uid, args.distro)
    descriptor = os.open(args.output, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o700)
    with os.fdopen(descriptor, "w") as stream:
        stream.write(content)
        stream.flush()
        os.fsync(stream.fileno())
    print("Prepared a new keeper file. Nothing was installed or started.")


if __name__ == "__main__":
    main()
