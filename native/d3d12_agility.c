#include <windows.h>

/* The D3D12 Agility SDK reads these exports from the executable, not from a DLL. */
__declspec(dllexport) extern const UINT D3D12SDKVersion = 715;
__declspec(dllexport) extern const char* D3D12SDKPath = u8"";
