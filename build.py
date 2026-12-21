"""Compile Forge shaders, build the renderer DLL, build ceuvon, and run it."""

import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
SHARED_ROOT = os.path.abspath(os.path.join(ROOT, ".."))
SRC_DIR = os.path.join(ROOT, "src")
BIN_DIR = os.path.join(ROOT, "bin")
NATIVE_DIR = os.path.join(ROOT, "native")
ODIN_PATH = r"C:\dev\Odin\odin.exe"
FORGE = r"C:\dev\The-Forge"
FSL = os.path.join(FORGE, "Common_3", "Tools", "ForgeShadingLanguage", "fsl.py")
VCVARS = r"C:\SM\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
FORGE_LIBS = os.path.join(FORGE, "Examples_3", "Unit_Tests", "PC_VS2019", "x64", "Release")
FORGE_RUNTIME = os.path.join(FORGE_LIBS, "15a_VisibilityBufferOIT")
DXC_DIR = os.path.join(FORGE, "Common_3", "Graphics", "ThirdParty", "OpenSource", "DirectXShaderCompiler", "bin", "x64")
AGS_LIB = os.path.join(FORGE, "Common_3", "Graphics", "ThirdParty", "OpenSource", "ags", "ags_lib", "lib")
NVAPI_LIB = os.path.join(FORGE, "Common_3", "Graphics", "ThirdParty", "OpenSource", "nvapi", "amd64")
GPU_DATA = os.path.join(FORGE, "Common_3", "OS", "Windows", "pc_gpu.data")
BIN_NAME = "ceuvon.exe"

RUNTIME_DLLS = [
    "D3D12Core.dll",
    "d3d12SDKLayers.dll",
    "dxcompiler.dll",
    "amd_ags_x64.dll",
    "WinPixEventRunTime.dll",
]


def banner(title):
    print("# # # # # # # # # # # # # # # # # # # # # # # # # # # # #")
    print(f"# # # # # # # # {title}")
    print("# # # # # # # # # # # # # # # # # # # # # # # # # # # # #")


def run(command, cwd=ROOT):
    result = subprocess.run(command, cwd=cwd)
    return result.returncode == 0


def compile_shaders():
    binary = os.path.join(BIN_DIR, "CompiledShaders")
    os.makedirs(binary, exist_ok=True)
    shader_list = os.path.join(NATIVE_DIR, "shaders", "FSL", "Shaders.list")
    command = [
        sys.executable,
        FSL,
        "-d",
        os.path.join(NATIVE_DIR, "shaders", "generated"),
        "-b",
        binary,
        "-l",
        "DIRECT3D12",
        "--compile",
        shader_list,
    ]
    print("compiling FSL shaders")
    if not run(command):
        banner("Shader Compilation Error!")
        return False
    return True


def compile_renderer():
    os.makedirs(BIN_DIR, exist_ok=True)
    obj = os.path.join(NATIVE_DIR, "ceuvon_render.obj")
    agility = os.path.join(NATIVE_DIR, "d3d12_agility.obj")
    dll = os.path.join(BIN_DIR, "ceuvon_render.dll")
    lib = os.path.join(NATIVE_DIR, "ceuvon_render.lib")
    cl = " ".join(
        [
            "cl",
            "/nologo",
            "/std:c++17",
            "/EHs-c-",
            "/GR-",
            "/MD",
            "/O2",
            "/DWIN32",
            "/D_WINDOWS",
            "/DNOMINMAX",
            "/D_HAS_EXCEPTIONS=0",
            "/DAUTOMATED_TESTING=1",
            "/DFORGE_PROFILE=1",
            "/DD3D12_AGILITY_SDK=1",
            "/DD3D12_AGILITY_SDK_VERSION=715",
            "/I",
            NATIVE_DIR,
            "/I",
            os.path.join(FORGE, "Common_3"),
            "/Fo" + obj,
            "/c",
            os.path.join(NATIVE_DIR, "ceuvon_render.cpp"),
        ]
    )
    agility_cl = " ".join(
        [
            "cl",
            "/nologo",
            "/MD",
            "/O2",
            "/Zl",
            "/Fo" + agility,
            "/c",
            os.path.join(NATIVE_DIR, "d3d12_agility.c"),
        ]
    )
    link = " ".join(
        [
            "link",
            "/nologo",
            "/DLL",
            "/OUT:" + dll,
            "/IMPLIB:" + lib,
            obj,
            "/LIBPATH:" + FORGE_LIBS,
            "/LIBPATH:" + AGS_LIB,
            "/LIBPATH:" + NVAPI_LIB,
            "/LIBPATH:" + DXC_DIR,
            "Renderer.lib",
            "OS.lib",
            "amd_ags_x64.lib",
            "nvapi64.lib",
            "d3d12.lib",
            "dxgi.lib",
            "user32.lib",
            "gdi32.lib",
            "ole32.lib",
            "oleaut32.lib",
            "Xinput9_1_0.lib",
            "ws2_32.lib",
            "shlwapi.lib",
            "dbghelp.lib",
            "winmm.lib",
            "wbemuuid.lib",
            "psapi.lib",
            "/LTCG",
            "/IGNORE:4099",
        ]
    )
    script_path = os.path.join(NATIVE_DIR, "build_renderer.bat")
    with open(script_path, "w", encoding="ascii") as script:
        script.write("@set VSCMD_SKIP_SENDTELEMETRY=1\n")
        script.write(f'@call "{VCVARS}" -vcvars_ver=14.44\n')
        script.write("@if errorlevel 1 exit /b 1\n")
        script.write(cl + "\n")
        script.write("@if errorlevel 1 exit /b 1\n")
        script.write(agility_cl + "\n")
        script.write("@if errorlevel 1 exit /b 1\n")
        script.write(link + "\n")
        script.write("@if errorlevel 1 exit /b 1\n")
    print("building ceuvon_render.dll")
    if not run(["cmd", "/c", script_path]):
        banner("Renderer Link Error!")
        return False
    return True


