"""Compile shaders, build ceuvon, and run it when the build succeeds."""

import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC_DIR = os.path.join(ROOT, "src")
SHADER_DIR = os.path.join(SRC_DIR, "shaders")
ODIN_PATH = r"C:\dev\Odin\odin.exe"
GLSLC_PATH = r"C:\dev\VulkanSDK\Bin\glslc.exe"
BIN_DIR = os.path.join(ROOT, "bin")
BIN_NAME = "ceuvon.exe"
SHADER_EXTS = (".vert", ".frag")


def banner(title):
    print("# # # # # # # # # # # # # # # # # # # # # # # # # # # # #")
    print(f"# # # # # # # # {title}")
    print("# # # # # # # # # # # # # # # # # # # # # # # # # # # # #")


def included_sources(path, seen=None):
    """Source file plus any #include "..." files it pulls in."""
    if seen is None:
        seen = set()
    path = os.path.normpath(path)
    if path in seen or not os.path.isfile(path):
        return []
    seen.add(path)
    files = [path]
    with open(path, encoding="utf-8", errors="replace") as handle:
        for line in handle:
            stripped = line.strip()
            if not stripped.startswith("#include"):
                continue
            quote = stripped.find('"')
            end = stripped.rfind('"')
            if quote == -1 or end <= quote:
                continue
            include = stripped[quote + 1 : end]
            include_path = os.path.normpath(os.path.join(os.path.dirname(path), include))
            files.extend(included_sources(include_path, seen))
    return files


def update_shaders():
    for name in sorted(os.listdir(SHADER_DIR)):
        if not name.endswith(SHADER_EXTS):
            continue
        source = f'{SHADER_DIR}/{name}'
        target = f'{BIN_DIR}/shaders/{name}.spv'
        newest = max(os.path.getmtime(path) for path in included_sources(source))
        if os.path.exists(target) and newest <= os.path.getmtime(target):
            continue

        print(f"updating {os.path.relpath(target, ROOT)}")
        result = subprocess.run([GLSLC_PATH, "-I", SHADER_DIR, "-o", target, source], cwd=ROOT)
        if result.returncode != 0:
            banner("Shader Compilation Error!")
            return False
    return True


def build_src():
    os.makedirs(BIN_DIR, exist_ok=True)
    out = os.path.join("bin", BIN_NAME)
    result = subprocess.run(
        [ODIN_PATH, "build", "src", "-debug", f"-out:{out}"],
        cwd=ROOT,
    )
    if result.returncode != 0:
        banner(f"Compile Error (code {result.returncode})")
        return False

    banner("Compile Success")
    return True


def run_exe():
    current_dir = os.getcwd()
    os.chdir(BIN_DIR)
    subprocess.run(
        [
            "powershell",
            "-NoProfile",
            "-Command",
            f'Unblock-File -Path "{BIN_NAME}" -ErrorAction SilentlyContinue',
        ],
        check=False,
        capture_output=True,
    )
    result = subprocess.run([BIN_NAME])
    
    os.chdir(current_dir)
    banner("Application Close")
    return result.returncode == 0


def main():
    if not update_shaders():
        return 1
    if not build_src():
        return 1
    if "--build-only" in sys.argv[1:]:
        return 0
    if not run_exe():
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
