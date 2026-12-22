"""Run tools/dubbing_script.gd first. Only the provisional IA tree is written."""
import csv
import json
import sys
import wave
from pathlib import Path

import numpy as np
from piper_tts import PiperVoice, SynthesisConfig

root = Path(__file__).resolve().parents[1]
folder = root / "assets/doblatge/ca"
models = root / "tmp/dub"
lines = json.loads((root / "tmp/guio.json").read_text(encoding="utf-8"))
profiles = {
    "daniel": ("pau", .92, 1.01), "kenji": ("pau", 1.05, .96),
    "gabriel": ("pau", 1, 1.06), "elena": ("ona", 1, 1),
    "amara": ("ona", .94, 1.04), "maya": ("ona", 1.055, .96),
    "terra": ("ona", .975, .95), "emissari": ("pau", .84, 1.10),
}
folder.mkdir(parents=True, exist_ok=True)
for actor in profiles:
    directory = folder / "actors" / actor
    directory.mkdir(parents=True, exist_ok=True)
    with (directory / "guio.tsv").open("w", encoding="utf-8-sig", newline="") as out:
        writer = csv.writer(out, delimiter="\t")
        writer.writerow(["Fitxer", "Durada màxima (s)", "Text"])
        for key, line in sorted(lines.items()):
            if key.startswith(actor + "/"):
                name = key.split("/",1)[1] + ".wav"
                (directory / name).parent.mkdir(exist_ok=True)
                writer.writerow([name, line["seconds"], line["text"]])

for model in ["ona-medium", "pau-x_low"]:
    voice = PiperVoice.load(models / f"ca_ES-upc_{model}.onnx")
    for key, line in lines.items():
        actor = key.split("/")[0]
        base, pitch, pace = profiles[actor]
        if not model.startswith(base):
            continue
        dest = folder / "ia" / (key + ".wav")
        if len(sys.argv)>1 and not key.startswith(tuple(sys.argv[1:])):
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        rate = voice.config.sample_rate
        speed = pitch * pace
        limit = line["seconds"]
        for attempt in range(3):
            config = SynthesisConfig(length_scale=speed, noise_scale=.45, noise_w_scale=.31)
            parts = []
            for chunk in voice.synthesize(line["text"].replace("’", "'").replace("«","").replace("»",""), config):
                if parts:
                    parts.append(np.zeros(int(.21*rate), dtype=np.float32))
                parts.append(chunk.audio_float_array)
            samples = np.concatenate(parts)
            active = np.flatnonzero(abs(samples) > .008)
            samples = samples[max(0,active[0]-rate//16):active[-1]+rate//9]
            duration = len(samples)/rate/pitch
            if duration <= limit:
                break
            speed *= .95*limit/duration
        count = min(int(rate*limit),int(len(samples)/pitch))
        audio = np.interp(np.linspace(0,len(samples)-1,count),np.arange(len(samples)),samples)
        if actor == "emissari":
            delay = int(.068*rate)
            audio[delay:] += .19*audio[:-delay]
        if actor == "terra":
            audio = audio - np.convolve(audio,np.ones(55)/55,mode="same")
            audio = np.tanh(1.7*audio)
        audio *= min(.12/np.sqrt(np.mean(audio**2)),.94/np.max(abs(audio)))
        with wave.open(str(dest),"wb") as wav:
            wav.setparams((1,2,rate,0,"NONE","NONE"))
            wav.writeframes((audio*32767).astype("<i2").tobytes())
        print(key,round(count/rate,2),flush=True)
