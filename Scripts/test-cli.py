"""Black-box check of cresttap analyze. Pass the path to the built executable."""

from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import wave


def verify(cli, directory):
    recording = directory / "stereo recording.wav"
    samples = bytearray()
    left_samples = {300: -32768, 599: 16384}
    for frame in range(600):
        left = left_samples.get(frame, 0)
        samples.extend(struct.pack("<hh", left, -32768))

    with wave.open(str(recording), "wb") as wav:
        wav.setparams((2, 2, 48000, 0, "NONE", "not compressed"))
        wav.writeframes(samples)

    before = recording.read_bytes()
    result = subprocess.run([cli, "analyze", recording], capture_output=True, text=True)
    if result.returncode != 0:
        raise ValueError(f"Analysis failed ({result.returncode}): {result.stderr}")
    rows = []
    for line in result.stdout.splitlines():
        start, frames, peak, status = line.split("\t")
        rows.append((int(start), int(frames), float(peak), status))
    expected = [(0, 256, 0.0, "below"),
                (256, 256, 1.0, "full-scale"),
                (512, 88, 0.5, "below")]
    if rows != expected:
        raise ValueError(f"Unexpected CLI output: {rows!r}")
    if recording.read_bytes() != before:
        raise ValueError("The source recording changed during analysis")

    corrupt = directory / "corrupt.wav"
    corrupt.write_bytes(b"invalid WAV header")
    result = subprocess.run([cli, "analyze", corrupt], capture_output=True, text=True)
    if result.returncode != 1 or result.stdout or not result.stderr.strip():
        raise ValueError(f"Unexpected corrupt-file result: {result!r}")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temp:
        verify(Path(sys.argv[1]).resolve(), Path(temp))
    print("CLI file analysis checks passed.")
