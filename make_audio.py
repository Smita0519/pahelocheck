import asyncio, re
from pathlib import Path
import edge_tts

VOICE = "ne-NP-HemkalaNeural"   # for a male voice use ne-NP-SagarNeural
text = Path("docs/nepali_text.md").read_text(encoding="utf-8")
out = Path("docs/audio")
out.mkdir(parents=True, exist_ok=True)

async def main():
    for key in ["GREEN", "YELLOW", "RED", "RETAKE"]:
        line = re.search(rf"^{key}:\s*(.+)$", text, re.M).group(1)
        await edge_tts.Communicate(line, VOICE, rate="-10%").save(str(out / f"{key.lower()}.mp3"))
        print("made", key.lower() + ".mp3")

asyncio.run(main())