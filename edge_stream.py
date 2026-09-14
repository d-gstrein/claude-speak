#!/usr/bin/env python3
"""Liest Text von stdin, streamt MP3 von Edge-TTS nach stdout.
Exit 3, wenn vor dem ersten Audio-Byte ein Fehler auftritt (z. B. kein Netz) → Aufrufer kann auf Piper zurückfallen."""
import asyncio, sys, argparse
import edge_tts

p = argparse.ArgumentParser()
p.add_argument("--voice", default="de-DE-KatjaNeural")
p.add_argument("--rate", default="+0%")
p.add_argument("--volume", default="+0%")
p.add_argument("--pitch", default="+0Hz")
a = p.parse_args()

text = sys.stdin.read().strip()
if not text:
    sys.exit(0)

async def main():
    out = sys.stdout.buffer
    got_audio = False
    try:
        comm = edge_tts.Communicate(text, a.voice, rate=a.rate, volume=a.volume, pitch=a.pitch)
        async for chunk in comm.stream():
            if chunk["type"] == "audio":
                out.write(chunk["data"])
                out.flush()
                got_audio = True
    except Exception as e:
        print(f"edge-tts: {e}", file=sys.stderr)
        sys.exit(3 if not got_audio else 1)

asyncio.run(main())
