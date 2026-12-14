#!/usr/bin/env python3
"""효과음 파일을 묶음 하나로 만든다: assets/sfx/**/*.wav|ogg → assets/sfxpak/sfx.pak

앱은 이 묶음만 싣는다(pubspec.yaml). 웹 빌드는 에셋을 주소가 있는 파일로 올리기 때문에,
원본을 그대로 실으면 누구나 내려받을 수 있다. 묶음은 내용을 섞어 두어 주소를 열어도 재생되는 파일이 아니다.
(암호화가 아니다. 앱 코드를 읽으면 풀 수 있다. 막는 것은 링크로 내려받기다.)

소리 파일을 넣거나 바꾸면 다시 돌린다:
    python3 tools/sfxpack.py

형식 (읽는 쪽: lib/game/sfx.dart 의 SfxPak):
    "RSFX" + 버전 1바이트(1) + 섞은 본문
    본문 = 색인 길이(u32 LE) + 색인(JSON: [[경로, 위치, 길이], ...]) + 파일 내용들
    섞기 = xorshift32 열(씨앗 SEED)과 바이트 단위 XOR
"""
import json
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "assets", "sfx")
OUT = os.path.join(ROOT, "assets", "sfxpak", "sfx.pak")
SEED = 0x52554E45  # "RUNE"


def scramble(body: bytes) -> bytes:
    out = bytearray(len(body))
    x = SEED
    for i, b in enumerate(body):
        x ^= (x << 13) & 0xFFFFFFFF
        x ^= x >> 17
        x ^= (x << 5) & 0xFFFFFFFF
        out[i] = b ^ (x & 0xFF)
    return bytes(out)


def main() -> int:
    files = []
    for d, _, names in os.walk(SRC):
        for n in names:
            if n.endswith((".wav", ".ogg")):
                full = os.path.join(d, n)
                files.append((os.path.relpath(full, ROOT).replace(os.sep, "/"), full))
    files.sort()
    index, blobs, pos = [], [], 0
    for key, full in files:
        data = open(full, "rb").read()
        index.append([key, pos, len(data)])
        blobs.append(data)
        pos += len(data)
    head = json.dumps(index, separators=(",", ":")).encode("utf-8")
    body = struct.pack("<I", len(head)) + head + b"".join(blobs)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "wb") as f:
        f.write(b"RSFX\x01" + scramble(body))
    print(f"{len(files)} files, {pos} bytes -> {os.path.relpath(OUT, ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
