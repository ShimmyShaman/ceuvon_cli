@set VSCMD_SKIP_SENDTELEMETRY=1
@call "C:\SM\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" -vcvars_ver=14.44
@if errorlevel 1 exit /b 1
cl /nologo /std:c++17 /EHs-c- /GR- /MD /O2 /DWIN32 /D_WINDOWS /DNOMINMAX /D_HAS_EXCEPTIONS=0 /DAUTOMATED_TESTING=1 /DFORGE_PROFILE=1 /DD3D12_AGILITY_SDK=1 /DD3D12_AGILITY_SDK_VERSION=715 /I C:\dev\ceuavon_cli\native /I C:\dev\The-Forge\Common_3 /FoC:\dev\ceuavon_cli\native\ceuvon_render.obj /c C:\dev\ceuavon_cli\native\ceuvon_render.cpp
@if errorlevel 1 exit /b 1
cl /nologo /MD /O2 /Zl /FoC:\dev\ceuavon_cli\native\d3d12_agility.obj /c C:\dev\ceuavon_cli\native\d3d12_agility.c
@if errorlevel 1 exit /b 1
link /nologo /DLL /OUT:C:\dev\ceuavon_cli\bin\ceuvon_render.dll /IMPLIB:C:\dev\ceuavon_cli\native\ceuvon_render.lib C:\dev\ceuavon_cli\native\ceuvon_render.obj /LIBPATH:C:\dev\The-Forge\Examples_3\Unit_Tests\PC_VS2019\x64\Release /LIBPATH:C:\dev\The-Forge\Common_3\Graphics\ThirdParty\OpenSource\ags\ags_lib\lib /LIBPATH:C:\dev\The-Forge\Common_3\Graphics\ThirdParty\OpenSource\nvapi\amd64 /LIBPATH:C:\dev\The-Forge\Common_3\Graphics\ThirdParty\OpenSource\DirectXShaderCompiler\bin\x64 Renderer.lib OS.lib amd_ags_x64.lib nvapi64.lib d3d12.lib dxgi.lib user32.lib gdi32.lib ole32.lib oleaut32.lib Xinput9_1_0.lib ws2_32.lib shlwapi.lib dbghelp.lib winmm.lib wbemuuid.lib psapi.lib /LTCG /IGNORE:4099
@if errorlevel 1 exit /b 1