def copy_runtime():
    os.makedirs(BIN_DIR, exist_ok=True)
    for name in RUNTIME_DLLS:
        source = os.path.join(FORGE_RUNTIME, name)
        if not os.path.isfile(source):
            source = os.path.join(DXC_DIR, name)
        if not os.path.isfile(source):
            banner(f"Missing runtime file {name}")
            return False
        shutil.copy2(source, os.path.join(BIN_DIR, name))
    dxil = os.path.join(DXC_DIR, "dxil.dll")
    if os.path.isfile(dxil):
        shutil.copy2(dxil, os.path.join(BIN_DIR, "dxil.dll"))
    shutil.copy2(GPU_DATA, os.path.join(BIN_DIR, "gpu.data"))
    shader_dir = os.path.join(BIN_DIR, "CompiledShaders", "DIRECT3D12")
    os.makedirs(shader_dir, exist_ok=True)
    example_shaders = os.path.join(FORGE_RUNTIME, "CompiledShaders", "DIRECT3D12")
    for name in ("copy.comp", "copy_array.comp"):
        shutil.copy2(os.path.join(example_shaders, name), os.path.join(shader_dir, name))
    runtime = os.path.join(NATIVE_DIR, "runtime")
    shutil.copy2(os.path.join(runtime, "gpu.cfg"), os.path.join(BIN_DIR, "gpu.cfg"))
    shutil.copy2(os.path.join(runtime, "PathStatement.txt"), os.path.join(BIN_DIR, "PathStatement.txt"))
    for folder in ("PipelineCaches", "Screenshots", "Debug"):
        os.makedirs(os.path.join(BIN_DIR, folder), exist_ok=True)
    return True


def build_src():
    out = os.path.join("bin", BIN_NAME)
    agility = os.path.join(NATIVE_DIR, "d3d12_agility.obj")
    result = subprocess.run(
        [ODIN_PATH, "build", "src", "-debug", f"-out:{out}", f"-collection:shared={SHARED_ROOT}", f"-extra-linker-flags:{agility}"],
        cwd=ROOT,
    )
    if result.returncode != 0:
        banner(f"Compile Error (code {result.returncode})")
        return False
    banner("Compile Success")
    return True


def run_exe(extra_args):
    current_dir = os.getcwd()
    os.chdir(BIN_DIR)
    subprocess.run(
        ["powershell", "-NoProfile", "-Command", f'Unblock-File -Path "{BIN_NAME}" -ErrorAction SilentlyContinue'],
        check=False,
        capture_output=True,
    )
    result = subprocess.run([BIN_NAME, *extra_args])
    os.chdir(current_dir)
    banner("Application Close")
    return result.returncode == 0


def main():
    if not compile_shaders():
        return 1
    if not compile_renderer():
        return 1
    if not copy_runtime():
        return 1
    if not build_src():
        return 1
    if "--build-only" in sys.argv[1:]:
        return 0
    forward = [a for a in sys.argv[1:] if a != "--build-only"]
    if not run_exe(forward):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
