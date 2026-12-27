"""Build the versioned Target Beacon install ZIP from the runtime addon folder."""
import argparse
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
ADDON = ROOT / "CWMinimapTarget"
TOC = ADDON / "CWMinimapTarget.toc"


def build_package(output_dir: Path) -> Path:
    """Include the TOC and declared Lua modules, with no repository wrapper."""
    toc_text = TOC.read_text(encoding="utf-8")
    version = re.search(r"^## Version:\s*([\w.-]+)\s*$", toc_text, re.MULTILINE)
    if not version:
        raise ValueError("Missing version in addon TOC")

    runtime_files = [TOC]
    for line in toc_text.splitlines():
        relative_name = line.strip()
        if relative_name and not relative_name.startswith("#"):
            module = (ADDON / relative_name).resolve()
            if module.parent != ADDON.resolve() or not module.is_file():
                raise ValueError(f"Invalid runtime module: {relative_name}")
            runtime_files.append(module)

    output_dir.mkdir(parents=True, exist_ok=True)
    package = output_dir / f"Target_Beacon_{version.group(1)}.zip"
    with ZipFile(package, "w", compression=ZIP_DEFLATED) as archive:
        for path in runtime_files:
            info = ZipInfo(f"{ADDON.name}/{path.name}", date_time=(1980, 1, 1, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            archive.writestr(info, path.read_bytes(), compress_type=ZIP_DEFLATED)

    with ZipFile(package) as archive:
        if archive.testzip() is not None:
            raise RuntimeError("Package CRC verification failed")
        expected = [f"{ADDON.name}/{path.name}" for path in runtime_files]
        if archive.namelist() != expected:
            raise RuntimeError("Incorrect package contents")
    return package


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=ROOT / "dist")
    args = parser.parse_args()
    print(build_package(args.output_dir.resolve()))
