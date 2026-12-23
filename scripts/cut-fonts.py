import sys
from concurrent.futures import ProcessPoolExecutor
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont

CUTS = {"Text": (410, 14), "Label": (540, 14), "Heading": (490, 32)}

def cut(args):
    source, out, name, (weight, optical) = args
    font = instantiateVariableFont(TTFont(source), {"wght": weight, "opsz": optical})
    for record in font["name"].names:
        if record.nameID in (1, 16): record.string = f"Notes Sans {name}"
        if record.nameID == 4: record.string = f"Notes Sans {name}"
        if record.nameID == 6: record.string = f"NotesSans-{name}"
    path = f"{out}/NotesSans-{name}.ttf"
    font.save(path)
    return path

if __name__ == "__main__":
    source, out = sys.argv[1:3]
    print([(a.axisTag, a.minValue, a.defaultValue, a.maxValue) for a in TTFont(source)["fvar"].axes])
    with ProcessPoolExecutor() as pool:
        for path in pool.map(cut, [(source, out, n, v) for n, v in CUTS.items()]): print(path)
