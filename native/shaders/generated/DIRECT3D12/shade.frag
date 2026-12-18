//--------------------------------------
// Generated from Forge Shading Language
//--------------------------------------

#define DIRECT3D12
#define DIRECT3D12
#define STAGE_FRAG
/*
 * Copyright (c) 2017-2026 The Forge Interactive Inc.
 *
 * This file is part of The-Forge
 * (see https://github.com/ConfettiFX/The-Forge).
 *
 * Licensed to the Apache Software Foundation (ASF) under one
 * or more contributor license agreements.  See the NOTICE file
 * distributed with this work for additional information
 * regarding copyright ownership.  The ASF licenses this file
 * to you under the Apache License, Version 2.0 (the
 * "License"); you may not use this file except in compliance
 * with the License.  You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied.  See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */

#ifndef _D3D_H
#define _D3D_H

#define UINT_MAX 4294967295
#define FLT_MAX  3.402823466e+38F

inline float2 f2(float x) { return float2(x, x); }
#if !defined(DIRECT3D12)
inline float2 f2(bool x) { return float2(x, x); }
inline float2 f2(int x) { return float2(x, x); }
inline float2 f2(uint x) { return float2(x, x); }
#endif

#define packed_float3 float3

#define f4(X)         float4(X, X, X, X)
#define f3(X)         float3(X, X, X)
#define f2(X)         float2(X,X)
#define u4(X)         uint4(X, X, X, X)
#define u3(X)         uint3(X, X, X)
#define u2(X)         uint2(X, X)
#define i4(X)         int4(X, X, X, X)
#define i3(X)         int3(X, X, X)
#define i2(X)         int2(X, X)

#define h4(X)         half4(X, X, X, X)

#define short4        int4
#define short3        int3
#define short2        int2
#define short int

#define ushort4 uint4
#define ushort3 uint3
#define ushort2 uint2
#define ushort  uint

#if !defined(DIRECT3D12)
#define min16float  half
#define min16float2 half2
#define min16float3 half3
#define min16float4 half4
#endif

/* Matrix */

// float3x3 f3x3(float4x4 X) { return (float3x3)X; }

#define to_f3x3(M)     ((float3x3)M)

// #define f2x3 float3x2
// #define f3x2 float2x3

#define f2x2           float2x2
#define f2x3           float3x2
#define f2x4           float4x2
#define f3x2           float2x3
#define f3x3           float3x3
#define f3x4           float4x3
#define f4x2           float2x4
#define f4x3           float3x4
#define f4x4           float4x4

#define d2x2           double2x2
#define d2x3           double3x2
#define d2x4           double4x2
#define d3x2           double2x3
#define d3x3           double3x3
#define d3x4           double4x3
#define d4x2           double2x4
#define d4x3           double3x4
#define d4x4           double4x4

#define quat           float4
#define float3Aligned  float3
#define double3Aligned double3
#define int3Aligned    int3
#define uint3Aligned   uint3

struct TFAABB
{
    float3 min;
    float3 max;
};

#define fabsf abs
#define sinf  sin
#define cosf  cos
#define tanf  tan
#define asinf asin
#define acosf acos
#define atanf atan


#define make_f2x2_cols(C0, C1)                            transpose(f2x2(C0, C1))
#define make_f2x2_rows(R0, R1)                            f2x2(R0, R1)
#define make_f2x2_col_elems(E00, E01, E10, E11)           f2x2(E00, E10, E01, E11)
#define make_f2x3_cols(C0, C1)                            transpose(f3x2(C0, C1))
#define make_f2x3_rows(R0, R1, R2)                        f2x3(R0, R1, R2)
#define make_f2x3_col_elems(E00, E01, E10, E11, E20, E21) f2x3(E00, E10, E20, E01, E11, E21)

#define make_f3x3_row_elems f3x3
#define make_f4x4_row_elems f4x4
#define make_f4x4_rows f4x4

inline f3x2 make_f3x2_cols(float2 c0, float2 c1, float2 c2) { return transpose(f2x3(c0, c1, c2)); }
// TODO: add all the others

#define make_f3x3_cols(C0, C1, C2) transpose(float3x3(C0, C1, C2))
inline f3x3 make_f3x3_rows(float3 r0, float3 r1, float3 r2) { return f3x3(r0, r1, r2); }

#define make_f4x4_col_elems(E00, E01, E02, E03, E10, E11, E12, E13, E20, E21, E22, E23, E30, E31, E32, E33) \
    f4x4(E00, E10, E20, E30, E01, E11, E21, E31, E02, E12, E22, E32, E03, E13, E23, E33)
#define make_f4x4_row_elems            f4x4
#define make_f4x4_cols(C0, C1, C2, C3) transpose(f4x4(C0, C1, C2, C3))

inline f4x4 Identity()
{
    return make_f4x4_row_elems(1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 1.0f);
}

inline void setElem(inout f2x2 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f2x3 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f2x4 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f3x2 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f3x3 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f3x4 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f4x2 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f4x3 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout f4x4 M, int i, int j, float val) { M[j][i] = val; }
inline void setElem(inout d2x2 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d2x3 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d2x4 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d3x2 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d3x3 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d3x4 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d4x2 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d4x3 M, int i, int j, double val) { M[j][i] = val; }
inline void setElem(inout d4x4 M, int i, int j, double val) { M[j][i] = val; }

inline float  getElem(f2x2 M, int i, int j) { return M[j][i]; }
inline float  getElem(f2x3 M, int i, int j) { return M[j][i]; }
inline float  getElem(f2x4 M, int i, int j) { return M[j][i]; }
inline float  getElem(f3x2 M, int i, int j) { return M[j][i]; }
inline float  getElem(f3x3 M, int i, int j) { return M[j][i]; }
inline float  getElem(f3x4 M, int i, int j) { return M[j][i]; }
inline float  getElem(f4x2 M, int i, int j) { return M[j][i]; }
inline float  getElem(f4x3 M, int i, int j) { return M[j][i]; }
inline float  getElem(f4x4 M, int i, int j) { return M[j][i]; }
inline double getElem(d2x2 M, int i, int j) { return M[j][i]; }
inline double getElem(d2x3 M, int i, int j) { return M[j][i]; }
inline double getElem(d2x4 M, int i, int j) { return M[j][i]; }
inline double getElem(d3x2 M, int i, int j) { return M[j][i]; }
inline double getElem(d3x3 M, int i, int j) { return M[j][i]; }
inline double getElem(d3x4 M, int i, int j) { return M[j][i]; }
inline double getElem(d4x2 M, int i, int j) { return M[j][i]; }
inline double getElem(d4x3 M, int i, int j) { return M[j][i]; }
inline double getElem(d4x4 M, int i, int j) { return M[j][i]; }

inline float4 getCol(in f4x4 M, const uint i) { return float4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline float3 getCol(in f4x3 M, const uint i) { return float3(M[0][i], M[1][i], M[2][i]); }
inline float2 getCol(in f4x2 M, const uint i) { return float2(M[0][i], M[1][i]); }

inline float4 getCol(in f3x4 M, const uint i) { return float4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline float3 getCol(in f3x3 M, const uint i) { return float3(M[0][i], M[1][i], M[2][i]); }
inline float2 getCol(in f3x2 M, const uint i) { return float2(M[0][i], M[1][i]); }

inline float4 getCol(in f2x4 M, const uint i) { return float4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline float3 getCol(in f2x3 M, const uint i) { return float3(M[0][i], M[1][i], M[2][i]); }
inline float2 getCol(in f2x2 M, const uint i) { return float2(M[0][i], M[1][i]); }

inline double4 getCol(in d4x4 M, const uint i) { return double4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline double3 getCol(in d4x3 M, const uint i) { return double3(M[0][i], M[1][i], M[2][i]); }
inline double2 getCol(in d4x2 M, const uint i) { return double2(M[0][i], M[1][i]); }

inline double4 getCol(in d3x4 M, const uint i) { return double4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline double3 getCol(in d3x3 M, const uint i) { return double3(M[0][i], M[1][i], M[2][i]); }
inline double2 getCol(in d3x2 M, const uint i) { return double2(M[0][i], M[1][i]); }

inline double4 getCol(in d2x4 M, const uint i) { return double4(M[0][i], M[1][i], M[2][i], M[3][i]); }
inline double3 getCol(in d2x3 M, const uint i) { return double3(M[0][i], M[1][i], M[2][i]); }
inline double2 getCol(in d2x2 M, const uint i) { return double2(M[0][i], M[1][i]); }

#define getCol0(M)   getCol(M, 0)
#define getCol1(M)   getCol(M, 1)
#define getCol2(M)   getCol(M, 2)
#define getCol3(M)   getCol(M, 3)

#define getRow(M, I) (M)[I]
#define getRow0(M)   getRow(M, 0)
#define getRow1(M)   getRow(M, 1)
#define getRow2(M)   getRow(M, 2)
#define getRow3(M)   getRow(M, 3)

inline f4x4 setCol(inout f4x4 M, in float4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline f4x3 setCol(inout f4x3 M, in float3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline f4x2 setCol(inout f4x2 M, in float2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

inline f3x4 setCol(inout f3x4 M, in float4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline f3x3 setCol(inout f3x3 M, in float3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline f3x2 setCol(inout f3x2 M, in float2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

inline f2x4 setCol(inout f2x4 M, in float4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline f2x3 setCol(inout f2x3 M, in float3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline f2x2 setCol(inout f2x2 M, in float2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

inline d4x4 setCol(inout d4x4 M, in double4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline d4x3 setCol(inout d4x3 M, in double3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline d4x2 setCol(inout d4x2 M, in double2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

inline d3x4 setCol(inout d3x4 M, in double4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline d3x3 setCol(inout d3x3 M, in double3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline d3x2 setCol(inout d3x2 M, in double2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

inline d2x4 setCol(inout d2x4 M, in double4 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    M[3][i] = col[3];
    return M;
}
inline d2x3 setCol(inout d2x3 M, in double3 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    M[2][i] = col[2];
    ;
    return M;
}
inline d2x2 setCol(inout d2x2 M, in double2 col, const uint i)
{
    M[0][i] = col[0];
    M[1][i] = col[1];
    return M;
}

#define setCol0(M, C) setCol(M, C, 0)
#define setCol1(M, C) setCol(M, C, 1)
#define setCol2(M, C) setCol(M, C, 2)
#define setCol3(M, C) setCol(M, C, 3)

f4x4 setRow(inout f4x4 M, in float4 row, const uint i)
{
    M[i] = row;
    return M;
}
f4x3 setRow(inout f4x3 M, in float4 row, const uint i)
{
    M[i] = row;
    return M;
}
f4x2 setRow(inout f4x2 M, in float4 row, const uint i)
{
    M[i] = row;
    return M;
}

f3x4 setRow(inout f3x4 M, in float3 row, const uint i)
{
    M[i] = row;
    return M;
}
f3x3 setRow(inout f3x3 M, in float3 row, const uint i)
{
    M[i] = row;
    return M;
}
f3x2 setRow(inout f3x2 M, in float3 row, const uint i)
{
    M[i] = row;
    return M;
}

f2x4 setRow(inout f2x4 M, in float2 row, const uint i)
{
    M[i] = row;
    return M;
}
f2x3 setRow(inout f2x3 M, in float2 row, const uint i)
{
    M[i] = row;
    return M;
}
f2x2 setRow(inout f2x2 M, in float2 row, const uint i)
{
    M[i] = row;
    return M;
}

d4x4 setRow(inout d4x4 M, in double4 row, const uint i)
{
    M[i] = row;
    return M;
}
d4x3 setRow(inout d4x3 M, in double4 row, const uint i)
{
    M[i] = row;
    return M;
}
d4x2 setRow(inout d4x2 M, in double4 row, const uint i)
{
    M[i] = row;
    return M;
}

d3x4 setRow(inout d3x4 M, in double3 row, const uint i)
{
    M[i] = row;
    return M;
}
d3x3 setRow(inout d3x3 M, in double3 row, const uint i)
{
    M[i] = row;
    return M;
}
d3x2 setRow(inout d3x2 M, in double3 row, const uint i)
{
    M[i] = row;
    return M;
}

d2x4 setRow(inout d2x4 M, in double2 row, const uint i)
{
    M[i] = row;
    return M;
}
d2x3 setRow(inout d2x3 M, in double2 row, const uint i)
{
    M[i] = row;
    return M;
}
d2x2 setRow(inout d2x2 M, in double2 row, const uint i)
{
    M[i] = row;
    return M;
}

#define setRow0(M, R) setRow(M, R, 0)
#define setRow1(M, R) setRow(M, R, 1)
#define setRow2(M, R) setRow(M, R, 2)
#define setRow3(M, R) setRow(M, R, 3)

// mapping of glsl format qualifiers
#define rgba8         float4

#define VS_MAIN       main
#define PS_MAIN       main
#define CS_MAIN       main
#define TC_MAIN       main
#define TE_MAIN       main

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define FSL_REG(REG_0, REG_1) REG_1
#else
#define FSL_REG(REG_0, REG_1) REG_0
#endif

#ifdef RETURN_TYPE
#define INIT_MAIN RETURN_TYPE Out
#define RETURN    return Out
#else
#define INIT_MAIN
#define RETURN return
#endif

// #if defined(DIRECT3D12)
//     #define FSL_VertexID(NAME)         uint  NAME : SV_VertexID
//     #define SV_InstanceID(NAME)        uint  NAME : SV_InstanceID
//     #define FSL_GroupID(NAME)          uint3 NAME : SV_GroupID
//     #define FSL_DispatchThreadID(NAME) uint3 NAME : SV_DispatchThreadID
//     #define FSL_GroupThreadID(NAME)    uint3 NAME : SV_GroupThreadID
//     #define FSL_GroupIndex(NAME)       uint  NAME : SV_GroupIndex
//     #define FSL_SampleIndex(NAME)      uint  NAME : SV_SampleIndex
//     #define FSL_PrimitiveID(NAME)      uint  NAME : SV_PrimitiveID
// #endif

#define SV_PointSize  NONE

#define packed_float3 float3

#define out_coverage  uint

// #define DDX ddx
// #define DDY ddy

// bool greaterThanEqual(float2 a, float b)
// {
//     return all(a >= float2(b, b));
// }
// bool greaterThan(float2 a, float b)
// {
//     return all(a > float2(b, b));
// }

#if defined(ORBIS)
bool2 And(const bool2 a, const bool2 b) { return a && b; }
#else
bool2 And(const bool2 a, const bool2 b) { return and(a, b); }
#endif

#define _GREATER_THAN(TYPE)                                                 \
    // bool2 GreaterThan(const TYPE##2 a, const TYPE b) { return a > b; } \
// bool3 GreaterThan(const TYPE##3 a, const TYPE b) { return a > b; } \
// bool4 GreaterThan(const TYPE##4 a, const TYPE b) { return a > b; } \
// bool2 GreaterThan(const TYPE a, const TYPE##2 b) { return a > b; } \
// bool3 GreaterThan(const TYPE a, const TYPE##3 b) { return a > b; } \
// bool4 GreaterThan(const TYPE a, const TYPE##4 b) { return a > b; } \
    // _GREATER_THAN(float) \
    // _GREATER_THAN(int)
    // bool4 GreaterThan(const float4 a, const float4 b) { return a > b; }

#define GreaterThan(A, B)         ((A) > (B))
#define GreaterThanEqual(A, B)    ((A) >= (B))
#define LessThan(A, B)            ((A) < (B))
#define LessThanEqual(A, B)       ((A) <= (B))

#define AllGreaterThan(X, Y)      all(GreaterThan(X, Y))
#define AllGreaterThanEqual(X, Y) all(GreaterThanEqual(X, Y))
#define AllLessThan(X, Y)         all(LessThan(X, Y))
#define AllLessThanEqual(X, Y)    all(LessThanEqual((X), (Y)))

#define AnyGreaterThan(X, Y)      any(GreaterThan(X, Y))
#define AnyGreaterThanEqual(X, Y) any(GreaterThanEqual(X, Y))
#define AnyLessThan(X, Y)         any(LessThan(X, Y))
#define AnyLessThanEqual(X, Y)    any(LessThanEqual((X), (Y)))

#define select                    lerp

#define fast_min                  min
#define fast_max                  max
#define isordered(X, Y)           (((X) == (X)) && ((Y) == (Y)))
#define isunordered(X, Y)         (isnan(X) || isnan(Y))

uint extract_bits(uint src, uint off, uint bits)
{
    uint mask = (1u << bits) - 1;
    return (src >> off) & mask;
} // ABfe
// https://docs.microsoft.com/en-us/windows/win32/direct3dhlsl/bfi---sm5---asm-
uint insert_bits(uint src, uint ins, uint off, uint bits)
{
    uint bitmask = (((1u << bits) - 1) << off) & 0xffffffff;
    return ((ins << off) & bitmask) | (src & ~bitmask);
} // ABfiM

#define Equal(X, Y)  ((X) == (Y))

#define row_major(X) X

#if defined(ORBIS)
#define NonUniformResourceIndex(X) (X)
#endif

// #if defined(DIRECT3D12)
//     #define GroupMemoryBarrier GroupMemoryBarrierWithGroupSync
//     #define AllMemoryBarrier AllMemoryBarrierWithGroupSync
// #else
#undef GroupMemoryBarrier
#define GroupMemoryBarrier GroupMemoryBarrierWithGroupSync
#undef AllMemoryBarrier
#define AllMemoryBarrier AllMemoryBarrierWithGroupSync
#undef MemoryBarrier
#define MemoryBarrier DeviceMemoryBarrier
// #endif

#define _DECL_FLOAT_TYPES(EXPR) \
    EXPR(half)                  \
    EXPR(half2)                 \
    EXPR(half3)                 \
    EXPR(half4)                 \
    EXPR(float)                 \
    EXPR(float2)                \
    EXPR(float3)                \
    EXPR(float4)

#ifndef _DECL_TYPES
#define _DECL_TYPES(EXPR) \
    EXPR(int)             \
    EXPR(int2)            \
    EXPR(int3)            \
    EXPR(int4)            \
    EXPR(uint)            \
    EXPR(uint2)           \
    EXPR(uint3)           \
    EXPR(uint4)           \
    EXPR(half)            \
    EXPR(half2)           \
    EXPR(half3)           \
    EXPR(half4)           \
    EXPR(float)           \
    EXPR(float2)          \
    EXPR(float3)          \
    EXPR(float4)
#endif

#define _DECL_SCALAR_TYPES(EXPR) \
    EXPR(int)                    \
    EXPR(uint)                   \
    EXPR(half)                   \
    EXPR(float)

#if defined(DIRECT3D12) || defined(HOLOLENS2)
// #define _DECL_AtomicAdd(TYPE) \
// inline void AtomicAdd(inout TYPE dst, TYPE value, out TYPE original_val) \
// { InterlockedAdd(dst, value, original_val); }
// _DECL_AtomicAdd(int)
// _DECL_AtomicAdd(uint)
#define AtomicAdd(DEST, VALUE, ORIGINAL_VALUE) InterlockedAdd(DEST, VALUE, ORIGINAL_VALUE)

#define AtomicOr(DEST, VALUE, ORIGINAL_VALUE)  InterlockedOr(DEST, VALUE, ORIGINAL_VALUE)

#define AtomicAnd(DEST, VALUE, ORIGINAL_VALUE) InterlockedAnd(DEST, VALUE, ORIGINAL_VALUE)

#define AtomicXor(DEST, VALUE, ORIGINAL_VALUE) InterlockedXor(DEST, VALUE, ORIGINAL_VALUE)
#endif

// #define AtomicStore(DEST, VALUE) \
//     (DEST) = (VALUE)

#define _DECL_AtomicStore(TYPE) \
    inline void AtomicStore(inout TYPE dst, TYPE value) { dst = value; }
_DECL_TYPES(_DECL_AtomicStore)

#define AtomicLoad(SRC)                             SRC

#define AtomicExchange(DEST, VALUE, ORIGINAL_VALUE) InterlockedExchange((DEST), (VALUE), (ORIGINAL_VALUE))

#define AtomicCompareExchange(DEST, COMPARE_VALUE, VALUE, ORIGINAL_VALUE) \
    InterlockedCompareExchange((DEST), (COMPARE_VALUE), (VALUE), (ORIGINAL_VALUE))

#if defined(DIRECT3D12) || defined(ORBIS) || defined(PROSPERO) || defined(HOLOLENS2)
#define inout(T)          inout T
#define out(T)            out T
#define in(T)             in T
#define inout_array(T, X) inout T X
#define out_array(T, X)   out T X
#define in_array(T, X)    in T X
#undef groupshared
#define groupshared(T) inout T
#else
// fxc macro expansion workaround
#define inout_float    inout float
#define inout_float2   inout float2
#define inout_float3   inout float3
#define inout_float4   inout float4
#define inout_uint     inout uint
#define inout_uint2    inout uint2
#define inout_uint3    inout uint3
#define inout_uint4    inout uint4
#define inout_int      inout int
#define inout_int2     inout int2
#define inout_int3     inout int3
#define inout_int4     inout int4
#define inout(T)       inout_##T

#define out_float      out float
#define out_float2     out float2
#define out_float3     out float3
#define out_float4     out float4
#define out_uint       out uint
#define out_uint2      out uint2
#define out_uint3      out uint3
#define out_uint4      out uint4
#define out_int        out int
#define out_int2       out int2
#define out_int3       out int3
#define out_int4       out int4
#define out(T)         out_##T

#define in_float       in float
#define in_float2      in float2
#define in_float3      in float3
#define in_float4      in float4
#define in_uint        in uint
#define in_uint2       in uint2
#define in_uint3       in uint3
#define in_uint4       in uint4
#define in_int         in int
#define in_int2        in int2
#define in_int3        in int3
#define in_int4        in int4
#define in(T)          in_##T

#define groupshared(T) inout_##T

#endif

#define NUM_THREADS(X, Y, Z)  [numthreads(X, Y, Z)]

#define FLAT(X)               nointerpolation X
#define CENTROID(X)           centroid X

#define STRUCT(NAME)          struct NAME

#define DATA(TYPE, NAME, SEM) TYPE NAME: SEM

#define ByteBuffer            ByteAddressBuffer
#define RWByteBuffer          RWByteAddressBuffer
#define WByteBuffer           RWByteAddressBuffer

inline uint  LoadByte(ByteBuffer buff, uint address) { return buff.Load(address); }
inline uint2 LoadByte2(ByteBuffer buff, uint address) { return buff.Load2(address); }
inline uint3 LoadByte3(ByteBuffer buff, uint address) { return buff.Load3(address); }
inline uint4 LoadByte4(ByteBuffer buff, uint address) { return buff.Load4(address); }

inline uint  LoadByte(RWByteBuffer buff, uint address) { return buff.Load(address); }
inline uint2 LoadByte2(RWByteBuffer buff, uint address) { return buff.Load2(address); }
inline uint3 LoadByte3(RWByteBuffer buff, uint address) { return buff.Load3(address); }
inline uint4 LoadByte4(RWByteBuffer buff, uint address) { return buff.Load4(address); }

inline void StoreByte(RWByteBuffer buff, uint address, uint val) { buff.Store(address, val); }
inline void StoreByte2(RWByteBuffer buff, uint address, uint2 val) { buff.Store2(address, val); }
inline void StoreByte3(RWByteBuffer buff, uint address, uint3 val) { buff.Store3(address, val); }
inline void StoreByte4(RWByteBuffer buff, uint address, uint4 val) { buff.Store4(address, val); }

#define _DECL_SampleLvlTexCube(TYPE) \
    inline TYPE SampleLvlTexCube(TextureCube<TYPE> tex, SamplerState smp, float3 p, float l) { return tex.SampleLevel(smp, p, l); }
_DECL_FLOAT_TYPES(_DECL_SampleLvlTexCube)

#define _DECL_SampleLvlTexCubeArray(TYPE)                                                              \
    inline TYPE SampleLvlTexCubeArray(TextureCubeArray<TYPE> tex, SamplerState smp, float3 p, float l) \
    {                                                                                                  \
        return tex.SampleLevel(smp, float4(p, l), 0);                                                  \
    }
_DECL_FLOAT_TYPES(_DECL_SampleLvlTexCubeArray)
// _DECL_SampleLvlTexCube(float)
// _DECL_SampleLvlTexCube(float2)
// _DECL_SampleLvlTexCube(float3)
// _DECL_SampleLvlTexCube(float4)

// #define SampleLvlTexCube(NAME, SAMPLER, COORD, LEVEL) NAME.SampleLevel(SAMPLER, COORD, LEVEL)
// #define SampleLvlTex2D(NAME, SAMPLER, COORD, LEVEL) NAME.SampleLevel(SAMPLER, COORD, LEVEL)
#define _DECL_SampleLvlTex2D(TYPE) \
    inline TYPE SampleLvlTex2D(Texture2D<TYPE> tex, SamplerState smp, float2 p, float l) { return tex.SampleLevel(smp, p, l); }
_DECL_FLOAT_TYPES(_DECL_SampleLvlTex2D)

// #define SampleLvlTex3D(NAME, SAMPLER, COORD, LEVEL) NAME.SampleLevel(SAMPLER, COORD, LEVEL)
#define _DECL_SampleLvlTex3D(TYPE) \
    inline TYPE SampleLvlTex3D(Texture3D<TYPE> tex, SamplerState smp, float3 p, float l) { return tex.SampleLevel(smp, p, l); }
_DECL_FLOAT_TYPES(_DECL_SampleLvlTex3D)

#define _DECL_SampleLvlTex2DArray(TYPE) \
inline TYPE SampleLvlTex2DArray(Texture2DArray<TYPE> tex, SamplerState smp, float3 p, float l) \
{ return tex.SampleLevel(smp, p, l); }
_DECL_FLOAT_TYPES(_DECL_SampleLvlTex2DArray)

// #define SampleLvlOffsetTex2D(NAME, SAMPLER, COORD, LEVEL, OFFSET) NAME.SampleLevel(SAMPLER, COORD, LEVEL, OFFSET)
#define SampleLvlOffsetTex3D(NAME, SAMPLER, COORD, LEVEL, OFFSET) NAME.SampleLevel(SAMPLER, COORD, LEVEL, OFFSET)

#define _DECL_SampleLvlOffsetTex2D(TYPE)                                                               \
    inline TYPE SampleLvlOffsetTex2D(Texture2D<TYPE> tex, SamplerState smp, float2 p, float l, int2 o) \
    {                                                                                                  \
        return tex.SampleLevel(smp, p, l, o);                                                          \
    }
_DECL_FLOAT_TYPES(_DECL_SampleLvlOffsetTex2D)
// _DECL_SampleLvlOffsetTex2D(float)
// _DECL_SampleLvlOffsetTex2D(float2)
// _DECL_SampleLvlOffsetTex2D(float3)
// _DECL_SampleLvlOffsetTex2D(float4)

float4 _to4(in float4 x) { return x; }
float4 _to4(in float3 x) { return float4(x, 0); }
float4 _to4(in float2 x) { return float4(x, 0, 0); }
float4 _to4(in float x) { return float4(x, 0, 0, 0); }

// #ifdef ORBIS
// #define LoadTex2D(TEX, SMP, P) ((TEX)[P])
// #else
// inline TYPE LoadTex2D(RWTexture2D<TYPE> tex, SamplerState smp, int2 p) { return tex.Load(p); }
// #if 0 && (defined(DIRECT3D12)
// #define _DECL_LoadTex2D(TYPE) \
// inline TYPE LoadTex2D(Texture2D<TYPE>   tex, SamplerState smp, int2 p) { return tex.Load(int3(p, 0)); } \
// inline TYPE LoadTex2D(RWTexture2D<TYPE> tex, SamplerState smp, int2 p) { return tex[p]; } \
// inline TYPE LoadTex2D(Texture2D<TYPE>   tex, int _, int2 p) { return tex.Load(int3(p, 0)); } \
// inline TYPE LoadTex2D(RWTexture2D<TYPE> tex, int _, int2 p) { return tex[p]; }
// #else
// #define _DECL_LoadTex2D(TYPE) \
// inline TYPE LoadTex2D(Texture2D<TYPE>   tex, SamplerState smp, int2 p) { return tex[p]; } \
// inline TYPE LoadTex2D(RWTexture2D<TYPE> tex, SamplerState smp, int2 p) { return tex[p]; } \
// inline TYPE LoadTex2D(Texture2D<TYPE>   tex, int _, int2 p) { return tex[p]; } \
// inline TYPE LoadTex2D(RWTexture2D<TYPE> tex, int _, int2 p) { return tex[p]; }
// #endif

#define _DECL_LoadTex1D(TYPE)                                                                                       \
    inline TYPE LoadTex1D(Texture1D<TYPE> tex, SamplerState smp, int p, int lod) { return tex.Load(int2(p, lod)); } \
    inline TYPE LoadTex1D(Texture1D<TYPE> tex, int _, int p, int lod) { return tex.Load(int2(p, lod)); }            \
    inline TYPE LoadRWTex1D(RWTexture1D<TYPE> tex, int p) { return tex[p]; }
_DECL_TYPES(_DECL_LoadTex1D)

#define _DECL_LoadTex2D(TYPE)                                                                                        \
    inline TYPE LoadTex2D(Texture2D<TYPE> tex, SamplerState smp, int2 p, int lod) { return tex.Load(int3(p, lod)); } \
    inline TYPE LoadTex2D(Texture2D<TYPE> tex, int _, int2 p, int lod) { return tex.Load(int3(p, lod)); }            \
    inline TYPE LoadRWTex2D(RWTexture2D<TYPE> tex, int2 p) { return tex[p]; }
_DECL_TYPES(_DECL_LoadTex2D)

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define _DECL_LoadRasterizerOrderedTexture2D(TYPE) \
    inline TYPE LoadRWTex2D(RasterizerOrderedTexture2D<TYPE> tex, int2 p) { return tex[p]; }
_DECL_TYPES(_DECL_LoadRasterizerOrderedTexture2D)
#endif

#define _DECL_LoadTex3D(TYPE) \
inline TYPE LoadTex3D(Texture2DArray<TYPE> tex,     SamplerState smp, int3 p, int lod) { return tex.Load(int4(p, lod)); } \
inline TYPE LoadTex3D(Texture3D<TYPE> tex,          SamplerState smp, int3 p, int lod) { return tex.Load(int4(p, lod)); } \
inline TYPE LoadTex3D(Texture2DArray<TYPE> tex,     int _, int3 p, int lod) { return tex.Load(int4(p, lod)); } \
inline TYPE LoadTex3D(Texture3D<TYPE> tex,          int _, int3 p, int lod) { return tex.Load(int4(p, lod)); } \
inline TYPE LoadRWTex3D(RWTexture3D<TYPE> tex,      int3 p) { return tex[p]; } \
inline TYPE LoadRWTex2DArray(RWTexture2DArray<TYPE> tex, int3 p) { return tex[p]; }
_DECL_TYPES(_DECL_LoadTex3D)

#define LoadTex2DMS(NAME, SAMPLER, COORD, SMP)      NAME.Load(COORD, SMP)
#define LoadTex2DArrayMS(NAME, SAMPLER, COORD, SMP) NAME.Load(COORD, SMP)

#define LoadLvlOffsetTex2D(TEX, SMP, P, L, O)       (TEX).Load(int3((P).xy, L), O)

// #define SampleGradTex2D(NAME, SAMPLER, COORD, DX, DY) (NAME).SampleGrad( (SAMPLER), (COORD), (DX), (DY) )
#define _DECL_SampleGradTex2D(TYPE)                                                                    \
    inline TYPE SampleGradTex2D(Texture2D<TYPE> tex, SamplerState smp, float2 p, float2 dx, float2 dy) \
    {                                                                                                  \
        return tex.SampleGrad(smp, p, dx, dy);                                                         \
    }
_DECL_FLOAT_TYPES(_DECL_SampleGradTex2D)

// #define SampleGradTex2DArray(NAME, SAMPLER, COORD, DX, DY) (NAME).SampleGrad( (SAMPLER), (COORD), (DX), (DY) )
#define _DECL_SampleGradTex2DArray(TYPE) \
inline TYPE SampleGradTex2DArray(Texture2DArray<TYPE> tex, SamplerState smp, float3 p, float2 dx, float2 dy) \
{ return tex.SampleGrad(smp, p, dx, dy); }
_DECL_FLOAT_TYPES(_DECL_SampleGradTex2DArray)

#define GatherRedTex2D(NAME, SAMPLER, COORD)               (NAME).GatherRed((SAMPLER), (COORD))
#define GatherRedTex3D(NAME, SAMPLER, COORD)               (NAME).GatherRed((SAMPLER), (COORD))
#define GatherRedOffsetTex2D(NAME, SAMPLER, COORD, OFFSET) (NAME).GatherRed( (SAMPLER), (COORD), (OFFSET) )

// #define SampleTexCube(NAME, SAMPLER, COORD) (NAME).Sample( (SAMPLER), (COORD) )

#define _DECL_SampleTexCube(TYPE) \
    inline TYPE SampleTexCube(TextureCube<TYPE> tex, SamplerState smp, float3 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleTexCube)

#define _DECL_SampleTexCubeArray(TYPE) \
    inline TYPE SampleTexCubeArray(TextureCubeArray<TYPE> tex, SamplerState smp, float4 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleTexCubeArray)

#define _DECL_SampleUTexCube(TYPE) \
    inline TYPE SampleUTexCube(TextureCube<TYPE> tex, SamplerState smp, float3 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleUTexCube)

#define _DECL_SampleITexCube(TYPE) \
    inline TYPE SampleITexCube(TextureCube<TYPE> tex, SamplerState smp, float3 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleITexCube)

#define _DECL_SampleTex2D(TYPE) \
    inline TYPE SampleTex2D(Texture2D<TYPE> tex, SamplerState smp, float2 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleTex2D)

#define _DECL_SampleTex1D(TYPE) \
    inline TYPE SampleTex1D(Texture1D<TYPE> tex, SamplerState smp, float p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleTex1D)

#define _DECL_SampleTex2DProj(TYPE) \
    inline TYPE SampleTex2DProj(Texture2D<TYPE> tex, SamplerState smp, float4 p) { return tex.Sample(smp, p.xy / p.w); }
_DECL_FLOAT_TYPES(_DECL_SampleTex2DProj)

#define _DECL_SampleTex2DArray(TYPE) \
    inline TYPE SampleTex2DArray(Texture2DArray<TYPE> tex, SamplerState smp, float3 p) { return tex.Sample(smp, p); }
_DECL_FLOAT_TYPES(_DECL_SampleTex2DArray)

// inline float4 SampleTex2D(Texture2D<float4> tex, SamplerState smp, float2 p)
// { return tex.Sample(smp, p); }

// #define SampleTex1D(NAME, SAMPLER, COORD) NAME.Sample(SAMPLER, COORD)
// #define SampleTex2D SampleTex1D
// #define SampleTex3D SampleTex1D
// #define SampleTex2DArray SampleTex1D

// #define CmpLvl0Tex2D(TEX, SMP, PC) (TEX).SampleCmpLevelZero(SMP, PC.xy, PC.z)

#define _DECL_CompareTex2D(TYPE) \
    inline TYPE CompareTex2D(Texture2D<TYPE> tex, SamplerComparisonState smp, float3 p) { return tex.SampleCmpLevelZero(smp, p.xy, p.z); }
_DECL_CompareTex2D(float)

#define _DECL_CompareTex2DProj(TYPE)                                                         \
    inline float CompareTex2DProj(Texture2D<TYPE> tex, SamplerComparisonState smp, float4 p) \
    {                                                                                        \
        return tex.SampleCmpLevelZero(smp, p.xy / p.w, p.z / p.w);                           \
    }
    _DECL_FLOAT_TYPES(_DECL_CompareTex2DProj)

#define _DECL_SampleBiasTex2D(TYPE) \
    inline TYPE SampleBiasTex2D(Texture2D<TYPE> tex, SamplerState smp, float2 p, float b) { return tex.SampleBias(smp, p, b); }
_DECL_FLOAT_TYPES(_DECL_SampleBiasTex2D)
    
// inline void Write2D(RWTexture2D<float4> tex, int2 p, float4 val)
// { tex[p] = val; }

#define _DECL_Write2D(TYPE) \
    inline void Write2D(RWTexture2D<TYPE> tex, int2 p, TYPE val) { tex[p] = val; }
        _DECL_TYPES(_DECL_Write2D)

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define _DECL_WriteRasterizerOrderedTexture2D(TYPE) \
    inline void Write2D(RasterizerOrderedTexture2D<TYPE> tex, int2 p, TYPE val) { tex[p] = val; }
            _DECL_TYPES(_DECL_WriteRasterizerOrderedTexture2D)
#endif

void Write2DArray(RWTexture2DArray<float2> dst, int2 coord, int array, uint2 val) { dst[int3(coord, array)] = val; }
void Write2DArray(RWTexture2DArray<float3> dst, int2 coord, int array, uint3 val) { dst[int3(coord, array)] = val; }
void Write2DArray(RWTexture2DArray<float4> dst, int2 coord, int array, uint4 val) { dst[int3(coord, array)] = val; }

#define _DECL_Write3D(TYPE)                                                        \
    inline void Write3D(RWTexture3D<TYPE> tex, int3 p, TYPE val) { tex[p] = val; } \
    inline void Write3D(RWTexture2DArray<TYPE> tex, int3 p, TYPE val) { tex[p] = val; }
                _DECL_TYPES(_DECL_Write3D)

#define Load2D(TEX, P) (TEX[(P)])
#define Load3D(TEX, P) (TEX[(P)])

// #define _DECL_Load2D(TYPE) \
// inline TYPE Load2D(Texture2D<TYPE> tex,   SamplerState smp, int2 p) { return tex[p]; }
// _DECL_TYPES(_DECL_Load2D)

// void Write2D(RWTexture2D<float>  dst, int2 coord, float4 val) { dst[coord] = val.x;    }
// void Write2D(RWTexture2D<float2> dst, int2 coord, float4 val) { dst[coord] = val.xy;   }
// void Write2D(RWTexture2D<float3> dst, int2 coord, float4 val) { dst[coord] = val.xyz;  }
// void Write2D(RWTexture2D<float4> dst, int2 coord, float4 val) { dst[coord] = val.xyzw; }

// void Write3D(RWTexture3D<float>  dst, int3 coord, float4 val) { dst[coord] = val.x;    }
// void Write3D(RWTexture3D<float2> dst, int3 coord, float4 val) { dst[coord] = val.xy;   }
// void Write3D(RWTexture3D<float3> dst, int3 coord, float4 val) { dst[coord] = val.xyz;  }
// void Write3D(RWTexture3D<float4> dst, int3 coord, float4 val) { dst[coord] = val.xyzw; }

// void Write3D(RWTexture2DArray<float>  dst, int3 coord, float4 val) { dst[coord] = val.x;    }
// void Write3D(RWTexture2DArray<float2> dst, int3 coord, float4 val) { dst[coord] = val.xy;   }
// void Write3D(RWTexture2DArray<float3> dst, int3 coord, float4 val) { dst[coord] = val.xyz;  }
// void Write3D(RWTexture2DArray<float4> dst, int3 coord, float4 val) { dst[coord] = val.xyzw; }
// void Write3D(RWTexture2DArray<uint>   dst, int3 coord, uint4  val) { dst[coord] = val.x;    }

// #define AtomicMin3D( DST, COORD, VALUE, ORIGINAL_VALUE ) (InterlockedMin((DST)[uint3((COORD).xyz)], (VALUE), (ORIGINAL_VALUE)))
#define _DECL_AtomicMin3D(TYPE)                                                                                                            \
    inline void AtomicMin3D(RWTexture3D<TYPE> tex, int3 p, TYPE val, out TYPE original_val) { InterlockedMin(tex[p], val, original_val); } \
    inline void AtomicMin3D(RWTexture2DArray<TYPE> tex, int3 p, TYPE val, out TYPE original_val)                                           \
    {                                                                                                                                      \
        InterlockedMin(tex[p], val, original_val);                                                                                         \
    }
                    _DECL_AtomicMin3D(uint)

// #define AtomicMax3D( DST, COORD, VALUE, ORIGINAL_VALUE ) (InterlockedMax((DST)[uint3((COORD).xyz)], (VALUE), (ORIGINAL_VALUE)))
#define _DECL_AtomicMax3D(TYPE)                                                                                                            \
    inline void AtomicMax3D(RWTexture3D<TYPE> tex, int3 p, TYPE val, out TYPE original_val) { InterlockedMax(tex[p], val, original_val); } \
    inline void AtomicMax3D(RWTexture2DArray<TYPE> tex, int3 p, TYPE val, out TYPE original_val)                                           \
    {                                                                                                                                      \
        InterlockedMax(tex[p], val, original_val);                                                                                         \
    }
                        _DECL_AtomicMax3D(uint)

#define _DECL_AtomicMin2D(TYPE) \
    inline void AtomicMin2D(RWTexture2D<TYPE> tex, int2 p, TYPE val, out TYPE original_val) { InterlockedMin(tex[p], val, original_val); }
                            _DECL_AtomicMin2D(uint)

#define _DECL_AtomicMax2D(TYPE) \
    inline void AtomicMax2D(RWTexture2D<TYPE> tex, int2 p, TYPE val, out TYPE original_val) { InterlockedMax(tex[p], val, original_val); }
                                _DECL_AtomicMax2D(uint)

#if defined(FT_ATOMICS_64)
#define AtomicMinU64(DST, VALUE) InterlockedMin(DST, VALUE)
#define AtomicMaxU64(DST, VALUE) InterlockedMax(DST, VALUE)
#endif

// #define _DECL_AtomicMin2DArray(TYPE) \
// inline void AtomicMin2DArray(RWTexture2DArray<TYPE> tex, int2 p, int layer, TYPE val, out TYPE original_val) \
// { InterlockedMin(tex[int3(p, layer)], val, original_val); }
// _DECL_AtomicMin2DArray(uint)

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define AtomicMin InterlockedMin
#define AtomicMax InterlockedMax
#endif

// #ifndef ORBIS
// #if !defined(ORBIS) && !defined(PROSPERO)
// #endif

// #define WRITE2D(NAME, COORD, VAL) NAME[int2(COORD.xy)] = VAL
#define WRITE2D(NAME, COORD, VAL) write2D(NAME, COORD.xy, VAL)
#define WRITE3D(NAME, COORD, VAL) write3D(NAME, COORD.xyz, VAL)

#define UNROLL_N(X)               [unroll(X)]
#define UNROLL                    [unroll]
#define LOOP                      [loop]
#define FLATTEN                   [flatten]

#if defined(ORBIS) || defined(PROSPERO)
#undef Buffer
#undef RWBuffer
#endif

#define Buffer(TYPE)   StructuredBuffer<TYPE>
#define RWBuffer(TYPE) RWStructuredBuffer<TYPE>
#define WBuffer(TYPE)  RWStructuredBuffer<TYPE>

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define RWCoherentBuffer(TYPE) globallycoherent RWBuffer(TYPE)
#elif !defined(PROSPERO)
#define RWCoherentBuffer(TYPE) RWBuffer(TYPE)
#endif

#define NO_SAMPLER 0u
#if defined(DIRECT3D12) || defined(HOLOLENS2)
inline int2 GetDimensions(RasterizerOrderedTexture2D<uint> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
#endif
inline int2 GetDimensions(Texture2D t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(Texture2D t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(Texture2D<uint> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(Texture2D<uint> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(Texture2D<float> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(Texture2D<float> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(RWTexture2D<uint> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(RWTexture2D<uint> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(RWTexture2D<float> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(RWTexture2D<float> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(RWTexture2D<float4> t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(RWTexture2D<float4> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
inline int2 GetDimensions(TextureCube t, int _)
{
    uint2 d;
    t.GetDimensions(d.x, d.y);
    return d;
}
inline int2 GetDimensions(TextureCube t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
#define _DECL_GetDimensionsTex2DArray(TYPE)                  \
    inline int2 GetDimensions(Texture2DArray<TYPE> t, int _) \
    {                                                        \
        uint3 d;                                             \
        t.GetDimensions(d.x, d.y, d.z);                      \
        return int2(d.xy);                                   \
    }                                                        \
    inline int2 GetDimensions(Texture2DArray<TYPE> t, SamplerState smp) { return GetDimensions(t, NO_SAMPLER); }
_DECL_FLOAT_TYPES(_DECL_GetDimensionsTex2DArray)

#define GetDimensionsMS(tex, dim)         \
    int2 dim;                             \
    {                                     \
        uint3 d;                          \
        tex.GetDimensions(d.x, d.y, d.z); \
        dim = int2(d.xy);                 \
    }

#define GetDimensionsMSArray(tex, dim)    \
    int2 dim;                                     \
    {                                             \
        uint4 d;                                  \
        tex.GetDimensions(d.x, d.y, d.z, d.w);    \
        dim = int2(d.xy);                         \
    }

// #define GetDimensions(TEX, SAMPLER) _GetDimensions(TEX)

// int2 GetDimensions(Texture2D t, SamplerState s)
// { uint2 d; t.GetDimensions(d[0], d[1]); return d; }
// int2 GetDimensions(TextureCube t, SamplerState s)
// { uint2 d; t.GetDimensions(d[0], d[1]); return d; }

#define TexCube(ELEM_TYPE)          TextureCube<ELEM_TYPE>
#define TexCubeArray(ELEM_TYPE)     TextureCubeArray<ELEM_TYPE>

#define Tex1D(ELEM_TYPE)            Texture1D<ELEM_TYPE>
#define Tex2D(ELEM_TYPE)            Texture2D<ELEM_TYPE>
#define Tex3D(ELEM_TYPE)            Texture3D<ELEM_TYPE>

#define Tex2DMS(ELEM_TYPE, SMP_CNT) Texture2DMS<ELEM_TYPE, SMP_CNT>

#define Tex1DArray(ELEM_TYPE)       Texture1DArray<ELEM_TYPE>
#define Tex2DArray(ELEM_TYPE)       Texture2DArray<ELEM_TYPE>
#define Tex2DArrayMS(ELEM_TYPE, SMP_CNT) Texture2DMSArray<ELEM_TYPE, SMP_CNT>

#define RWTex1D(ELEM_TYPE)          RWTexture1D<ELEM_TYPE>
#define RWTex2D(ELEM_TYPE)          RWTexture2D<ELEM_TYPE>
#define RWTex3D(ELEM_TYPE)          RWTexture3D<ELEM_TYPE>

#define RWTex1DArray(ELEM_TYPE)     RWTexture1DArray<ELEM_TYPE>
#define RWTex2DArray(ELEM_TYPE)     RWTexture2DArray<ELEM_TYPE>

#define WTex1D                      RWTex1D
#define WTex2D                      RWTex2D
#define WTex3D                      RWTex3D
#define WTex1DArray                 RWTex1DArray
#define WTex2DArray                 RWTex2DArray

#define RTex1D                      RWTex1D
#define RTex2D                      RWTex2D
#define RTex3D                      RWTex3D
#define RTex1DArray                 RWTex1DArray
#define RTex2DArray                 RWTex2DArray

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define RasterizerOrderedTex2D(ELEM_TYPE, GROUP_INDEX)      RasterizerOrderedTexture2D<ELEM_TYPE>
#define RasterizerOrderedTex2DArray(ELEM_TYPE, GROUP_INDEX) RasterizerOrderedTexture2DArray<ELEM_TYPE>
#elif !defined(PROSPERO)
#define RasterizerOrderedTex2D(ELEM_TYPE, GROUP_INDEX)      RWTex2D(ELEM_TYPE)
#define RasterizerOrderedTex2DArray(ELEM_TYPE, GROUP_INDEX) RWTex2DArray(ELEM_TYPE)
#endif

#define Depth2D                                   Tex2D
#define Depth2DMS                                 Tex2DMS
#define Depth2DArray                              Tex2DArray
#define Depth2DArrayMS                            Tex2DArrayMS

#define SHADER_CONSTANT(INDEX, TYPE, NAME, VALUE) const TYPE NAME = VALUE

#define FSL_CONST(TYPE, NAME)                     static const TYPE NAME
#define STATIC                                    static
#define INLINE                                    inline

#define ToFloat3x3(NAME)                          ((float3x3)NAME)

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define CBUFFER(T) ConstantBuffer<T>
#elif defined(ORBIS) || defined(PROSPERO)
#define CBUFFER(T) T
#else
#define CBUFFER(T) cbuffer
#endif

#define EARLY_FRAGMENT_TESTS [earlydepthstencil]

// tesselation
#define TESS_VS_SHADER(X)

#define PCF_INIT
#define INPUT_PATCH(T, NC)           InputPatch<T, NC>
#define OUTPUT_PATCH(T, NC)          OutputPatch<T, NC>
#define FSL_OutputControlPointID(N)  uint N: SV_OutputControlPointID
#define PATCH_CONSTANT_FUNC(F)       [patchconstantfunc(F)]
#define OUTPUT_CONTROL_POINTS(P)     [outputcontrolpoints(P)]
#define MAX_TESS_FACTOR(F)           [maxtessfactor(F)]
#define FSL_DomainPartitioning(X, Y) [domain(X)][partitioning(Y)]
#define FSL_OutputTopology(T)        [outputtopology(T)]

#ifdef STAGE_TESE
#define TESS_LAYOUT(D, P, T) [domain(D)]
#endif

#ifdef STAGE_TESC
#define TESS_LAYOUT(D, P, T) [domain(D)][partitioning(P)][outputtopology(T)]
#endif

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define FSL_DomainLocation(N) float3 N: SV_DomainLocation
#else
#define FSL_DomainLocation(N) float2 N: SV_DomainLocation
#endif

#ifdef ENABLE_WAVEOPS

#define WaveGetMaxActiveIndex() WaveActiveMax(WaveGetLaneIndex())
#define WaveIsHelperLane()      IsHelperLane()

#if !defined(ballot_t)
#define ballot_t uint4
#endif

#if !defined(CountBallot)
#define CountBallot(B) (countbits((B).x) + countbits((B).y) + countbits((B).z) + countbits((B).w))
#endif

#endif

#define EnablePSInterlock()
#define BeginPSInterlock()
#define EndPSInterlock()

#ifndef STAGE_VERT
#define VR_VIEW_ID(VID) (0)
#else
#define VR_VIEW_ID 0
#endif

#if defined(DIRECT3D12) || defined(HOLOLENS2)
#define TF_ADDRESS_MODE_REPEAT          TEXTURE_ADDRESS_MODE_WRAP
#define TF_ADDRESS_MODE_MIRROR          TEXTURE_ADDRESS_MODE_MIRROR
#define TF_ADDRESS_MODE_CLAMP_TO_EDGE   TEXTURE_ADDRESS_MODE_CLAMP
#define TF_ADDRESS_MODE_CLAMP_TO_BORDER TEXTURE_ADDRESS_MODE_BORDER

#define TF_CMP_NEVER                    COMPARISON_FUNC_NONE
#define TF_CMP_LESS                     COMPARISON_FUNC_LESS
#define TF_CMP_EQUAL                    COMPARISON_FUNC_EQUAL
#define TF_CMP_LEQUAL                   COMPARISON_FUNC_LESS_EQUAL
#define TF_CMP_GREATER                  COMPARISON_FUNC_GREATER
#define TF_CMP_NOTEQUAL                 COMPARISON_FUNC_NOT_EQUAL
#define TF_CMP_GEQUAL                   COMPARISON_FUNC_GREATER_EQUAL
#define TF_CMP_ALWAYS                   COMPARISON_FUNC_ALWAYS
#endif

#endif // _D3D_H

////////////////////////////////////////////
////////////// DO NOT MODIFY THIS FILE !!!
////////////////////////////////////////////

// This file was generated in compile-time from 'C:/dev/The-Forge/Common_3/Utilities/Math/MathShaders.list' @ 18 December 2026 16:07 New
// Zealand Daylight Time

/*
 * Copyright (c) 2017-2026 The Forge Interactive Inc.
 *
 * This file is part of The-Forge
 * (see https://github.com/ConfettiFX/The-Forge).
 *
 * Licensed to the Apache Software Foundation (ASF) under one
 * or more contributor license agreements.  See the NOTICE file
 * distributed with this work for additional information
 * regarding copyright ownership.  The ASF licenses this file
 * to you under the Apache License, Version 2.0 (the
 * "License"); you may not use this file except in compliance
 * with the License.  You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing,
 * software distributed under the License is distributed on an
 * "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
 * KIND, either express or implied.  See the License for the
 * specific language governing permissions and limitations
 * under the License.
 */
#ifndef MATHLIBRARY_H
#define MATHLIBRARY_H
quat           f4ToQuat(float4 f) { return quat(f.x, f.y, f.z, f.w); }
float4         quatTof4(quat q) { return float4(q.x, q.y, q.z, q.w); }
float2         f2Make(float x, float y) { return float2(x, y); }
float3         f3Make(float x, float y, float z) { return float3(x, y, z); }
float3Aligned  f3AlignedMake(float x, float y, float z) { return float3Aligned(x, y, z); }
float4         f4Make(float x, float y, float z, float w) { return float4(x, y, z, w); }
float2         f2MakeScalar(float s) { return float2(s, s); }
float3         f3MakeScalar(float s) { return float3(s, s, s); }
float3Aligned  f3AlignedMakeScalar(float s) { return float3Aligned(s, s, s); }
float4         f4MakeScalar(float s) { return float4(s, s, s, s); }
float2         f3GetXY(float3 v) { return float2(v.x, v.y); }
float3         f4GetXYZ(float4 v) { return float3(v.x, v.y, v.z); }
float2         f4GetXY(float4 v) { return float2(v.x, v.y); }
float4         f4Fromf3(float3 v, float w) { return float4(v.x, v.y, v.z, w); }
double2        d2Make(double x, double y) { return double2(x, y); }
double3        d3Make(double x, double y, double z) { return double3(x, y, z); }
double3Aligned d3AlignedMake(double x, double y, double z) { return double3Aligned(x, y, z); }
double4        d4Make(double x, double y, double z, double w) { return double4(x, y, z, w); }
double2        d2MakeScalar(double s) { return double2(s, s); }
double3        d3MakeScalar(double s) { return double3(s, s, s); }
double3Aligned d3AlignedMakeScalar(double s) { return double3Aligned(s, s, s); }
double4        d4MakeScalar(double s) { return double4(s, s, s, s); }
double2        d3GetXY(double3 v) { return double2(v.x, v.y); }
double3        d4GetXYZ(double4 v) { return double3(v.x, v.y, v.z); }
double2        d4GetXY(double4 v) { return double2(v.x, v.y); }
int2           i2Make(int x, int y) { return int2(x, y); }
int3           i3Make(int x, int y, int z) { return int3(x, y, z); }
int3Aligned    i3AlignedMake(int x, int y, int z) { return int3Aligned(x, y, z); }
int4           i4Make(int x, int y, int z, int w) { return int4(x, y, z, w); }
int2           i2MakeScalar(int s) { return int2(s, s); }
int3           i3MakeScalar(int s) { return int3(s, s, s); }
int3Aligned    i3AlignedMakeScalar(int s) { return int3Aligned(s, s, s); }
int4           i4MakeScalar(int s) { return int4(s, s, s, s); }
uint2          u2Make(uint x, uint y) { return uint2(x, y); }
uint3          u3Make(uint x, uint y, uint z) { return uint3(x, y, z); }
uint3Aligned   u3AlignedMake(uint x, uint y, uint z) { return uint3Aligned(x, y, z); }
uint4          u4Make(uint x, uint y, uint z, uint w) { return uint4(x, y, z, w); }
uint2          u2MakeScalar(uint s) { return uint2(s, s); }
uint3          u3MakeScalar(uint s) { return uint3(s, s, s); }
uint3Aligned   u3AlignedMakeScalar(uint s) { return uint3Aligned(s, s, s); }
uint4          u4MakeScalar(uint s) { return uint4(s, s, s, s); }
float2         f2Add(float2 a, float2 b) { return float2(a.x + b.x, a.y + b.y); }
float2         f2Sub(float2 a, float2 b) { return float2(a.x - b.x, a.y - b.y); }
float2         f2Mul(float2 a, float2 b) { return float2(a.x * b.x, a.y * b.y); }
float2         f2Div(float2 a, float2 b) { return float2(a.x / b.x, a.y / b.y); }
float2         f2MulScalar(float2 a, float s) { return float2(a.x * s, a.y * s); }
float2         f2DivScalar(float2 a, float s) { return float2(a.x / s, a.y / s); }
float3         f3Add(float3 a, float3 b) { return float3(a.x + b.x, a.y + b.y, a.z + b.z); }
float3         f3Sub(float3 a, float3 b) { return float3(a.x - b.x, a.y - b.y, a.z - b.z); }
float3         f3Mul(float3 a, float3 b) { return float3(a.x * b.x, a.y * b.y, a.z * b.z); }
float3         f3Div(float3 a, float3 b) { return float3(a.x / b.x, a.y / b.y, a.z / b.z); }
float3         f3MulScalar(float3 a, float s) { return float3(a.x * s, a.y * s, a.z * s); }
float3         f3DivScalar(float3 a, float s) { return float3(a.x / s, a.y / s, a.z / s); }
float4         f4Add(float4 a, float4 b) { return float4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
float4         f4Sub(float4 a, float4 b) { return float4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
float4         f4Mul(float4 a, float4 b) { return float4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
float4         f4Div(float4 a, float4 b) { return float4(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
float4         f4MulScalar(float4 a, float s) { return float4(a.x * s, a.y * s, a.z * s, a.w * s); }
float4         f4DivScalar(float4 a, float s) { return float4(a.x / s, a.y / s, a.z / s, a.w / s); }
quat           quatAdd(quat a, quat b) { return quat(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
quat           quatSub(quat a, quat b) { return quat(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
quat           quatMul(quat q0, quat q1)
{
    return quat(q0.w * q1.x + q0.x * q1.w + q0.y * q1.z - q0.z * q1.y, q0.w * q1.y + q0.y * q1.w + q0.z * q1.x - q0.x * q1.z,
                q0.w * q1.z + q0.z * q1.w + q0.x * q1.y - q0.y * q1.x, q0.w * q1.w - q0.x * q1.x - q0.y * q1.y - q0.z * q1.z);
}
quat    quatDiv(quat a, quat b) { return quat(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
quat    quatMulScalar(quat a, float s) { return quat(a.x * s, a.y * s, a.z * s, a.w * s); }
quat    quatDivScalar(quat a, float s) { return quat(a.x / s, a.y / s, a.z / s, a.w / s); }
double2 d2Add(double2 a, double2 b) { return double2(a.x + b.x, a.y + b.y); }
double2 d2Sub(double2 a, double2 b) { return double2(a.x - b.x, a.y - b.y); }
double2 d2Mul(double2 a, double2 b) { return double2(a.x * b.x, a.y * b.y); }
double2 d2Div(double2 a, double2 b) { return double2(a.x / b.x, a.y / b.y); }
double2 d2MulScalar(double2 a, double s) { return double2(a.x * s, a.y * s); }
double2 d2DivScalar(double2 a, double s) { return double2(a.x / s, a.y / s); }
double3 d3Add(double3 a, double3 b) { return double3(a.x + b.x, a.y + b.y, a.z + b.z); }
double3 d3Sub(double3 a, double3 b) { return double3(a.x - b.x, a.y - b.y, a.z - b.z); }
double3 d3Mul(double3 a, double3 b) { return double3(a.x * b.x, a.y * b.y, a.z * b.z); }
double3 d3Div(double3 a, double3 b) { return double3(a.x / b.x, a.y / b.y, a.z / b.z); }
double3 d3MulScalar(double3 a, double s) { return double3(a.x * s, a.y * s, a.z * s); }
double3 d3DivScalar(double3 a, double s) { return double3(a.x / s, a.y / s, a.z / s); }
double4 d4Add(double4 a, double4 b) { return double4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
double4 d4Sub(double4 a, double4 b) { return double4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
double4 d4Mul(double4 a, double4 b) { return double4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
double4 d4Div(double4 a, double4 b) { return double4(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
double4 d4MulScalar(double4 a, double s) { return double4(a.x * s, a.y * s, a.z * s, a.w * s); }
double4 d4DivScalar(double4 a, double s) { return double4(a.x / s, a.y / s, a.z / s, a.w / s); }
int2    i2Add(int2 a, int2 b) { return int2(a.x + b.x, a.y + b.y); }
int2    i2Sub(int2 a, int2 b) { return int2(a.x - b.x, a.y - b.y); }
int2    i2Mul(int2 a, int2 b) { return int2(a.x * b.x, a.y * b.y); }
int2    i2Div(int2 a, int2 b) { return int2(a.x / b.x, a.y / b.y); }
int2    i2MulScalar(int2 a, int s) { return int2(a.x * s, a.y * s); }
int2    i2DivScalar(int2 a, int s) { return int2(a.x / s, a.y / s); }
int3    i3Add(int3 a, int3 b) { return int3(a.x + b.x, a.y + b.y, a.z + b.z); }
int3    i3Sub(int3 a, int3 b) { return int3(a.x - b.x, a.y - b.y, a.z - b.z); }
int3    i3Mul(int3 a, int3 b) { return int3(a.x * b.x, a.y * b.y, a.z * b.z); }
int3    i3Div(int3 a, int3 b) { return int3(a.x / b.x, a.y / b.y, a.z / b.z); }
int3    i3MulScalar(int3 a, int s) { return int3(a.x * s, a.y * s, a.z * s); }
int3    i3DivScalar(int3 a, int s) { return int3(a.x / s, a.y / s, a.z / s); }
int4    i4Add(int4 a, int4 b) { return int4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
int4    i4Sub(int4 a, int4 b) { return int4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
int4    i4Mul(int4 a, int4 b) { return int4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
int4    i4Div(int4 a, int4 b) { return int4(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
int4    i4MulScalar(int4 a, int s) { return int4(a.x * s, a.y * s, a.z * s, a.w * s); }
int4    i4DivScalar(int4 a, int s) { return int4(a.x / s, a.y / s, a.z / s, a.w / s); }
uint2   u2Add(uint2 a, uint2 b) { return uint2(a.x + b.x, a.y + b.y); }
uint2   u2Sub(uint2 a, uint2 b) { return uint2(a.x - b.x, a.y - b.y); }
uint2   u2Mul(uint2 a, uint2 b) { return uint2(a.x * b.x, a.y * b.y); }
uint2   u2Div(uint2 a, uint2 b) { return uint2(a.x / b.x, a.y / b.y); }
uint2   u2MulScalar(uint2 a, uint s) { return uint2(a.x * s, a.y * s); }
uint2   u2DivScalar(uint2 a, uint s) { return uint2(a.x / s, a.y / s); }
uint3   u3Add(uint3 a, uint3 b) { return uint3(a.x + b.x, a.y + b.y, a.z + b.z); }
uint3   u3Sub(uint3 a, uint3 b) { return uint3(a.x - b.x, a.y - b.y, a.z - b.z); }
uint3   u3Mul(uint3 a, uint3 b) { return uint3(a.x * b.x, a.y * b.y, a.z * b.z); }
uint3   u3Div(uint3 a, uint3 b) { return uint3(a.x / b.x, a.y / b.y, a.z / b.z); }
uint3   u3MulScalar(uint3 a, uint s) { return uint3(a.x * s, a.y * s, a.z * s); }
uint3   u3DivScalar(uint3 a, uint s) { return uint3(a.x / s, a.y / s, a.z / s); }
uint4   u4Add(uint4 a, uint4 b) { return uint4(a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w); }
uint4   u4Sub(uint4 a, uint4 b) { return uint4(a.x - b.x, a.y - b.y, a.z - b.z, a.w - b.w); }
uint4   u4Mul(uint4 a, uint4 b) { return uint4(a.x * b.x, a.y * b.y, a.z * b.z, a.w * b.w); }
uint4   u4Div(uint4 a, uint4 b) { return uint4(a.x / b.x, a.y / b.y, a.z / b.z, a.w / b.w); }
uint4   u4MulScalar(uint4 a, uint s) { return uint4(a.x * s, a.y * s, a.z * s, a.w * s); }
uint4   u4DivScalar(uint4 a, uint s) { return uint4(a.x / s, a.y / s, a.z / s, a.w / s); }
float   f2LengthSqr(float2 a) { return a.x * a.x + a.y * a.y; }
float   f3LengthSqr(float3 a) { return a.x * a.x + a.y * a.y + a.z * a.z; }
float   f4LengthSqr(float4 a) { return a.x * a.x + a.y * a.y + a.z * a.z + a.w * a.w; }
float   quatLengthSqr(quat a) { return a.x * a.x + a.y * a.y + a.z * a.z + a.w * a.w; }
float   f2Length(float2 a) { return sqrt(f2LengthSqr(a)); }
float   f3Length(float3 a) { return sqrt(f3LengthSqr(a)); }
float   f4Length(float4 a) { return sqrt(f4LengthSqr(a)); }
float   quatLength(quat a) { return sqrt(quatLengthSqr(a)); }
float2  f2Normalize(float2 a)
{
    float lenSqr = f2LengthSqr(a);
    if (lenSqr > 0.0)
    {
        float lenInv = 1.0 / sqrt(float(lenSqr));
        return float2(a.x * lenInv, a.y * lenInv);
    }
    return float2(0.0, 0.0);
}
float3 f3Normalize(float3 a)
{
    float lenSqr = f3LengthSqr(a);
    if (lenSqr > 0.0)
    {
        float lenInv = 1.0 / sqrt(float(lenSqr));
        return float3(a.x * lenInv, a.y * lenInv, a.z * lenInv);
    }
    return float3(0.0, 0.0, 0.0);
}
float4 f4Normalize(float4 a)
{
    float lenSqr = f4LengthSqr(a);
    if (lenSqr > 0.0)
    {
        float lenInv = 1.0 / sqrt(float(lenSqr));
        return float4(a.x * lenInv, a.y * lenInv, a.z * lenInv, a.w * lenInv);
    }
    return float4(0.0, 0.0, 0.0, 0.0);
}
float  f2Dot(float2 a, float2 b) { return a.x * b.x + a.y * b.y; }
float  f3Dot(float3 a, float3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
float  f4Dot(float4 a, float4 b) { return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w; }
float  quatDot(quat a, quat b) { return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w; }
float  fLerp(float a, float b, float t) { return a + (b - a) * t; }
float2 f2Lerp(float2 a, float2 b, float t) { return f2Add(a, f2MulScalar(f2Sub(b, a), t)); }
float3 f3Lerp(float3 a, float3 b, float t) { return f3Add(a, f3MulScalar(f3Sub(b, a), t)); }
float4 f4Lerp(float4 a, float4 b, float t) { return f4Add(a, f4MulScalar(f4Sub(b, a), t)); }
quat   quatLerp(quat a, quat b, float t) { return quatAdd(a, quatMulScalar(quatSub(b, a), t)); }
float3 f3Cross(float3 a, float3 b) { return float3(((a.y * b.z) - (a.z * b.y)), ((a.z * b.x) - (a.x * b.z)), ((a.x * b.y) - (a.y * b.x))); }
bool   f3IsNormalizedEst(float3 v)
{
    float len = f3Length(v);
    return len >= (1 - 1e-06) && len <= (1 + 1e-06);
}
f2x2 f2x2Identity()
{
    f2x2 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 1, 0, 0);
    return m;
}
f3x3 f3x3Identity()
{
    f3x3 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 2, 2, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 0, 2, 0);
    setElem(m, 1, 0, 0);
    setElem(m, 1, 2, 0);
    setElem(m, 2, 0, 0);
    setElem(m, 2, 1, 0);
    return m;
}
f4x4 f4x4Identity()
{
    f4x4 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 2, 2, 1);
    setElem(m, 3, 3, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 0, 2, 0);
    setElem(m, 0, 3, 0);
    setElem(m, 1, 0, 0);
    setElem(m, 1, 2, 0);
    setElem(m, 1, 3, 0);
    setElem(m, 2, 0, 0);
    setElem(m, 2, 1, 0);
    setElem(m, 2, 3, 0);
    setElem(m, 3, 0, 0);
    setElem(m, 3, 1, 0);
    setElem(m, 3, 2, 0);
    return m;
}
f2x2 f2x2InitRows(float E00, float E10, float E01, float E11)
{
    f2x2 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    return m;
}
f3x3 f3x3InitRows(float E00, float E10, float E20, float E01, float E11, float E21, float E02, float E12, float E22)
{
    f3x3 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 2, 0, E20);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    setElem(m, 2, 1, E21);
    setElem(m, 0, 2, E02);
    setElem(m, 1, 2, E12);
    setElem(m, 2, 2, E22);
    return m;
}
f4x4 f4x4InitRows(float E00, float E10, float E20, float E30, float E01, float E11, float E21, float E31, float E02, float E12, float E22,
                  float E32, float E03, float E13, float E23, float E33)
{
    f4x4 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 2, 0, E20);
    setElem(m, 3, 0, E30);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    setElem(m, 2, 1, E21);
    setElem(m, 3, 1, E31);
    setElem(m, 0, 2, E02);
    setElem(m, 1, 2, E12);
    setElem(m, 2, 2, E22);
    setElem(m, 3, 2, E32);
    setElem(m, 0, 3, E03);
    setElem(m, 1, 3, E13);
    setElem(m, 2, 3, E23);
    setElem(m, 3, 3, E33);
    return m;
}
float f2x2Determinant(f2x2 m) { return getElem(m, 0, 0) * getElem(m, 1, 1) - getElem(m, 1, 0) * getElem(m, 0, 1); }
float f3x3Determinant(f3x3 m)
{
    return getElem(m, 0, 0) * (getElem(m, 1, 1) * getElem(m, 2, 2) - getElem(m, 2, 1) * getElem(m, 1, 2)) -
           getElem(m, 1, 0) * (getElem(m, 0, 1) * getElem(m, 2, 2) - getElem(m, 2, 1) * getElem(m, 0, 2)) +
           getElem(m, 2, 0) * (getElem(m, 0, 1) * getElem(m, 1, 2) - getElem(m, 1, 1) * getElem(m, 0, 2));
}
float f4x4Determinant(f4x4 m)
{
    float det;
    f3x3  mSub;
    setCol(mSub, float3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 0);
    setCol(mSub, float3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 1);
    setCol(mSub, float3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det = getElem(m, 0, 0) * f3x3Determinant(mSub);
    setCol(mSub, float3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, float3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 1);
    setCol(mSub, float3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det -= getElem(m, 1, 0) * f3x3Determinant(mSub);
    setCol(mSub, float3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, float3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 1);
    setCol(mSub, float3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det += getElem(m, 2, 0) * f3x3Determinant(mSub);
    setCol(mSub, float3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, float3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 1);
    setCol(mSub, float3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 2);
    det -= getElem(m, 3, 0) * f3x3Determinant(mSub);
    return det;
}
f2x2 f2x2Transpose(f2x2 m)
{
    f2x2 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    return t;
}
f3x3 f3x3Transpose(f3x3 m)
{
    f3x3 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 2, 2, getElem(m, 2, 2));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 0, 2, getElem(m, 2, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    setElem(t, 1, 2, getElem(m, 2, 1));
    setElem(t, 2, 0, getElem(m, 0, 2));
    setElem(t, 2, 1, getElem(m, 1, 2));
    return t;
}
f4x4 f4x4Transpose(f4x4 m)
{
    f4x4 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 2, 2, getElem(m, 2, 2));
    setElem(t, 3, 3, getElem(m, 3, 3));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 0, 2, getElem(m, 2, 0));
    setElem(t, 0, 3, getElem(m, 3, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    setElem(t, 1, 2, getElem(m, 2, 1));
    setElem(t, 1, 3, getElem(m, 3, 1));
    setElem(t, 2, 0, getElem(m, 0, 2));
    setElem(t, 2, 1, getElem(m, 1, 2));
    setElem(t, 2, 3, getElem(m, 3, 2));
    setElem(t, 3, 0, getElem(m, 0, 3));
    setElem(t, 3, 1, getElem(m, 1, 3));
    setElem(t, 3, 2, getElem(m, 2, 3));
    return t;
}
f2x2 f2x2Mul(f2x2 a, f2x2 b)
{
    f2x2 at = f2x2Transpose(a);
    f2x2 c;
    setElem(c, 0, 0, f2Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, f2Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 1, 0, f2Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, f2Dot(getCol(at, 1), getCol(b, 1)));
    return c;
}
f3x3 f3x3Mul(f3x3 a, f3x3 b)
{
    f3x3 at = f3x3Transpose(a);
    f3x3 c;
    setElem(c, 0, 0, f3Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, f3Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 0, 2, f3Dot(getCol(at, 2), getCol(b, 0)));
    setElem(c, 1, 0, f3Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, f3Dot(getCol(at, 1), getCol(b, 1)));
    setElem(c, 1, 2, f3Dot(getCol(at, 2), getCol(b, 1)));
    setElem(c, 2, 0, f3Dot(getCol(at, 0), getCol(b, 2)));
    setElem(c, 2, 1, f3Dot(getCol(at, 1), getCol(b, 2)));
    setElem(c, 2, 2, f3Dot(getCol(at, 2), getCol(b, 2)));
    return c;
}
f4x4 f4x4Mul(f4x4 a, f4x4 b)
{
    f4x4 at = f4x4Transpose(a);
    f4x4 c;
    setElem(c, 0, 0, f4Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, f4Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 0, 2, f4Dot(getCol(at, 2), getCol(b, 0)));
    setElem(c, 0, 3, f4Dot(getCol(at, 3), getCol(b, 0)));
    setElem(c, 1, 0, f4Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, f4Dot(getCol(at, 1), getCol(b, 1)));
    setElem(c, 1, 2, f4Dot(getCol(at, 2), getCol(b, 1)));
    setElem(c, 1, 3, f4Dot(getCol(at, 3), getCol(b, 1)));
    setElem(c, 2, 0, f4Dot(getCol(at, 0), getCol(b, 2)));
    setElem(c, 2, 1, f4Dot(getCol(at, 1), getCol(b, 2)));
    setElem(c, 2, 2, f4Dot(getCol(at, 2), getCol(b, 2)));
    setElem(c, 2, 3, f4Dot(getCol(at, 3), getCol(b, 2)));
    setElem(c, 3, 0, f4Dot(getCol(at, 0), getCol(b, 3)));
    setElem(c, 3, 1, f4Dot(getCol(at, 1), getCol(b, 3)));
    setElem(c, 3, 2, f4Dot(getCol(at, 2), getCol(b, 3)));
    setElem(c, 3, 3, f4Dot(getCol(at, 3), getCol(b, 3)));
    return c;
}
float2 f2x2Mulf2(f2x2 m, float2 v)
{
    float2 result;
    result.x = f2Dot(float2(getElem(m, 0, 0), getElem(m, 1, 0)), v);
    result.y = f2Dot(float2(getElem(m, 0, 1), getElem(m, 1, 1)), v);
    return result;
}
f2x2 f2x2MulScalar(f2x2 m, float s)
{
    return f2x2InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 0, 1) * s, getElem(m, 1, 1) * s);
}
float2 f2Mulf2x2(float2 v, f2x2 m)
{
    float2 result;
    result.x = f2Dot(v, getCol(m, 0));
    result.y = f2Dot(v, getCol(m, 1));
    return result;
}
float3 f3x3Mulf3(f3x3 a, float3 v)
{
    float3 result;
    result.x = f3Dot(float3(getElem(a, 0, 0), getElem(a, 1, 0), getElem(a, 2, 0)), v);
    result.y = f3Dot(float3(getElem(a, 0, 1), getElem(a, 1, 1), getElem(a, 2, 1)), v);
    result.z = f3Dot(float3(getElem(a, 0, 2), getElem(a, 1, 2), getElem(a, 2, 2)), v);
    return result;
}
float3 f3Mulf3x3(float3 v, f3x3 m)
{
    float3 result;
    result.x = f3Dot(v, getCol(m, 0));
    result.y = f3Dot(v, getCol(m, 1));
    result.z = f3Dot(v, getCol(m, 2));
    return result;
}
f3x3 f3x3MulScalar(f3x3 m, float s)
{
    return f3x3InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 2, 0) * s, getElem(m, 0, 1) * s, getElem(m, 1, 1) * s,
                        getElem(m, 2, 1) * s, getElem(m, 0, 2) * s, getElem(m, 1, 2) * s, getElem(m, 2, 2) * s);
}
float4 f4x4Mulf4(f4x4 a, float4 v)
{
    float4 result;
    result.x = f4Dot(float4(getElem(a, 0, 0), getElem(a, 1, 0), getElem(a, 2, 0), getElem(a, 3, 0)), v);
    result.y = f4Dot(float4(getElem(a, 0, 1), getElem(a, 1, 1), getElem(a, 2, 1), getElem(a, 3, 1)), v);
    result.z = f4Dot(float4(getElem(a, 0, 2), getElem(a, 1, 2), getElem(a, 2, 2), getElem(a, 3, 2)), v);
    result.w = f4Dot(float4(getElem(a, 0, 3), getElem(a, 1, 3), getElem(a, 2, 3), getElem(a, 3, 3)), v);
    return result;
}
float4 f4Mulf4x4(float4 v, f4x4 m)
{
    float4 result;
    result.x = f4Dot(v, getCol(m, 0));
    result.y = f4Dot(v, getCol(m, 1));
    result.z = f4Dot(v, getCol(m, 2));
    result.w = f4Dot(v, getCol(m, 3));
    return result;
}
f4x4 f4x4MulScalar(f4x4 m, float s)
{
    return f4x4InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 2, 0) * s, getElem(m, 3, 0) * s, getElem(m, 0, 1) * s,
                        getElem(m, 1, 1) * s, getElem(m, 2, 1) * s, getElem(m, 3, 1) * s, getElem(m, 0, 2) * s, getElem(m, 1, 2) * s,
                        getElem(m, 2, 2) * s, getElem(m, 3, 2) * s, getElem(m, 0, 3) * s, getElem(m, 1, 3) * s, getElem(m, 2, 3) * s,
                        getElem(m, 3, 3) * s);
}
f2x2 f2x2Inverse(f2x2 m)
{
    float a = getElem(m, 0, 0);
    float b = getElem(m, 0, 1);
    float c = getElem(m, 1, 0);
    float d = getElem(m, 1, 1);
    float det = a * d - b * c;
    float invDet = 1.0 / det;
    f2x2  inv;
    setCol(inv, float2(d * invDet, -b * invDet), 0);
    setCol(inv, float2(-c * invDet, a * invDet), 1);
    return inv;
}
f3x3 f3x3Inverse(f3x3 m)
{
    float3 tmp0 = f3Cross(getCol(m, 1), getCol(m, 2));
    float3 tmp1 = f3Cross(getCol(m, 2), getCol(m, 0));
    float3 tmp2 = f3Cross(getCol(m, 0), getCol(m, 1));
    float  detInv = (1.0 / f3Dot(getCol(m, 2), tmp2));
    f3x3   result;
    setCol(result, float3((tmp0.x * detInv), (tmp1.x * detInv), (tmp2.x * detInv)), 0);
    setCol(result, float3((tmp0.y * detInv), (tmp1.y * detInv), (tmp2.y * detInv)), 1);
    setCol(result, float3((tmp0.z * detInv), (tmp1.z * detInv), (tmp2.z * detInv)), 2);
    return result;
}
f4x4 f4x4Inverse(f4x4 mat)
{
    float  mA = getElem(mat, 0, 0);
    float  mB = getElem(mat, 0, 1);
    float  mC = getElem(mat, 0, 2);
    float  mD = getElem(mat, 0, 3);
    float  mE = getElem(mat, 1, 0);
    float  mF = getElem(mat, 1, 1);
    float  mG = getElem(mat, 1, 2);
    float  mH = getElem(mat, 1, 3);
    float  mI = getElem(mat, 2, 0);
    float  mJ = getElem(mat, 2, 1);
    float  mK = getElem(mat, 2, 2);
    float  mL = getElem(mat, 2, 3);
    float  mM = getElem(mat, 3, 0);
    float  mN = getElem(mat, 3, 1);
    float  mO = getElem(mat, 3, 2);
    float  mP = getElem(mat, 3, 3);
    float  tmp0 = ((mK * mD) - (mC * mL));
    float  tmp1 = ((mO * mH) - (mG * mP));
    float  tmp2 = ((mB * mK) - (mJ * mC));
    float  tmp3 = ((mF * mO) - (mN * mG));
    float  tmp4 = ((mJ * mD) - (mB * mL));
    float  tmp5 = ((mN * mH) - (mF * mP));
    float4 res0;
    float4 res1;
    float4 res2;
    float4 res3;
    res0.x = ((((mJ * tmp1) - (mL * tmp3)) - (mK * tmp5)));
    res0.y = ((((mN * tmp0) - (mP * tmp2)) - (mO * tmp4)));
    res0.z = ((((mD * tmp3) + (mC * tmp5)) - (mB * tmp1)));
    res0.w = ((((mH * tmp2) + (mG * tmp4)) - (mF * tmp0)));
    float detInv = (1.0 / ((((mA * res0.x) + (mE * res0.y)) + (mI * res0.z)) + (mM * res0.w)));
    res1.x = ((mI * tmp1));
    res1.y = ((mM * tmp0));
    res1.z = ((mA * tmp1));
    res1.w = ((mE * tmp0));
    res3.x = ((mI * tmp3));
    res3.y = ((mM * tmp2));
    res3.z = ((mA * tmp3));
    res3.w = ((mE * tmp2));
    res2.x = ((mI * tmp5));
    res2.y = ((mM * tmp4));
    res2.z = ((mA * tmp5));
    res2.w = ((mE * tmp4));
    tmp0 = ((mI * mB) - (mA * mJ));
    tmp1 = ((mM * mF) - (mE * mN));
    tmp2 = ((mI * mD) - (mA * mL));
    tmp3 = ((mM * mH) - (mE * mP));
    tmp4 = ((mI * mC) - (mA * mK));
    tmp5 = ((mM * mG) - (mE * mO));
    res2.x = ((((mL * tmp1) - (mJ * tmp3)) + res2.x));
    res2.y = ((((mP * tmp0) - (mN * tmp2)) + res2.y));
    res2.z = ((((mB * tmp3) - (mD * tmp1)) - res2.z));
    res2.w = ((((mF * tmp2) - (mH * tmp0)) - res2.w));
    res3.x = ((((mJ * tmp5) - (mK * tmp1)) + res3.x));
    res3.y = ((((mN * tmp4) - (mO * tmp0)) + res3.y));
    res3.z = ((((mC * tmp1) - (mB * tmp5)) - res3.z));
    res3.w = ((((mG * tmp0) - (mF * tmp4)) - res3.w));
    res1.x = ((((mK * tmp3) - (mL * tmp5)) - res1.x));
    res1.y = ((((mO * tmp2) - (mP * tmp4)) - res1.y));
    res1.z = ((((mD * tmp5) - (mC * tmp3)) + res1.z));
    res1.w = ((((mH * tmp4) - (mG * tmp2)) + res1.w));
    f4x4 inv;
    setCol(inv, f4MulScalar(res0, detInv), 0);
    setCol(inv, f4MulScalar(res1, detInv), 1);
    setCol(inv, f4MulScalar(res2, detInv), 2);
    setCol(inv, f4MulScalar(res3, detInv), 3);
    return inv;
}
f3x3 f4x4GetUpperf3x3(f4x4 m4)
{
    f3x3 m3;
    setCol(m3, f4GetXYZ(getCol(m4, 0)), 0);
    setCol(m3, f4GetXYZ(getCol(m4, 1)), 1);
    setCol(m3, f4GetXYZ(getCol(m4, 2)), 2);
    return m3;
}
f4x4 f4x4SetUpperf3x3(f4x4 m4, f3x3 m3)
{
    setCol(m4, float4(getElem(m3, 0, 0), getElem(m3, 0, 1), getElem(m3, 0, 2), getElem(m4, 0, 3)), 0);
    setCol(m4, float4(getElem(m3, 1, 0), getElem(m3, 1, 1), getElem(m3, 1, 2), getElem(m4, 1, 3)), 1);
    setCol(m4, float4(getElem(m3, 2, 0), getElem(m3, 2, 1), getElem(m3, 2, 2), getElem(m4, 2, 3)), 2);
    return m4;
}
float2 f2MulPerElem(float2 vec0, float2 vec1) { return float2((vec0.x * vec1.x), (vec0.y * vec1.y)); }
float2 f2DivPerElem(float2 vec0, float2 vec1) { return float2((vec0.x / vec1.x), (vec0.y / vec1.y)); }
float2 f2RecipPerElem(float2 vec) { return float2((1.0 / vec.x), (1.0 / vec.y)); }
float2 f2SqrtPerElem(float2 vec) { return float2(sqrt(vec.x), sqrt(vec.y)); }
float2 f2RsqrtPerElem(float2 vec) { return float2((1.0 / sqrt(vec.x)), (1.0 / sqrt(vec.y))); }
float2 f2FabsfPerElem(float2 vec) { return float2(fabsf(vec.x), fabsf(vec.y)); }
float2 f2CopySignPerElem(float2 vec0, float2 vec1)
{
    return float2((vec1.x < 0.0) ? -fabsf(vec0.x) : fabsf(vec0.x), (vec1.y < 0.0) ? -fabsf(vec0.y) : fabsf(vec0.y));
}
float2 f2MaxPerElem(float2 vec0, float2 vec1) { return float2((vec0.x > vec1.x) ? vec0.x : vec1.x, (vec0.y > vec1.y) ? vec0.y : vec1.y); }
float  f2MaxElem(float2 vec) { return (vec.x > vec.y) ? vec.x : vec.y; }
float2 f2MinPerElem(float2 vec0, float2 vec1) { return float2((vec0.x < vec1.x) ? vec0.x : vec1.x, (vec0.y < vec1.y) ? vec0.y : vec1.y); }
float  f2MinElem(float2 vec) { return (vec.x < vec.y) ? vec.x : vec.y; }
float  f2Sum(float2 vec) { return vec.x + vec.y; }
float2 f2AbsPerElem(float2 vec) { return float2((vec.x < 0 ? -vec.x : vec.x), (vec.y < 0 ? -vec.y : vec.y)); }
float3 f3MulPerElem(float3 vec0, float3 vec1) { return float3((vec0.x * vec1.x), (vec0.y * vec1.y), (vec0.z * vec1.z)); }
float3 f3DivPerElem(float3 vec0, float3 vec1) { return float3((vec0.x / vec1.x), (vec0.y / vec1.y), (vec0.z / vec1.z)); }
float3 f3RecipPerElem(float3 vec) { return float3((1.0 / vec.x), (1.0 / vec.y), (1.0 / vec.z)); }
float3 f3SqrtPerElem(float3 vec) { return float3(sqrt(vec.x), sqrt(vec.y), sqrt(vec.z)); }
float3 f3RsqrtPerElem(float3 vec) { return float3((1.0 / sqrt(vec.x)), (1.0 / sqrt(vec.y)), (1.0 / sqrt(vec.z))); }
float3 f3FabsfPerElem(float3 vec) { return float3(fabsf(vec.x), fabsf(vec.y), fabsf(vec.z)); }
float3 f3CopySignPerElem(float3 vec0, float3 vec1)
{
    return float3((vec1.x < 0.0) ? -fabsf(vec0.x) : fabsf(vec0.x), (vec1.y < 0.0) ? -fabsf(vec0.y) : fabsf(vec0.y),
                  (vec1.z < 0.0) ? -fabsf(vec0.z) : fabsf(vec0.z));
}
float3 f3MaxPerElem(float3 vec0, float3 vec1)
{
    return float3((vec0.x > vec1.x) ? vec0.x : vec1.x, (vec0.y > vec1.y) ? vec0.y : vec1.y, (vec0.z > vec1.z) ? vec0.z : vec1.z);
}
float f3MaxElem(float3 vec)
{
    float result;
    result = (vec.x > vec.y) ? vec.x : vec.y;
    result = (vec.z > result) ? vec.z : result;
    return result;
}
float3 f3MinPerElem(float3 vec0, float3 vec1)
{
    return float3((vec0.x < vec1.x) ? vec0.x : vec1.x, (vec0.y < vec1.y) ? vec0.y : vec1.y, (vec0.z < vec1.z) ? vec0.z : vec1.z);
}
float f3MinElem(float3 vec)
{
    float result;
    result = (vec.x < vec.y) ? vec.x : vec.y;
    result = (vec.z < result) ? vec.z : result;
    return result;
}
float f3Sum(float3 vec)
{
    float result;
    result = (vec.x + vec.y);
    result = (result + vec.z);
    return result;
}
float3 f3AbsPerElem(float3 vec) { return float3(vec.x < 0 ? -vec.x : vec.x, vec.y < 0 ? -vec.y : vec.y, vec.z < 0 ? -vec.z : vec.z); }
float4 f4MulPerElem(float4 vec0, float4 vec1) { return float4((vec0.x * vec1.x), (vec0.y * vec1.y), (vec0.z * vec1.z), (vec0.w * vec1.w)); }
float4 f4DivPerElem(float4 vec0, float4 vec1) { return float4((vec0.x / vec1.x), (vec0.y / vec1.y), (vec0.z / vec1.z), (vec0.w / vec1.w)); }
float4 f4RecipPerElem(float4 vec) { return float4((1.0 / vec.x), (1.0 / vec.y), (1.0 / vec.z), (1.0 / vec.w)); }
float4 f4SqrtPerElem(float4 vec) { return float4(sqrt(vec.x), sqrt(vec.y), sqrt(vec.z), sqrt(vec.w)); }
float4 f4RsqrtPerElem(float4 vec) { return float4((1.0 / sqrt(vec.x)), (1.0 / sqrt(vec.y)), (1.0 / sqrt(vec.z)), (1.0 / sqrt(vec.w))); }
float4 f4FabsfPerElem(float4 vec) { return float4(fabsf(vec.x), fabsf(vec.y), fabsf(vec.z), fabsf(vec.w)); }
float4 f4CopySignPerElem(float4 vec0, float4 vec1)
{
    return float4((vec1.x < 0.0) ? -fabsf(vec0.x) : fabsf(vec0.x), (vec1.y < 0.0) ? -fabsf(vec0.y) : fabsf(vec0.y),
                  (vec1.z < 0.0) ? -fabsf(vec0.z) : fabsf(vec0.z), (vec1.w < 0.0) ? -fabsf(vec0.w) : fabsf(vec0.w));
}
float4 f4MaxPerElem(float4 vec0, float4 vec1)
{
    return float4((vec0.x > vec1.x) ? vec0.x : vec1.x, (vec0.y > vec1.y) ? vec0.y : vec1.y, (vec0.z > vec1.z) ? vec0.z : vec1.z,
                  (vec0.w > vec1.w) ? vec0.w : vec1.w);
}
float f4MaxElem(float4 vec)
{
    float result;
    result = (vec.x > vec.y) ? vec.x : vec.y;
    result = (vec.z > result) ? vec.z : result;
    result = (vec.w > result) ? vec.w : result;
    return result;
}
float4 f4MinPerElem(float4 vec0, float4 vec1)
{
    return float4((vec0.x < vec1.x) ? vec0.x : vec1.x, (vec0.y < vec1.y) ? vec0.y : vec1.y, (vec0.z < vec1.z) ? vec0.z : vec1.z,
                  (vec0.w < vec1.w) ? vec0.w : vec1.w);
}
float f4MinElem(float4 vec)
{
    float result;
    result = (vec.x < vec.y) ? vec.x : vec.y;
    result = (vec.z < result) ? vec.z : result;
    result = (vec.w < result) ? vec.w : result;
    return result;
}
float f4Sum(float4 vec)
{
    float result;
    result = vec.x + vec.y;
    result = result + vec.z;
    result = result + vec.w;
    return result;
}
float4 f4AbsPerElem(float4 vec)
{
    return float4((vec.x < 0 ? -vec.x : vec.x), (vec.y < 0 ? -vec.y : vec.y), (vec.z < 0 ? -vec.z : vec.z), (vec.w < 0 ? -vec.w : vec.w));
}
int  i2LengthSqr(int2 a) { return a.x * a.x + a.y * a.y; }
int  i3LengthSqr(int3 a) { return a.x * a.x + a.y * a.y + a.z * a.z; }
int  i4LengthSqr(int4 a) { return a.x * a.x + a.y * a.y + a.z * a.z + a.w * a.w; }
int  i2Length(int2 a) { return int(sqrt(float(i2LengthSqr(a)))); }
int  i3Length(int3 a) { return int(sqrt(float(i3LengthSqr(a)))); }
int  i4Length(int4 a) { return int(sqrt(float(i4LengthSqr(a)))); }
int4 cmpEq(float4 a, float4 b) { return int4(-int(a.x == b.x), -int(a.y == b.y), -int(a.z == b.z), -int(a.w == b.w)); }
int4 cmpNotEq(float4 a, float4 b) { return int4(-int(a.x != b.x), -int(a.y != b.y), -int(a.z != b.z), -int(a.w != b.w)); }
int4 cmpLt(float4 a, float4 b) { return int4(-int(a.x < b.x), -int(a.y < b.y), -int(a.z < b.z), -int(a.w < b.w)); }
int4 cmpLe(float4 a, float4 b) { return int4(-int(a.x <= b.x), -int(a.y <= b.y), -int(a.z <= b.z), -int(a.w <= b.w)); }
int4 cmpGt(float4 a, float4 b) { return int4(-int(a.x > b.x), -int(a.y > b.y), -int(a.z > b.z), -int(a.w > b.w)); }
int4 cmpGe(float4 a, float4 b) { return int4(-int(a.x >= b.x), -int(a.y >= b.y), -int(a.z >= b.z), -int(a.w >= b.w)); }
int4 And(int4 _a, int4 _b) { return int4(_a.x & _b.x, _a.y & _b.y, _a.z & _b.z, _a.w & _b.w); }
int4 Or(int4 _a, int4 _b)
{
    int4 ret = int4(_a.x | _b.x, _a.y | _b.y, _a.z | _b.z, _a.w | _b.w);
    return ret;
}
int4 Xor(int4 a, int4 b) { return int4(a.x ^ b.x, a.y ^ b.y, a.z ^ b.z, a.w ^ b.w); }
int4 Not(int4 v) { return int4(~v.x, ~v.y, ~v.z, ~v.w); }
int4 ShiftL(int4 v, int bits) { return int4(v.x << bits, v.y << bits, v.z << bits, v.w << bits); }
int4 ShiftR(int4 v, int bits) { return int4(v.x >> bits, v.y >> bits, v.z >> bits, v.w >> bits); }
int4 i4AbsPerElem(int4 vec)
{
    return int4(vec.x < 0 ? -vec.x : vec.x, vec.y < 0 ? -vec.y : vec.y, vec.z < 0 ? -vec.z : vec.z, vec.w < 0 ? -vec.w : vec.w);
}
uint    u2LengthSqr(uint2 a) { return a.x * a.x + a.y * a.y; }
uint    u3LengthSqr(uint3 a) { return a.x * a.x + a.y * a.y + a.z * a.z; }
uint    u4LengthSqr(uint4 a) { return a.x * a.x + a.y * a.y + a.z * a.z + a.w * a.w; }
uint    u2Length(uint2 a) { return uint(sqrt(float(u2LengthSqr(a)))); }
uint    u3Length(uint3 a) { return uint(sqrt(float(u3LengthSqr(a)))); }
uint    u4Length(uint4 a) { return uint(sqrt(float(u4LengthSqr(a)))); }
double  d2LengthSqr(double2 a) { return a.x * a.x + a.y * a.y; }
double  d3LengthSqr(double3 a) { return a.x * a.x + a.y * a.y + a.z * a.z; }
double  d4LengthSqr(double4 a) { return a.x * a.x + a.y * a.y + a.z * a.z + a.w * a.w; }
double  d2Length(double2 a) { return sqrt(d2LengthSqr(a)); }
double  d3Length(double3 a) { return sqrt(d3LengthSqr(a)); }
double  d4Length(double4 a) { return sqrt(d4LengthSqr(a)); }
double2 d2Normalize(double2 a)
{
    double lenSqr = d2LengthSqr(a);
    if (lenSqr > 0.0)
    {
        double lenInv = 1.0 / sqrt(lenSqr);
        return double2(a.x * lenInv, a.y * lenInv);
    }
    return double2(0.0, 0.0);
}
double3 d3Normalize(double3 a)
{
    double lenSqr = d3LengthSqr(a);
    if (lenSqr > 0.0)
    {
        double lenInv = 1.0 / sqrt(lenSqr);
        return double3(a.x * lenInv, a.y * lenInv, a.z * lenInv);
    }
    return double3(0.0, 0.0, 0.0);
}
double4 d4Normalize(double4 a)
{
    double lenSqr = d4LengthSqr(a);
    if (lenSqr > 0.0)
    {
        double lenInv = 1.0 / sqrt(lenSqr);
        return double4(a.x * lenInv, a.y * lenInv, a.z * lenInv, a.w * lenInv);
    }
    return double4(0.0, 0.0, 0.0, 0.0);
}
double  d2Dot(double2 a, double2 b) { return a.x * b.x + a.y * b.y; }
double  d3Dot(double3 a, double3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
double  d4Dot(double4 a, double4 b) { return a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w; }
double  dLerp(double a, double b, double t) { return a + (b - a) * t; }
double2 d2Lerp(double2 a, double2 b, double t) { return d2Add(a, d2MulScalar(d2Sub(b, a), t)); }
double3 d3Lerp(double3 a, double3 b, double t) { return d3Add(a, d3MulScalar(d3Sub(b, a), t)); }
double4 d4Lerp(double4 a, double4 b, double t) { return d4Add(a, d4MulScalar(d4Sub(b, a), t)); }
double3 d3Cross(double3 a, double3 b)
{
    return double3(((a.y * b.z) - (a.z * b.y)), ((a.z * b.x) - (a.x * b.z)), ((a.x * b.y) - (a.y * b.x)));
}
bool d3IsNormalizedEst(double3 v)
{
    double len = d3Length(v);
    return len >= (1 - 1e-06) && len <= (1 + 1e-06);
}
d2x2 d2x2Identity()
{
    d2x2 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 1, 0, 0);
    return m;
}
d3x3 d3x3Identity()
{
    d3x3 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 2, 2, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 0, 2, 0);
    setElem(m, 1, 0, 0);
    setElem(m, 1, 2, 0);
    setElem(m, 2, 0, 0);
    setElem(m, 2, 1, 0);
    return m;
}
d4x4 d4x4Identity()
{
    d4x4 m;
    setElem(m, 0, 0, 1);
    setElem(m, 1, 1, 1);
    setElem(m, 2, 2, 1);
    setElem(m, 3, 3, 1);
    setElem(m, 0, 1, 0);
    setElem(m, 0, 2, 0);
    setElem(m, 0, 3, 0);
    setElem(m, 1, 0, 0);
    setElem(m, 1, 2, 0);
    setElem(m, 1, 3, 0);
    setElem(m, 2, 0, 0);
    setElem(m, 2, 1, 0);
    setElem(m, 2, 3, 0);
    setElem(m, 3, 0, 0);
    setElem(m, 3, 1, 0);
    setElem(m, 3, 2, 0);
    return m;
}
d2x2 d2x2InitRows(double E00, double E10, double E01, double E11)
{
    d2x2 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    return m;
}
d3x3 d3x3InitRows(double E00, double E10, double E20, double E01, double E11, double E21, double E02, double E12, double E22)
{
    d3x3 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 2, 0, E20);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    setElem(m, 2, 1, E21);
    setElem(m, 0, 2, E02);
    setElem(m, 1, 2, E12);
    setElem(m, 2, 2, E22);
    return m;
}
d4x4 d4x4InitRows(double E00, double E10, double E20, double E30, double E01, double E11, double E21, double E31, double E02, double E12,
                  double E22, double E32, double E03, double E13, double E23, double E33)
{
    d4x4 m;
    setElem(m, 0, 0, E00);
    setElem(m, 1, 0, E10);
    setElem(m, 2, 0, E20);
    setElem(m, 3, 0, E30);
    setElem(m, 0, 1, E01);
    setElem(m, 1, 1, E11);
    setElem(m, 2, 1, E21);
    setElem(m, 3, 1, E31);
    setElem(m, 0, 2, E02);
    setElem(m, 1, 2, E12);
    setElem(m, 2, 2, E22);
    setElem(m, 3, 2, E32);
    setElem(m, 0, 3, E03);
    setElem(m, 1, 3, E13);
    setElem(m, 2, 3, E23);
    setElem(m, 3, 3, E33);
    return m;
}
double d2x2Determinant(d2x2 m) { return getElem(m, 0, 0) * getElem(m, 1, 1) - getElem(m, 1, 0) * getElem(m, 0, 1); }
double d3x3Determinant(d3x3 m)
{
    return getElem(m, 0, 0) * (getElem(m, 1, 1) * getElem(m, 2, 2) - getElem(m, 2, 1) * getElem(m, 1, 2)) -
           getElem(m, 1, 0) * (getElem(m, 0, 1) * getElem(m, 2, 2) - getElem(m, 2, 1) * getElem(m, 0, 2)) +
           getElem(m, 2, 0) * (getElem(m, 0, 1) * getElem(m, 1, 2) - getElem(m, 1, 1) * getElem(m, 0, 2));
}
double d4x4Determinant(d4x4 m)
{
    double det;
    d3x3   mSub;
    setCol(mSub, double3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 0);
    setCol(mSub, double3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 1);
    setCol(mSub, double3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det = getElem(m, 0, 0) * d3x3Determinant(mSub);
    setCol(mSub, double3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, double3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 1);
    setCol(mSub, double3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det -= getElem(m, 1, 0) * d3x3Determinant(mSub);
    setCol(mSub, double3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, double3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 1);
    setCol(mSub, double3(getElem(m, 3, 1), getElem(m, 3, 2), getElem(m, 3, 3)), 2);
    det += getElem(m, 2, 0) * d3x3Determinant(mSub);
    setCol(mSub, double3(getElem(m, 0, 1), getElem(m, 0, 2), getElem(m, 0, 3)), 0);
    setCol(mSub, double3(getElem(m, 1, 1), getElem(m, 1, 2), getElem(m, 1, 3)), 1);
    setCol(mSub, double3(getElem(m, 2, 1), getElem(m, 2, 2), getElem(m, 2, 3)), 2);
    det -= getElem(m, 3, 0) * d3x3Determinant(mSub);
    return det;
}
d2x2 d2x2Transpose(d2x2 m)
{
    d2x2 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    return t;
}
d3x3 d3x3Transpose(d3x3 m)
{
    d3x3 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 2, 2, getElem(m, 2, 2));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 0, 2, getElem(m, 2, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    setElem(t, 1, 2, getElem(m, 2, 1));
    setElem(t, 2, 0, getElem(m, 0, 2));
    setElem(t, 2, 1, getElem(m, 1, 2));
    return t;
}
d4x4 d4x4Transpose(d4x4 m)
{
    d4x4 t;
    setElem(t, 0, 0, getElem(m, 0, 0));
    setElem(t, 1, 1, getElem(m, 1, 1));
    setElem(t, 2, 2, getElem(m, 2, 2));
    setElem(t, 3, 3, getElem(m, 3, 3));
    setElem(t, 0, 1, getElem(m, 1, 0));
    setElem(t, 0, 2, getElem(m, 2, 0));
    setElem(t, 0, 3, getElem(m, 3, 0));
    setElem(t, 1, 0, getElem(m, 0, 1));
    setElem(t, 1, 2, getElem(m, 2, 1));
    setElem(t, 1, 3, getElem(m, 3, 1));
    setElem(t, 2, 0, getElem(m, 0, 2));
    setElem(t, 2, 1, getElem(m, 1, 2));
    setElem(t, 2, 3, getElem(m, 3, 2));
    setElem(t, 3, 0, getElem(m, 0, 3));
    setElem(t, 3, 1, getElem(m, 1, 3));
    setElem(t, 3, 2, getElem(m, 2, 3));
    return t;
}
d2x2 d2x2Mul(d2x2 a, d2x2 b)
{
    d2x2 at = d2x2Transpose(a);
    d2x2 c;
    setElem(c, 0, 0, d2Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, d2Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 1, 0, d2Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, d2Dot(getCol(at, 1), getCol(b, 1)));
    return c;
}
d3x3 d3x3Mul(d3x3 a, d3x3 b)
{
    d3x3 at = d3x3Transpose(a);
    d3x3 c;
    setElem(c, 0, 0, d3Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, d3Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 0, 2, d3Dot(getCol(at, 2), getCol(b, 0)));
    setElem(c, 1, 0, d3Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, d3Dot(getCol(at, 1), getCol(b, 1)));
    setElem(c, 1, 2, d3Dot(getCol(at, 2), getCol(b, 1)));
    setElem(c, 2, 0, d3Dot(getCol(at, 0), getCol(b, 2)));
    setElem(c, 2, 1, d3Dot(getCol(at, 1), getCol(b, 2)));
    setElem(c, 2, 2, d3Dot(getCol(at, 2), getCol(b, 2)));
    return c;
}
d4x4 d4x4Mul(d4x4 a, d4x4 b)
{
    d4x4 at = d4x4Transpose(a);
    d4x4 c;
    setElem(c, 0, 0, d4Dot(getCol(at, 0), getCol(b, 0)));
    setElem(c, 0, 1, d4Dot(getCol(at, 1), getCol(b, 0)));
    setElem(c, 0, 2, d4Dot(getCol(at, 2), getCol(b, 0)));
    setElem(c, 0, 3, d4Dot(getCol(at, 3), getCol(b, 0)));
    setElem(c, 1, 0, d4Dot(getCol(at, 0), getCol(b, 1)));
    setElem(c, 1, 1, d4Dot(getCol(at, 1), getCol(b, 1)));
    setElem(c, 1, 2, d4Dot(getCol(at, 2), getCol(b, 1)));
    setElem(c, 1, 3, d4Dot(getCol(at, 3), getCol(b, 1)));
    setElem(c, 2, 0, d4Dot(getCol(at, 0), getCol(b, 2)));
    setElem(c, 2, 1, d4Dot(getCol(at, 1), getCol(b, 2)));
    setElem(c, 2, 2, d4Dot(getCol(at, 2), getCol(b, 2)));
    setElem(c, 2, 3, d4Dot(getCol(at, 3), getCol(b, 2)));
    setElem(c, 3, 0, d4Dot(getCol(at, 0), getCol(b, 3)));
    setElem(c, 3, 1, d4Dot(getCol(at, 1), getCol(b, 3)));
    setElem(c, 3, 2, d4Dot(getCol(at, 2), getCol(b, 3)));
    setElem(c, 3, 3, d4Dot(getCol(at, 3), getCol(b, 3)));
    return c;
}
double2 d2x2Muld2(d2x2 m, double2 v)
{
    double2 result;
    result.x = d2Dot(double2(getElem(m, 0, 0), getElem(m, 1, 0)), v);
    result.y = d2Dot(double2(getElem(m, 0, 1), getElem(m, 1, 1)), v);
    return result;
}
d2x2 d2x2MulScalar(d2x2 m, double s)
{
    return d2x2InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 0, 1) * s, getElem(m, 1, 1) * s);
}
double2 d2Muld2x2(double2 v, d2x2 m)
{
    double2 result;
    result.x = d2Dot(v, getCol(m, 0));
    result.y = d2Dot(v, getCol(m, 1));
    return result;
}
double3 d3x3Muld3(d3x3 a, double3 v)
{
    double3 result;
    result.x = d3Dot(double3(getElem(a, 0, 0), getElem(a, 1, 0), getElem(a, 2, 0)), v);
    result.y = d3Dot(double3(getElem(a, 0, 1), getElem(a, 1, 1), getElem(a, 2, 1)), v);
    result.z = d3Dot(double3(getElem(a, 0, 2), getElem(a, 1, 2), getElem(a, 2, 2)), v);
    return result;
}
double3 d3Muld3x3(double3 v, d3x3 m)
{
    double3 result;
    result.x = d3Dot(v, getCol(m, 0));
    result.y = d3Dot(v, getCol(m, 1));
    result.z = d3Dot(v, getCol(m, 2));
    return result;
}
d3x3 d3x3MulScalar(d3x3 m, double s)
{
    return d3x3InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 2, 0) * s, getElem(m, 0, 1) * s, getElem(m, 1, 1) * s,
                        getElem(m, 2, 1) * s, getElem(m, 0, 2) * s, getElem(m, 1, 2) * s, getElem(m, 2, 2) * s);
}
double4 d4x4Muld4(d4x4 a, double4 v)
{
    double4 result;
    result.x = d4Dot(double4(getElem(a, 0, 0), getElem(a, 1, 0), getElem(a, 2, 0), getElem(a, 3, 0)), v);
    result.y = d4Dot(double4(getElem(a, 0, 1), getElem(a, 1, 1), getElem(a, 2, 1), getElem(a, 3, 1)), v);
    result.z = d4Dot(double4(getElem(a, 0, 2), getElem(a, 1, 2), getElem(a, 2, 2), getElem(a, 3, 2)), v);
    result.w = d4Dot(double4(getElem(a, 0, 3), getElem(a, 1, 3), getElem(a, 2, 3), getElem(a, 3, 3)), v);
    return result;
}
double4 d4Muld4x4(double4 v, d4x4 m)
{
    double4 result;
    result.x = d4Dot(v, getCol(m, 0));
    result.y = d4Dot(v, getCol(m, 1));
    result.z = d4Dot(v, getCol(m, 2));
    result.w = d4Dot(v, getCol(m, 3));
    return result;
}
d4x4 d4x4MulScalar(d4x4 m, double s)
{
    return d4x4InitRows(getElem(m, 0, 0) * s, getElem(m, 1, 0) * s, getElem(m, 2, 0) * s, getElem(m, 3, 0) * s, getElem(m, 0, 1) * s,
                        getElem(m, 1, 1) * s, getElem(m, 2, 1) * s, getElem(m, 3, 1) * s, getElem(m, 0, 2) * s, getElem(m, 1, 2) * s,
                        getElem(m, 2, 2) * s, getElem(m, 3, 2) * s, getElem(m, 0, 3) * s, getElem(m, 1, 3) * s, getElem(m, 2, 3) * s,
                        getElem(m, 3, 3) * s);
}
d2x2 d2x2Inverse(d2x2 m)
{
    double a = getElem(m, 0, 0);
    double b = getElem(m, 0, 1);
    double c = getElem(m, 1, 0);
    double d = getElem(m, 1, 1);
    double det = a * d - b * c;
    double invDet = 1.0 / det;
    d2x2   inv;
    setCol(inv, double2(d * invDet, -b * invDet), 0);
    setCol(inv, double2(-c * invDet, a * invDet), 1);
    return inv;
}
d3x3 d3x3Inverse(d3x3 m)
{
    double3 tmp0 = d3Cross(getCol(m, 1), getCol(m, 2));
    double3 tmp1 = d3Cross(getCol(m, 2), getCol(m, 0));
    double3 tmp2 = d3Cross(getCol(m, 0), getCol(m, 1));
    double  detInv = (1.0 / d3Dot(getCol(m, 2), tmp2));
    d3x3    result;
    setCol(result, double3((tmp0.x * detInv), (tmp1.x * detInv), (tmp2.x * detInv)), 0);
    setCol(result, double3((tmp0.y * detInv), (tmp1.y * detInv), (tmp2.y * detInv)), 1);
    setCol(result, double3((tmp0.z * detInv), (tmp1.z * detInv), (tmp2.z * detInv)), 2);
    return result;
}
d4x4 d4x4Inverse(d4x4 m)
{
    double  tmp0 = ((getElem(m, 2, 2) * getElem(m, 0, 3)) - (getElem(m, 0, 2) * getElem(m, 2, 3)));
    double  tmp1 = ((getElem(m, 3, 2) * getElem(m, 1, 3)) - (getElem(m, 1, 2) * getElem(m, 3, 3)));
    double  tmp2 = ((getElem(m, 0, 1) * getElem(m, 2, 2)) - (getElem(m, 2, 1) * getElem(m, 0, 2)));
    double  tmp3 = ((getElem(m, 1, 0) * getElem(m, 3, 2)) - (getElem(m, 3, 1) * getElem(m, 1, 2)));
    double  tmp4 = ((getElem(m, 2, 1) * getElem(m, 0, 3)) - (getElem(m, 0, 1) * getElem(m, 2, 3)));
    double  tmp5 = ((getElem(m, 3, 1) * getElem(m, 1, 3)) - (getElem(m, 1, 0) * getElem(m, 3, 3)));
    double4 res0 = double4(getElem(m, 2, 1) * tmp1 - getElem(m, 2, 3) * tmp3 - getElem(m, 2, 2) * tmp5,
                           getElem(m, 3, 1) * tmp0 - getElem(m, 3, 3) * tmp2 - getElem(m, 3, 2) * tmp4,
                           getElem(m, 0, 3) * tmp3 + getElem(m, 0, 2) * tmp5 - getElem(m, 0, 1) * tmp1,
                           getElem(m, 1, 3) * tmp2 + getElem(m, 1, 2) * tmp4 - getElem(m, 1, 0) * tmp0);
    double4 res1 = double4(getElem(m, 2, 0) * tmp1, getElem(m, 3, 0) * tmp0, getElem(m, 0, 0) * tmp1, getElem(m, 1, 0) * tmp0);
    double4 res2 = double4(getElem(m, 2, 0) * tmp5, getElem(m, 3, 0) * tmp4, getElem(m, 0, 0) * tmp5, getElem(m, 1, 0) * tmp4);
    double4 res3 = double4(getElem(m, 2, 0) * tmp3, getElem(m, 3, 0) * tmp2, getElem(m, 0, 0) * tmp3, getElem(m, 1, 0) * tmp2);
    double  detInv =
        (1.0 / ((((getElem(m, 0, 0) * res0.x) + (getElem(m, 1, 0) * res0.y)) + (getElem(m, 2, 0) * res0.z)) + (getElem(m, 3, 0) * res0.w)));
    tmp0 = ((getElem(m, 2, 0) * getElem(m, 0, 1)) - (getElem(m, 0, 0) * getElem(m, 2, 1)));
    tmp1 = ((getElem(m, 3, 0) * getElem(m, 1, 0)) - (getElem(m, 1, 0) * getElem(m, 3, 1)));
    tmp2 = ((getElem(m, 2, 0) * getElem(m, 0, 3)) - (getElem(m, 0, 0) * getElem(m, 2, 3)));
    tmp3 = ((getElem(m, 3, 0) * getElem(m, 1, 3)) - (getElem(m, 1, 0) * getElem(m, 3, 3)));
    tmp4 = ((getElem(m, 2, 0) * getElem(m, 0, 2)) - (getElem(m, 0, 0) * getElem(m, 2, 2)));
    tmp5 = ((getElem(m, 3, 0) * getElem(m, 1, 2)) - (getElem(m, 1, 0) * getElem(m, 3, 2)));
    res2.x = getElem(m, 2, 3) * tmp1 - getElem(m, 2, 1) * tmp3 + res2.x;
    res2.y = getElem(m, 3, 3) * tmp0 - getElem(m, 3, 1) * tmp2 + res2.y;
    res2.z = getElem(m, 0, 1) * tmp3 - getElem(m, 0, 3) * tmp1 - res2.z;
    res2.w = getElem(m, 1, 0) * tmp2 - getElem(m, 1, 3) * tmp0 - res2.w;
    res3.x = getElem(m, 2, 1) * tmp5 - getElem(m, 2, 2) * tmp1 + res3.x;
    res3.y = getElem(m, 3, 1) * tmp4 - getElem(m, 3, 2) * tmp0 + res3.y;
    res3.z = getElem(m, 0, 2) * tmp1 - getElem(m, 0, 1) * tmp5 - res3.z;
    res3.w = getElem(m, 1, 2) * tmp0 - getElem(m, 1, 0) * tmp4 - res3.w;
    res1.x = getElem(m, 2, 2) * tmp3 - getElem(m, 2, 3) * tmp5 - res1.x;
    res1.y = getElem(m, 3, 2) * tmp2 - getElem(m, 3, 3) * tmp4 - res1.y;
    res1.z = getElem(m, 0, 3) * tmp5 - getElem(m, 0, 2) * tmp3 + res1.z;
    res1.w = getElem(m, 1, 3) * tmp4 - getElem(m, 1, 2) * tmp2 + res1.w;
    d4x4 inv;
    setCol(inv, d4MulScalar(res0, detInv), 0);
    setCol(inv, d4MulScalar(res1, detInv), 1);
    setCol(inv, d4MulScalar(res2, detInv), 2);
    setCol(inv, d4MulScalar(res3, detInv), 3);
    return inv;
}
f4x4 f4x4PerspectiveLH(float fovRadians, float aspectInverse, float zNear, float zFar)
{
    float f = tan((3.141592653589793 / 2.0) - (0.5 * fovRadians));
    float rangeInv = (1.0 / (zFar - zNear));
    f4x4  p;
    setCol(p, float4(f, 0.0, 0.0, 0.0), 0);
    setCol(p, float4(0.0, (f / aspectInverse), 0.0, 0.0), 1);
    setCol(p, float4(0.0, 0.0, (zFar * rangeInv), 1.0), 2);
    setCol(p, float4(0.0, 0.0, (-(zNear * zFar) * rangeInv), 0.0), 3);
    return p;
}
f4x4 f4x4PerspectiveRH(float fovRadians, float aspectInverse, float zNear, float zFar)
{
    f4x4   p = f4x4PerspectiveLH(fovRadians, aspectInverse, zNear, zFar);
    float4 col2 = getCol(p, 2);
    setCol(p, -col2, 2);
    return p;
}
f4x4 f4x4PerspectiveLH_ReverseZ(float fovRadians, float aspectInverse, float zNear, float zFar)
{
    f4x4 p = f4x4PerspectiveLH(fovRadians, aspectInverse, zNear, zFar);
    setElem(p, 2, 2, getElem(p, 2, 3) - getElem(p, 2, 2));
    setElem(p, 3, 2, -(getElem(p, 3, 2)));
    return p;
}
f4x4 f4x4PerspectiveLH_AsymmetricFov(float leftDegrees, float rightDegrees, float upDegrees, float downDegrees, float zNear, float zFar,
                                     bool isDegrees)
{
    float leftTan = isDegrees ? tan(leftDegrees * (3.141592653589793 / 180.0)) : tan(leftDegrees);
    float rightTan = isDegrees ? tan(rightDegrees * (3.141592653589793 / 180.0)) : tan(rightDegrees);
    float upTan = isDegrees ? tan(upDegrees * (3.141592653589793 / 180.0)) : tan(upDegrees);
    float downTan = isDegrees ? tan(downDegrees * (3.141592653589793 / 180.0)) : tan(downDegrees);
    float projXScale = 2.0 / (leftTan + rightTan);
    float projXOffset = (leftTan - rightTan) * projXScale * 0.5;
    float projYScale = 2.0 / (upTan + downTan);
    float projYOffset = (upTan - downTan) * projYScale * 0.5;
    float rangeInv = 1.0 / (zFar - zNear);
    f4x4  result;
    setCol(result, float4(projXScale, 0.0, 0.0, 0.0), 0);
    setCol(result, float4(0.0, projYScale, 0.0, 0.0), 1);
    setCol(result, float4(projXOffset, -projYOffset, zFar * rangeInv, 1.0), 2);
    setCol(result, float4(0.0, 0.0, -zNear * zFar * rangeInv, 0.0), 3);
    return result;
}
f4x4 f4x4PerspectiveLH_ReverseZ_AsymmetricFov(float leftDegrees, float rightDegrees, float upDegrees, float downDegrees, float zNear,
                                              float zFar, bool isDegrees)
{
    f4x4   perspMatrix = f4x4PerspectiveLH_AsymmetricFov(leftDegrees, rightDegrees, upDegrees, downDegrees, zNear, zFar, isDegrees);
    float4 col2 = getCol(perspMatrix, 2);
    float4 col3 = getCol(perspMatrix, 3);
    setElem(perspMatrix, 2, 2, col2.w - col2.z);
    setElem(perspMatrix, 3, 2, -col3.z);
    return perspMatrix;
}
f4x4 f4x4OrthographicLH(float left, float right, float bottom, float top, float zNear, float zFar)
{
    return f4x4InitRows(2.0 / (right - left), 0, 0, -(right + left) / (right - left), 0, 2.0 / (top - bottom), 0,
                        -(top + bottom) / (top - bottom), 0, 0, 1.0 / (zFar - zNear), -zNear / (zFar - zNear), 0, 0, 0, 1);
}
f4x4 f4x4OrthographicRH(float left, float right, float bottom, float top, float zNear, float zFar)
{
    f4x4   m = f4x4OrthographicLH(left, right, bottom, top, zNear, zFar);
    float4 col2 = getCol(m, 2);
    setCol(m, -col2, 2);
    return m;
}
f4x4 f4x4OrthographicLH_ReverseZ(float left, float right, float bottom, float top, float zNear, float zFar)
{
    f4x4 m = f4x4OrthographicLH(left, right, bottom, top, zNear, zFar);
    setElem(m, 2, 2, -(getElem(m, 2, 2)));
    setElem(m, 3, 2, -(getElem(m, 3, 2)) * zFar / zNear);
    return m;
}
f4x3 f4x3OrthoInverse(f4x3 m)
{
    f4x3 affineInv;
    setCol(affineInv, float3(getElem(m, 0, 0), getElem(m, 1, 0), getElem(m, 2, 0)), 0);
    setCol(affineInv, float3(getElem(m, 0, 1), getElem(m, 1, 1), getElem(m, 2, 1)), 1);
    setCol(affineInv, float3(getElem(m, 0, 2), getElem(m, 1, 2), getElem(m, 2, 2)), 2);
    float3 a = f3MulScalar(getCol(affineInv, 0), getElem(m, 3, 0));
    float3 b = f3MulScalar(getCol(affineInv, 1), getElem(m, 3, 1));
    float3 c = f3MulScalar(getCol(affineInv, 2), getElem(m, 3, 2));
    float3 x = f3Add(a, f3Add(b, c));
    setCol(affineInv, -x, 3);
    return affineInv;
}
f4x4 f4x4OrthoInverse(f4x4 m)
{
    f4x3 affine;
    setCol(affine, f4GetXYZ(getCol(m, 0)), 0);
    setCol(affine, f4GetXYZ(getCol(m, 1)), 1);
    setCol(affine, f4GetXYZ(getCol(m, 2)), 2);
    setCol(affine, f4GetXYZ(getCol(m, 3)), 3);
    f4x3   affineInv = f4x3OrthoInverse(affine);
    float3 c0 = getCol(affineInv, 0);
    float3 c1 = getCol(affineInv, 1);
    float3 c2 = getCol(affineInv, 2);
    float3 c3 = getCol(affineInv, 3);
    setCol(m, float4(c0.x, c0.y, c0.z, 0.0), 0);
    setCol(m, float4(c1.x, c1.y, c1.z, 0.0), 1);
    setCol(m, float4(c2.x, c2.y, c2.z, 0.0), 2);
    setCol(m, float4(c3.x, c3.y, c3.z, 1.0), 3);
    return m;
}
f4x4 f4x4CubeProjectionLH(float zNear, float zFar)
{
    return f4x4InitRows(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, zFar / (zFar - zNear), (zFar * zNear) / (zNear - zFar), 0, 0, 1, 0);
}
f4x4 f4x4CubeProjectionRH(float zNear, float zFar)
{
    f4x4   m = f4x4CubeProjectionLH(zNear, zFar);
    float4 col2 = getCol(m, 2);
    setCol(m, -col2, 2);
    return m;
}
f4x4 f4x4CubeView(uint side)
{
    uint _POSITIVE_X = 0;
    uint _NEGATIVE_X = 1;
    uint _POSITIVE_Y = 2;
    uint _NEGATIVE_Y = 3;
    uint _POSITIVE_Z = 4;
    if (side == _POSITIVE_X)
        return f4x4InitRows(0, 0, -1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1);
    if (side == _NEGATIVE_X)
        return f4x4InitRows(0, 0, 1, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 1);
    if (side == _POSITIVE_Y)
        return f4x4InitRows(1, 0, 0, 0, 0, 0, -1, 0, 0, 1, 0, 0, 0, 0, 0, 1);
    if (side == _NEGATIVE_Y)
        return f4x4InitRows(1, 0, 0, 0, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1);
    if (side == _POSITIVE_Z)
        return f4x4InitRows(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1);
    else
        return f4x4InitRows(-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1);
}
void f4x4ExtractFrustumClipPlanes(f4x4 vp, inout(float4) rplane, inout(float4) lplane, inout(float4) tplane, inout(float4) bplane,
                                  inout(float4) fplane, inout(float4) nplane, bool normalizePlanes)
{
    lplane = f4Add(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 0), getElem(vp, 1, 0), getElem(vp, 2, 0), getElem(vp, 3, 0)));
    rplane = f4Sub(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 0), getElem(vp, 1, 0), getElem(vp, 2, 0), getElem(vp, 3, 0)));
    bplane = f4Add(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 1), getElem(vp, 1, 1), getElem(vp, 2, 1), getElem(vp, 3, 1)));
    tplane = f4Sub(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 1), getElem(vp, 1, 1), getElem(vp, 2, 1), getElem(vp, 3, 1)));
    nplane = f4Add(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 2), getElem(vp, 1, 2), getElem(vp, 2, 2), getElem(vp, 3, 2)));
    fplane = f4Sub(float4(getElem(vp, 0, 3), getElem(vp, 1, 3), getElem(vp, 2, 3), getElem(vp, 3, 3)),
                   float4(getElem(vp, 0, 2), getElem(vp, 1, 2), getElem(vp, 2, 2), getElem(vp, 3, 2)));
    if (normalizePlanes)
    {
        float lplane_norm = f3Length(lplane.xyz);
        lplane = f4DivScalar(lplane, lplane_norm);
        float rplane_norm = f3Length(rplane.xyz);
        rplane = f4DivScalar(rplane, rplane_norm);
        float bplane_norm = f3Length(bplane.xyz);
        bplane = f4DivScalar(bplane, bplane_norm);
        float tplane_norm = f3Length(tplane.xyz);
        tplane = f4DivScalar(tplane, tplane_norm);
        float nplane_norm = f3Length(nplane.xyz);
        nplane = f4DivScalar(nplane, nplane_norm);
        float fplane_norm = f3Length(fplane.xyz);
        fplane = f4DivScalar(fplane, fplane_norm);
    }
}
f3x3 f3x3RotationZYX(float3 radiansXYZ)
{
    float sX = sin(radiansXYZ.x);
    float cX = cos(radiansXYZ.x);
    float sY = sin(radiansXYZ.y);
    float cY = cos(radiansXYZ.y);
    float sZ = sin(radiansXYZ.z);
    float cZ = cos(radiansXYZ.z);
    float tmp0 = (cZ * sY);
    float tmp1 = (sZ * sY);
    f3x3  r;
    setCol(r, float3((cZ * cY), (sZ * cY), -sY), 0);
    setCol(r, float3(((tmp0 * sX) - (sZ * cX)), ((tmp1 * sX) + (cZ * cX)), (cY * sX)), 1);
    setCol(r, float3(((tmp0 * cX) + (sZ * sX)), ((tmp1 * cX) - (cZ * sX)), (cY * cX)), 2);
    return r;
}
f3x3 f3x3RotationQuat(quat q)
{
    float qx2 = (q.x + q.x);
    float qy2 = (q.y + q.y);
    float qz2 = (q.z + q.z);
    float qxqx2 = (q.x * qx2);
    float qxqy2 = (q.x * qy2);
    float qxqz2 = (q.x * qz2);
    float qxqw2 = (q.w * qx2);
    float qyqy2 = (q.y * qy2);
    float qyqz2 = (q.y * qz2);
    float qyqw2 = (q.w * qy2);
    float qzqz2 = (q.z * qz2);
    float qzqw2 = (q.w * qz2);
    f3x3  r;
    setCol(r, float3(((1.0 - qyqy2) - qzqz2), (qxqy2 + qzqw2), (qxqz2 - qyqw2)), 0);
    setCol(r, float3((qxqy2 - qzqw2), ((1.0 - qxqx2) - qzqz2), (qyqz2 + qxqw2)), 1);
    setCol(r, float3((qxqz2 + qyqw2), (qyqz2 - qxqw2), ((1.0 - qxqx2) - qyqy2)), 2);
    return r;
}
f4x4 f4x4RotationX(float radians)
{
    float s = sin(radians);
    float c = cos(radians);
    f4x4  m;
    setCol(m, float4(1, 0, 0, 0), 0);
    setCol(m, float4(0.0, c, s, 0.0), 1);
    setCol(m, float4(0.0, -s, c, 0.0), 2);
    setCol(m, float4(0, 0, 0, 1), 3);
    return m;
}
f4x4 f4x4RotationY(float radians)
{
    float s = sin(radians);
    float c = cos(radians);
    f4x4  m;
    setCol(m, float4(c, 0.0, -s, 0.0), 0);
    setCol(m, float4(0, 1, 0, 0), 1);
    setCol(m, float4(s, 0.0, c, 0.0), 2);
    setCol(m, float4(0, 0, 0, 1), 3);
    return m;
}
f4x4 f4x4RotationZ(float radians)
{
    float s = sin(radians);
    float c = cos(radians);
    f4x4  m;
    setCol(m, float4(c, s, 0.0, 0.0), 0);
    setCol(m, float4(-s, c, 0.0, 0.0), 1);
    setCol(m, float4(0, 0, 1, 0), 2);
    setCol(m, float4(0, 0, 0, 1), 3);
    return m;
}
f4x4 f4x4Rotation(float radians, float3 unitVec)
{
    float s = sin(radians);
    float c = cos(radians);
    float x = unitVec.x;
    float y = unitVec.y;
    float z = unitVec.z;
    float xy = (x * y);
    float yz = (y * z);
    float zx = (z * x);
    float oneMinusC = (1.0 - c);
    f4x4  m;
    setCol(m, float4((((x * x) * oneMinusC) + c), ((xy * oneMinusC) + (z * s)), ((zx * oneMinusC) - (y * s)), 0.0), 0);
    setCol(m, float4(((xy * oneMinusC) - (z * s)), (((y * y) * oneMinusC) + c), ((yz * oneMinusC) + (x * s)), 0.0), 1);
    setCol(m, float4(((zx * oneMinusC) + (y * s)), ((yz * oneMinusC) - (x * s)), (((z * z) * oneMinusC) + c), 0.0), 2);
    setCol(m, float4(0, 0, 0, 1), 3);
    return m;
}
f4x4 f4x4RotationYX(float radiansY, float radiansX)
{
    float cosX = cos(radiansX);
    float sinX = sin(radiansX);
    float cosY = cos(radiansY);
    float sinY = sin(radiansY);
    return f4x4InitRows(cosY, sinY * sinX, sinY * cosX, 0, 0, cosX, -sinX, 0, -sinY, cosY * sinX, cosY * cosX, 0, 0, 0, 0, 1);
}
f4x4 f4x4RotationXY(float radiansX, float radiansY)
{
    float cosX = cos(radiansX);
    float sinX = sin(radiansX);
    float cosY = cos(radiansY);
    float sinY = sin(radiansY);
    return f4x4InitRows(cosY, 0, sinY, 0, sinX * sinY, cosX, -sinX * cosY, 0, cosX * -sinY, sinX, cosX * cosY, 0, 0, 0, 0, 1);
}
f4x4 f4x4RotationZYX(float3 radiansXYZ)
{
    float sX = sin(radiansXYZ.x);
    float cX = cos(radiansXYZ.x);
    float sY = sin(radiansXYZ.y);
    float cY = cos(radiansXYZ.y);
    float sZ = sin(radiansXYZ.z);
    float cZ = cos(radiansXYZ.z);
    float tmp0 = (cZ * sY);
    float tmp1 = (sZ * sY);
    f4x4  r;
    setCol(r, float4((cZ * cY), (sZ * cY), -sY, 0.0), 0);
    setCol(r, float4(((tmp0 * sX) - (sZ * cX)), ((tmp1 * sX) + (cZ * cX)), (cY * sX), 0.0), 1);
    setCol(r, float4(((tmp0 * cX) + (sZ * sX)), ((tmp1 * cX) - (cZ * sX)), (cY * cX), 0.0), 2);
    setCol(r, float4(0, 0, 0, 1), 3);
    return r;
}
f4x4 f4x4RotationQuat(quat q)
{
    f3x3 r3 = f3x3RotationQuat(q);
    f4x4 r;
    setCol(r, float4(getElem(r3, 0, 0), getElem(r3, 0, 1), getElem(r3, 0, 2), 0.0), 0);
    setCol(r, float4(getElem(r3, 1, 0), getElem(r3, 1, 1), getElem(r3, 1, 2), 0.0), 1);
    setCol(r, float4(getElem(r3, 2, 0), getElem(r3, 2, 1), getElem(r3, 2, 2), 0.0), 2);
    setCol(r, float4(0.0, 0.0, 0.0, 1.0), 3);
    return r;
}
f4x4 f4x4Scale(float3 scale)
{
    f4x4 m;
    setCol(m, float4(scale.x, 0, 0, 0), 0);
    setCol(m, float4(0, scale.y, 0, 0), 1);
    setCol(m, float4(0, 0, scale.z, 0), 2);
    setCol(m, float4(0, 0, 0, 1), 3);
    return m;
}
f4x4 f4x4AppendScale(f4x4 m, float3 scale)
{
    setCol(m, f4MulScalar(getCol(m, 0), scale.x), 0);
    setCol(m, f4MulScalar(getCol(m, 1), scale.y), 1);
    setCol(m, f4MulScalar(getCol(m, 2), scale.z), 2);
    return m;
}
f4x4 f4x4Translation(float3 v) { return f4x4InitRows(1, 0, 0, v.x, 0, 1, 0, v.y, 0, 0, 1, v.z, 0, 0, 0, 1.0); }
f4x4 f4x4SetTranslation(f4x4 m, float3 t)
{
    setElem(m, 3, 0, t.x);
    setElem(m, 3, 1, t.y);
    setElem(m, 3, 2, t.z);
    return m;
}
f4x4 f4x4PrependScale(float3 scaleVec, f4x4 m)
{
    float4 scale4 = float4(scaleVec.x, scaleVec.y, scaleVec.z, 1.0);
    setCol(m, f4MulPerElem(getCol(m, 0), scale4), 0);
    setCol(m, f4MulPerElem(getCol(m, 1), scale4), 1);
    setCol(m, f4MulPerElem(getCol(m, 2), scale4), 2);
    setCol(m, f4MulPerElem(getCol(m, 3), scale4), 3);
    return m;
}
f4x4 f4x4LookAtLH(float3 eyePos, float3 lookAtPos, float3 upVec)
{
    float3 v3Y = f3Normalize(upVec);
    float3 v3Z = f3Normalize(f3Sub(lookAtPos, eyePos));
    float3 v3X = f3Normalize(f3Cross(v3Y, v3Z));
    v3Y = f3Cross(v3Z, v3X);
    f4x4 m4EyeFrame;
    setCol(m4EyeFrame, float4(v3X.x, v3X.y, v3X.z, 0.0), 0);
    setCol(m4EyeFrame, float4(v3Y.x, v3Y.y, v3Y.z, 0.0), 1);
    setCol(m4EyeFrame, float4(v3Z.x, v3Z.y, v3Z.z, 0.0), 2);
    setCol(m4EyeFrame, float4(eyePos.x, eyePos.y, eyePos.z, 0.0), 3);
    return f4x4OrthoInverse(m4EyeFrame);
}
f4x4 f4x4LookAtRH(float3 eyePos, float3 lookAtPos, float3 upVec)
{
    float3 v3Y = f3Normalize(upVec);
    float3 v3Z = f3Normalize(f3Sub(eyePos, lookAtPos));
    float3 v3X = f3Normalize(f3Cross(v3Y, v3Z));
    v3Y = f3Cross(v3Z, v3X);
    f4x4 m4EyeFrame;
    setCol(m4EyeFrame, float4(v3X.x, v3X.y, v3X.z, 0.0), 0);
    setCol(m4EyeFrame, float4(v3Y.x, v3Y.y, v3Y.z, 0.0), 1);
    setCol(m4EyeFrame, float4(v3Z.x, v3Z.y, v3Z.z, 0.0), 2);
    setCol(m4EyeFrame, float4(eyePos.x, eyePos.y, eyePos.z, 0.0), 3);
    return f4x4OrthoInverse(m4EyeFrame);
}
f4x4 f4x4FrustumLH(float left, float right, float bottom, float top, float zNear, float zFar)
{
    float sum_rl = (right + left);
    float sum_tb = (top + bottom);
    float inv_rl = (1.0 / (right - left));
    float inv_tb = (1.0 / (top - bottom));
    float inv_nf = (1.0 / (zNear - zFar));
    float n2 = (zNear + zNear);
    f4x4  m;
    setCol(m, float4((n2 * inv_rl), 0.0, 0.0, 0.0), 0);
    setCol(m, float4(0.0, (n2 * inv_tb), 0.0, 0.0), 1);
    setCol(m, float4((sum_rl * inv_rl), (sum_tb * inv_tb), (zFar * inv_nf), -1.0), 2);
    setCol(m, float4(0.0, 0.0, ((zNear * inv_nf) * zFar), 0.0), 3);
    float4 col2 = getCol(m, 2);
    setCol(m, -col2, 2);
    return m;
}
float3 eulerAngles(f3x3 rotationMatrix)
{
    float r11 = getElem(rotationMatrix, 0, 0);
    float r12 = getElem(rotationMatrix, 0, 1);
    float r13 = getElem(rotationMatrix, 0, 2);
    float r23 = getElem(rotationMatrix, 1, 2);
    float r33 = getElem(rotationMatrix, 2, 2);
    float angleX = atan2(r23, r33);
    float angleY = atan2(-r13, sqrt(r23 * r23 + r33 * r33));
    float angleZ = atan2(r12, r11);
    return float3(angleX, angleY, angleZ);
}
float4 calculateFrustumPlane(f4x4 invMvp, float3 csPlaneNormal, float3 csPlaneTangent, float csPlaneDistance)
{
    float3 csPlaneBitangent = f3Normalize(f3Cross(csPlaneTangent, csPlaneNormal));
    float3 csNormalOffset = f3MulScalar(csPlaneNormal, csPlaneDistance);
    float4 pointA = (f4x4Mulf4(invMvp, f4Fromf3(f3Add(csNormalOffset, csPlaneTangent), 1.0)));
    float4 pointB = (f4x4Mulf4(invMvp, f4Fromf3(csNormalOffset, 1.0)));
    float4 pointC = (f4x4Mulf4(invMvp, f4Fromf3(f3Add(csNormalOffset, csPlaneBitangent), 1.0)));
    pointA = f4DivScalar(pointA, pointA.w);
    pointB = f4DivScalar(pointB, pointB.w);
    pointC = f4DivScalar(pointC, pointC.w);
    float3 dir = f3Normalize(f3Cross(f3Sub(pointB.xyz, pointA.xyz), f3Sub(pointB.xyz, pointC.xyz)));
    float  distance = f3Dot(dir, pointB.xyz);
    float4 plane = f4Fromf3(dir, -distance);
    return plane;
}
float2 frustumPlaneSizeFovX(float fovX, float aspect, float distance)
{
    float2 size;
    size.x = 2.0 * distance * tan(0.5 * fovX);
    size.y = 1.0 / aspect * size.x;
    return size;
}
float2 frustumPlaneSizeFovY(float fovY, float aspect, float distance)
{
    float2 size;
    size.y = 2.0 * distance * tan(0.5 * fovY);
    size.x = aspect * size.y;
    return size;
}
d4x4 d4x4PerspectiveLH(double fovRadians, double aspectInverse, double zNear, double zFar)
{
    double f = double(tan(float(((3.141592653589793 / 2.0) - (0.5 * fovRadians)))));
    double rangeInv = (1.0 / (zFar - zNear));
    d4x4   p;
    setCol(p, double4(f, 0.0, 0.0, 0.0), 0);
    setCol(p, double4(0.0, (f / aspectInverse), 0.0, 0.0), 1);
    setCol(p, double4(0.0, 0.0, (zFar * rangeInv), 1.0), 2);
    setCol(p, double4(0.0, 0.0, (-(zNear * zFar) * rangeInv), 0.0), 3);
    return p;
}
d4x4 d4x4PerspectiveRH(double fovRadians, double aspectInverse, double zNear, double zFar)
{
    d4x4    p = d4x4PerspectiveLH(fovRadians, aspectInverse, zNear, zFar);
    double4 col2 = getCol(p, 2);
    setCol(p, -col2, 2);
    return p;
}
d4x4 d4x4PerspectiveLH_ReverseZ(double fovRadians, double aspectInverse, double zNear, double zFar)
{
    d4x4 p = d4x4PerspectiveLH(fovRadians, aspectInverse, zNear, zFar);
    setElem(p, 2, 2, getElem(p, 2, 3) - getElem(p, 2, 2));
    setElem(p, 3, 2, -(getElem(p, 3, 2)));
    return p;
}
d4x4 d4x4OrthographicLH(double left, double right, double bottom, double top, double zNear, double zFar)
{
    return d4x4InitRows(2.0 / (right - left), 0, 0, -(right + left) / (right - left), 0, 2.0 / (top - bottom), 0,
                        -(top + bottom) / (top - bottom), 0, 0, 1.0 / (zFar - zNear), -zNear / (zFar - zNear), 0, 0, 0, 1);
}
d4x4 d4x4OrthographicRH(double left, double right, double bottom, double top, double zNear, double zFar)
{
    d4x4    m = d4x4OrthographicLH(left, right, bottom, top, zNear, zFar);
    double4 col2 = getCol(m, 2);
    setCol(m, -col2, 2);
    return m;
}
d4x4 d4x4OrthographicLH_ReverseZ(double left, double right, double bottom, double top, double zNear, double zFar)
{
    d4x4 m = d4x4OrthographicLH(left, right, bottom, top, zNear, zFar);
    setElem(m, 2, 2, -(getElem(m, 2, 2)));
    setElem(m, 3, 2, -(getElem(m, 3, 2)) * zFar / zNear);
    return m;
}
d4x4 d4x4CubeProjectionLH(double zNear, double zFar)
{
    return d4x4InitRows(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, zFar / (zFar - zNear), (zFar * zNear) / (zNear - zFar), 0, 0, 1, 0);
}
d4x4 d4x4CubeProjectionRH(double zNear, double zFar)
{
    d4x4    m = d4x4CubeProjectionLH(zNear, zFar);
    double4 col2 = getCol(m, 2);
    setCol(m, -col2, 2);
    return m;
}
d4x4 d4x4CubeView(uint side)
{
    uint _POSITIVE_X = 0;
    uint _NEGATIVE_X = 1;
    uint _POSITIVE_Y = 2;
    uint _NEGATIVE_Y = 3;
    uint _POSITIVE_Z = 4;
    if (side == _POSITIVE_X)
        return d4x4InitRows(0, 0, -1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1);
    if (side == _NEGATIVE_X)
        return d4x4InitRows(0, 0, 1, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 1);
    if (side == _POSITIVE_Y)
        return d4x4InitRows(1, 0, 0, 0, 0, 0, -1, 0, 0, 1, 0, 0, 0, 0, 0, 1);
    if (side == _NEGATIVE_Y)
        return d4x4InitRows(1, 0, 0, 0, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0, 1);
    if (side == _POSITIVE_Z)
        return d4x4InitRows(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1);
    else
        return d4x4InitRows(-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1);
}
d4x3 d4x3OrthoInverse(d4x3 m)
{
    d4x3 affineInv;
    setCol(affineInv, double3(getElem(m, 0, 0), getElem(m, 1, 0), getElem(m, 2, 0)), 0);
    setCol(affineInv, double3(getElem(m, 0, 1), getElem(m, 1, 1), getElem(m, 2, 1)), 1);
    setCol(affineInv, double3(getElem(m, 0, 2), getElem(m, 1, 2), getElem(m, 2, 2)), 2);
    double3 a = d3MulScalar(getCol(affineInv, 0), getElem(m, 3, 0));
    double3 b = d3MulScalar(getCol(affineInv, 1), getElem(m, 3, 1));
    double3 c = d3MulScalar(getCol(affineInv, 2), getElem(m, 3, 2));
    double3 x = d3Add(a, d3Add(b, c));
    setCol(affineInv, -x, 3);
    return affineInv;
}
d4x4 d4x4OrthoInverse(d4x4 m)
{
    d4x3 affine;
    setCol(affine, d4GetXYZ(getCol(m, 0)), 0);
    setCol(affine, d4GetXYZ(getCol(m, 1)), 1);
    setCol(affine, d4GetXYZ(getCol(m, 2)), 2);
    setCol(affine, d4GetXYZ(getCol(m, 3)), 3);
    d4x3    affineInv = d4x3OrthoInverse(affine);
    double3 c0 = getCol(affineInv, 0);
    double3 c1 = getCol(affineInv, 1);
    double3 c2 = getCol(affineInv, 2);
    double3 c3 = getCol(affineInv, 3);
    setCol(m, double4(c0.x, c0.y, c0.z, 0.0), 0);
    setCol(m, double4(c1.x, c1.y, c1.z, 0.0), 1);
    setCol(m, double4(c2.x, c2.y, c2.z, 0.0), 2);
    setCol(m, double4(c3.x, c3.y, c3.z, 1.0), 3);
    return m;
}
d4x4 d4x4LookAtLH(double3 eyePos, double3 lookAtPos, double3 upVec)
{
    double3 v3Y = d3Normalize(upVec);
    double3 v3Z = d3Normalize(d3Sub(lookAtPos, eyePos));
    double3 v3X = d3Normalize(d3Cross(v3Y, v3Z));
    v3Y = d3Cross(v3Z, v3X);
    d4x4 m4EyeFrame;
    setCol(m4EyeFrame, double4(v3X.x, v3X.y, v3X.z, 0.0), 0);
    setCol(m4EyeFrame, double4(v3Y.x, v3Y.y, v3Y.z, 0.0), 1);
    setCol(m4EyeFrame, double4(v3Z.x, v3Z.y, v3Z.z, 0.0), 2);
    setCol(m4EyeFrame, double4(eyePos.x, eyePos.y, eyePos.z, 0.0), 3);
    return d4x4OrthoInverse(m4EyeFrame);
}
d4x4 d4x4LookAtRH(double3 eyePos, double3 lookAtPos, double3 upVec)
{
    double3 v3Y = d3Normalize(upVec);
    double3 v3Z = d3Normalize(d3Sub(eyePos, lookAtPos));
    double3 v3X = d3Normalize(d3Cross(v3Y, v3Z));
    v3Y = d3Cross(v3Z, v3X);
    d4x4 m4EyeFrame;
    setCol(m4EyeFrame, double4(v3X.x, v3X.y, v3X.z, 0.0), 0);
    setCol(m4EyeFrame, double4(v3Y.x, v3Y.y, v3Y.z, 0.0), 1);
    setCol(m4EyeFrame, double4(v3Z.x, v3Z.y, v3Z.z, 0.0), 2);
    setCol(m4EyeFrame, double4(eyePos.x, eyePos.y, eyePos.z, 0.0), 3);
    return d4x4OrthoInverse(m4EyeFrame);
}
f4x4 InverseProjectionMatrixPerspectiveReverseZ(f4x4 proj)
{
    f4x4 ret = proj;
    setElem(ret, 0, 0, 1.0 / getElem(proj, 0, 0));
    setElem(ret, 1, 1, 1.0 / getElem(proj, 1, 1));
    setElem(ret, 2, 2, 0.0);
    setElem(ret, 2, 3, 1.0 / getElem(proj, 3, 2));
    setElem(ret, 3, 2, 1.0);
    setElem(ret, 3, 3, -(getElem(proj, 3, 2)) / getElem(proj, 2, 2));
    return ret;
}
quat quatIdentity() { return quat(0, 0, 0, 1); }
quat quatSlerp(float t, quat uq0, quat uq1)
{
    quat  start;
    float cosAngle = f4Dot(quatTof4(uq0), quatTof4(uq1));
    float scale0;
    float scale1;
    if (cosAngle < 0.0)
    {
        cosAngle = -cosAngle;
        start = (-uq0);
    }
    else
    {
        start = uq0;
    }
    if (cosAngle < 0.999)
    {
        float angle = acosf(cosAngle);
        float recipSinAngle = (1.0 / sin(angle));
        scale0 = (sin(((1.0 - t) * angle)) * recipSinAngle);
        scale1 = (sin((t * angle)) * recipSinAngle);
    }
    else
    {
        scale0 = (1.0 - t);
        scale1 = t;
    }
    return f4ToQuat(f4Add(f4MulScalar(quatTof4(start), scale0), f4MulScalar(quatTof4(uq1), scale1)));
}
quat quatSQuad(float t, quat uq0, quat uq1, quat uq2, quat uq3)
{
    quat tmp0 = quatSlerp(t, uq0, uq3);
    quat tmp1 = quatSlerp(t, uq1, uq2);
    return quatSlerp(((2.0 * t) * (1.0 - t)), tmp0, tmp1);
}
quat quatRotationVectors(float3 unitVec0, float3 unitVec1)
{
    float  cosHalfAngleX2 = sqrt((2.0 * (1.0 + f3Dot(unitVec0, unitVec1))));
    float  recipCosHalfAngleX2 = (1.0 / cosHalfAngleX2);
    float3 xyz = f3MulScalar(f3Cross(unitVec0, unitVec1), recipCosHalfAngleX2);
    return quat(xyz.x, xyz.y, xyz.z, cosHalfAngleX2 * 0.5);
}
quat quatRotationRadians(float radians, float3 unitVec)
{
    float  angle = (radians * 0.5);
    float  s = sin(angle);
    float  c = cos(angle);
    float3 xyz = f3MulScalar(unitVec, s);
    return quat(xyz.x, xyz.y, xyz.z, c);
}
quat quatRotationX(float radians)
{
    float angle = (radians * 0.5);
    float s = sin(angle);
    float c = cos(angle);
    return quat(s, 0.0, 0.0, c);
}
quat quatRotationY(float radians)
{
    float angle = (radians * 0.5);
    float s = sin(angle);
    float c = cos(angle);
    return quat(0.0, s, 0.0, c);
}
quat quatRotationZ(float radians)
{
    float angle = (radians * 0.5);
    float s = sinf(angle);
    float c = cosf(angle);
    return quat(0.0, 0.0, s, c);
}
quat quatFromVectors(float3 from, float3 to)
{
    float tolerance = 1e-06;
    float norm_from_norm_to = f3Dot(from, from) * f3Dot(to, to);
    float x = sqrt(norm_from_norm_to);
    if (x < tolerance)
        return quat(0, 0, 0, 1);
    quat  q;
    float imaginary = f3Dot(from, to);
    float real = x + imaginary;
    if (real < x * tolerance)
    {
        q = fabsf(from.x) > fabsf(from.z) ? quat(-from.y, from.x, 0.0, 0.0) : quat(0.0, -from.z, from.y, 0.0);
    }
    else
    {
        float3 xyz = f3Cross(from, to);
        q = quat(xyz.x, xyz.y, xyz.z, real);
    }
    return f4ToQuat(f4Normalize(quatTof4(q)));
}
quat quatFromAxisCosAngle(float3 axis, float c)
{
    float  half_cos2 = (1.0 + c) * 0.5;
    float  half_sin2 = 1.0 - half_cos2;
    float  halfSin = sqrt(half_sin2);
    float  halfCos = sqrt(half_cos2);
    float3 vec = f3MulScalar(axis, halfSin);
    return quat(vec.x, vec.y, vec.z, halfCos);
}
quat quatFromAxisAngle(float3 axis, float angle_radian)
{
    float  halfAngle = 0.5 * angle_radian;
    float  sinHalf = sin(halfAngle);
    float3 xyz = f3MulScalar(axis.xyz, sinHalf);
    quat   quaternion = quat(xyz.x, xyz.y, xyz.z, cos(halfAngle));
    return quaternion;
}
quat quatFromf3x3(f3x3 m)
{
    float xx = getElem(m, 0, 0);
    float yx = getElem(m, 0, 1);
    float zx = getElem(m, 0, 2);
    float xy = getElem(m, 1, 0);
    float yy = getElem(m, 1, 1);
    float zy = getElem(m, 1, 2);
    float xz = getElem(m, 2, 0);
    float yz = getElem(m, 2, 1);
    float zz = getElem(m, 2, 2);
    float trace = ((xx + yy) + zz);
    bool  negTrace = (trace < 0.0);
    bool  ZgtX = zz > xx;
    bool  ZgtY = zz > yy;
    bool  YgtX = yy > xx;
    bool  largestXorY = (!ZgtX || !ZgtY) && negTrace;
    bool  largestYorZ = (YgtX || ZgtX) && negTrace;
    bool  largestZorX = (ZgtY || !YgtX) && negTrace;
    if (largestXorY)
    {
        zz = -zz;
        xy = -xy;
    }
    if (largestYorZ)
    {
        xx = -xx;
        yz = -yz;
    }
    if (largestZorX)
    {
        yy = -yy;
        zx = -zx;
    }
    float radicand = (((xx + yy) + zz) + 1.0);
    float scale = (0.5 * (1.0 / sqrt(radicand)));
    float tmpx = ((zy - yz) * scale);
    float tmpy = ((xz - zx) * scale);
    float tmpz = ((yx - xy) * scale);
    float tmpw = (radicand * scale);
    float qx = tmpx;
    float qy = tmpy;
    float qz = tmpz;
    float qw = tmpw;
    if (largestXorY)
    {
        qx = tmpw;
        qy = tmpz;
        qz = tmpy;
        qw = tmpx;
    }
    if (largestYorZ)
    {
        tmpx = qx;
        tmpz = qz;
        qx = qy;
        qy = tmpx;
        qz = qw;
        qw = tmpz;
    }
    return quat(qx, qy, qz, qw);
}
float3 quatRotateVector(quat q, float3 v)
{
    float3 qvec = float3(q.x, q.y, q.z);
    float3 uv = f3Cross(qvec, v);
    float3 uuv = f3Cross(qvec, uv);
    uv = f3MulScalar(uv, 2.0 * q.w);
    uuv = f3MulScalar(uuv, 2.0);
    return f3Add(v, f3Add(uv, uuv));
}
quat  quatConj(quat q) { return quat(-q.x, -q.y, -q.z, q.w); }
float quatLengthSquared(quat q) { return q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w; }
quat  quatNormalize(quat q)
{
    quat  qq = q;
    float n = q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w;
    if (n < 1e-10)
    {
        qq.w = 1;
        return qq;
    }
    qq = quatMulScalar(qq, 1.0 / sqrt(n));
    return qq;
}
quat quatFromUnitVectors(float3 u, float3 v)
{
    float  r = 1.0 + f3Dot(u, v);
    float3 n;
    if (r < 1e-07)
    {
        r = 0.0;
        n = fabsf(u.x) > fabsf(u.z) ? float3(-u.y, u.x, 0.0) : float3(0.0, -u.z, u.y);
    }
    else
    {
        n = f3Cross(u, v);
    }
    quat q = quat(n.x, n.y, n.z, r);
    return quatNormalize(q);
}
quat quatInverse(quat q)
{
    quat  con = quatConj(q);
    float d = 1.0 / f4Dot(quatTof4(q), quatTof4(q));
    return f4ToQuat(f4MulScalar(quatTof4(con), d));
}
quat euluerRadToQuat(float3 e)
{
    float cy = cos(e.z * 0.5);
    float sy = sin(e.z * 0.5);
    float cp = cos(e.y * 0.5);
    float sp = sin(e.y * 0.5);
    float cr = cos(e.x * 0.5);
    float sr = sin(e.x * 0.5);
    quat  q;
    q.w = cr * cp * cy + sr * sp * sy;
    q.x = sr * cp * cy - cr * sp * sy;
    q.y = cr * sp * cy + sr * cp * sy;
    q.z = cr * cp * sy - sr * sp * cy;
    return q;
}
float3 quatToEulerRad(quat q)
{
    float qx2 = (q.x + q.x);
    float qy2 = (q.y + q.y);
    float qz2 = (q.z + q.z);
    float qxqx2 = (q.x * qx2);
    float qxqy2 = (q.x * qy2);
    float qxqz2 = (q.x * qz2);
    float qxqw2 = (q.w * qx2);
    float qyqy2 = (q.y * qy2);
    float qyqz2 = (q.y * qz2);
    float qyqw2 = (q.w * qy2);
    float qzqz2 = (q.z * qz2);
    float qzqw2 = (q.w * qz2);
    float r11 = ((1.0 - qyqy2) - qzqz2);
    float r12 = (qxqy2 + qzqw2);
    float r13 = (qxqz2 - qyqw2);
    float r23 = (qyqz2 + qxqw2);
    float r33 = ((1.0 - qxqx2) - qyqy2);
    float angleX = atan2(r23, r33);
    float angleY = atan2(-r13, sqrt(r23 * r23 + r33 * r33));
    float angleZ = atan2(r12, r11);
    return float3(angleX, angleY, angleZ);
}
void aabbTransform(inout(TFAABB) aabb, f4x4 t)
{
    float3 newCorners[8];
    newCorners[0] = float3(aabb.min.x, aabb.max.y, aabb.max.z);
    newCorners[1] = float3(aabb.min.x, aabb.min.y, aabb.max.z);
    newCorners[2] = float3(aabb.max.x, aabb.min.y, aabb.max.z);
    newCorners[3] = float3(aabb.max.x, aabb.max.y, aabb.max.z);
    newCorners[4] = float3(aabb.max.x, aabb.max.y, aabb.min.z);
    newCorners[5] = float3(aabb.max.x, aabb.min.y, aabb.min.z);
    newCorners[6] = float3(aabb.min.x, aabb.min.y, aabb.min.z);
    newCorners[7] = float3(aabb.min.x, aabb.max.y, aabb.min.z);
    aabb.min = float3Aligned(3.402823466e+38, 3.402823466e+38, 3.402823466e+38);
    aabb.max = float3Aligned(-3.402823466e+38, -3.402823466e+38, -3.402823466e+38);
    for (int i = 0; i < 8; i += 1)
    {
        float4 xyzw = (f4x4Mulf4(t, float4(newCorners[i].x, newCorners[i].y, newCorners[i].z, 1.0)));
        newCorners[i] = xyzw.xyz;
        aabb.min = f3LengthSqr(float3(aabb.min.x, aabb.min.y, aabb.min.z)) < f3LengthSqr(newCorners[i])
                       ? aabb.min
                       : float3Aligned(newCorners[i].x, newCorners[i].y, newCorners[i].z);
        aabb.max = f3LengthSqr(float3(aabb.max.x, aabb.max.y, aabb.max.z)) > f3LengthSqr(newCorners[i])
                       ? aabb.max
                       : float3Aligned(newCorners[i].x, newCorners[i].y, newCorners[i].z);
    }
}
float4 makePlaneAsFloat4(float3 normal, float3 origin) { return float4(normal.x, normal.y, normal.z, f3Dot(normal, origin)); }
int    intersectionRayDistPlane(float3 origin, float3 dir, float4 plane, inout(float3) p)
{
    float denom = f3Dot(plane.xyz, dir);
    if (fabsf(denom) > 1.175494351e-38)
    {
        float t = f3Dot(f3Sub(f3MulScalar(plane.xyz, plane.w), origin), plane.xyz) / denom;
        if (t >= 0.0)
        {
            p = f3Add(origin, f3MulScalar(dir, t));
            return 1;
        }
    }
    return 0;
}
float3 projectPointOnPlane(float3 p, float4 plane)
{
    float t = f3Dot(f3Sub(p, f3MulScalar(plane.xyz, plane.w)), plane.xyz);
    return f3Sub(p, f3MulScalar(plane.xyz, t));
}
float closestPointRaySegment(float3 p, float3 d, float3 a, float3 b, inout(float) t, inout(float) s, inout(float3) c1, inout(float3) c2)
{
    float3 m = f3Sub(p, a);
    float3 n = f3Sub(b, a);
    float  md = f3Dot(m, d);
    float  nd = f3Dot(n, d);
    float  nn = f3Dot(n, n);
    float  mn = f3Dot(m, n);
    float  dd = f3Dot(d, d);
    float  denom = dd * nn - nd * nd;
    s = 0.0;
    if (denom != 0.0)
    {
        s = (dd * mn - nd * md) / denom;
        s = clamp(s, 0.0, 1.0);
    }
    t = (nd * s - md) / dd;
    if (t < 0.0)
        t = 0.0;
    c1 = f3Add(p, f3MulScalar(d, t));
    c2 = f3Add(a, f3MulScalar(n, s));
    return f3Dot(f3Sub(c1, c2), f3Sub(c1, c2));
}
int intersectionRayAABB(float3 origin, float3 direction, TFAABB aabb, inout(float3) c)
{
    float3 dirfrac;
    dirfrac.x = 1.0 / direction.x;
    dirfrac.y = 1.0 / direction.y;
    dirfrac.z = 1.0 / direction.z;
    float t1 = (aabb.min.x - origin.x) * dirfrac.x;
    float t2 = (aabb.max.x - origin.x) * dirfrac.x;
    float t3 = (aabb.min.y - origin.y) * dirfrac.y;
    float t4 = (aabb.max.y - origin.y) * dirfrac.y;
    float t5 = (aabb.min.z - origin.z) * dirfrac.z;
    float t6 = (aabb.max.z - origin.z) * dirfrac.z;
    float tmin = max(max(min(t1, t2), min(t3, t4)), min(t5, t6));
    float tmax = min(min(max(t1, t2), max(t3, t4)), max(t5, t6));
    if (tmax < 0)
    {
        return 0;
    }
    if (tmin > tmax)
    {
        return 0;
    }
    c = f3Add(origin, f3MulScalar(direction, tmin));
    return 1;
}
bool IsPointInTriangle(float2 p, float2 a, float2 b, float2 c, inout(float2) baryCoords)
{
    float u = ((b.y - c.y) * (p.x - c.x) + (c.x - b.x) * (p.y - c.y)) / ((b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y));
    float v = ((c.y - a.y) * (p.x - c.x) + (a.x - c.x) * (p.y - c.y)) / ((b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y));
    float w = 1 - u - v;
    baryCoords.x = u;
    baryCoords.y = v;
    return (0 <= u && u <= 1 && 0 <= v && v <= 1 && 0 <= w && w <= 1);
}
float srgbToLinearf(float val)
{
    float threshold = 0.04045;
    if (val <= threshold)
        return val / 12.92;
    return pow((val + 0.055) / 1.055, 2.4);
}
float3 srgbToLinearf3(float3 val) { return float3(srgbToLinearf(val.x), srgbToLinearf(val.y), srgbToLinearf(val.z)); }
float4 srgbToLinearf4(float4 val) { return float4(srgbToLinearf(val.x), srgbToLinearf(val.y), srgbToLinearf(val.z), val.w); }
float  linearToSrgbf(float val)
{
    float threshold = 0.0031308;
    if (val <= threshold)
        return val * 12.92;
    return 1.055 * pow(val, 1.0 / 2.4) - 0.055;
}
float3 linearToSrgbf3(float3 val) { return float3(linearToSrgbf(val.x), linearToSrgbf(val.y), linearToSrgbf(val.z)); }
float4 linearToSrgbf4(float4 val) { return float4(linearToSrgbf(val.x), linearToSrgbf(val.y), linearToSrgbf(val.z), val.w); }
float4 unpackA8B8G8R8(uint color)
{
    return float4(float((color >> 24) & 255) / 255.0, float((color >> 16) & 255) / 255.0, float((color >> 8) & 255) / 255.0,
                  float(color & 255) / 255.0);
}
float4 unpackA8B8G8R8_SRGB(uint color) { return srgbToLinearf4(unpackA8B8G8R8(color)); }
uint   packA8B8G8R8(float4 color)
{
    uint result = 0;
    result |= uint((clamp(color.w, 0.0, 1.0) * 255.0));
    result |= uint((clamp(color.z, 0.0, 1.0) * 255.0)) << 8;
    result |= uint((clamp(color.y, 0.0, 1.0) * 255.0)) << 16;
    result |= uint((clamp(color.x, 0.0, 1.0) * 255.0)) << 24;
    return result;
}
uint packA8B8G8R8_SRGB(float4 color)
{
    color = linearToSrgbf4(color);
    return packA8B8G8R8(color);
}
float4 unpackR8G8B8A8(uint color)
{
    return float4(float(color & 255) / 255.0, float((color & 65280) >> 8) / 255.0, float((color & 16711680) >> 16) / 255.0,
                  float((color & 4278190080) >> 24) / 255.0);
}
float2 unpackR8G8(uint val) { return float2(float(val & 255) / 255.0, float((val & 65280) >> 8) / 255.0); }
uint   packR8G8(float2 val)
{
    uint result = 0;
    result |= uint(clamp(val.x, 0.0, 1.0) * 255.0 + 0.5);
    result |= uint(clamp(val.y, 0.0, 1.0) * 255.0 + 0.5) << 8;
    return result;
}
float4 unpackR8G8B8A8_SRGB(uint color) { return srgbToLinearf4(unpackR8G8B8A8(color)); }
uint   packR8G8B8A8(float4 color)
{
    uint result = 0;
    result |= uint((clamp(color.x, 0.0, 1.0) * 255.0) + 0.5);
    result |= uint((clamp(color.y, 0.0, 1.0) * 255.0) + 0.5) << 8;
    result |= uint((clamp(color.z, 0.0, 1.0) * 255.0) + 0.5) << 16;
    result |= uint((clamp(color.w, 0.0, 1.0) * 255.0) + 0.5) << 24;
    return result;
}
uint packR8G8B8A8_SRGB(float4 color)
{
    color = linearToSrgbf4(color);
    return packR8G8B8A8(color);
}
float3 rgbeToRGB(uint r, uint g, uint b, uint a)
{
    if (a != 0)
    {
        return f3MulScalar(float3(r, g, b), exp(float(a - int(128 + 8))));
    }
    return float3(0, 0, 0);
}
uint rgbToRGBE8(float3 rgb)
{
    float v = max(rgb.x, rgb.y);
    v = max(v, rgb.z);
    if (v < 1e-32)
    {
        return 0;
    }
    else
    {
        int   ex;
        float m = frexp(v, ex) * 256.0 / v;
        uint  r = uint((m * rgb.x));
        uint  g = uint((m * rgb.y));
        uint  b = uint((m * rgb.z));
        uint  e = uint((ex + 128));
        return r | (g << 8) | (b << 16) | (e << 24);
    }
}
uint rgbToRGB9E5(float3 rgb)
{
    float v = max(rgb.x, rgb.y);
    v = max(v, float(rgb.z));
    if (v < 1.52587890625e-05)
    {
        return 0;
    }
    else if (v < 65536)
    {
        int   ex;
        float m = frexp(v, ex) * 512.0 / v;
        uint  r = uint((m * rgb.x));
        uint  g = uint((m * rgb.y));
        uint  b = uint((m * rgb.z));
        uint  e = uint((ex + 15));
        return r | (g << 9) | (b << 18) | (e << 27);
    }
    else
    {
        uint r = (rgb.x < 65536) ? uint((rgb.x * (1.0 / 128.0))) : 511;
        uint g = (rgb.y < 65536) ? uint((rgb.y * (1.0 / 128.0))) : 511;
        uint b = (rgb.z < 65536) ? uint((rgb.z * (1.0 / 128.0))) : 511;
        uint e = 31;
        return r | (g << 9) | (b << 18) | (e << 27);
    }
}
uint  toRGBA(float4 u) { return (int(u.x * 255) << 0) | (int(u.y * 255) << 8) | (int(u.z * 255) << 16) | (int(u.w * 255) << 24); }
uint  toBGRA(float4 u) { return (int(u.z * 255) << 0) | (int(u.y * 255) << 8) | (int(u.x * 255) << 16) | (int(u.w * 255) << 24); }
float degToRad(float degrees) { return (degrees * 3.141592653589793 / 180.0); }
float radToDeg(float radians) { return (radians * 180.0 / 3.141592653589793); }
bool  isPowerOf2(int x) { return (x & (x - 1)) == 0; }
uint  getClosestPowerOfTwo(uint x)
{
    uint i = 1;
    while (i < x)
        i += i;
    if (4 * x < 3 * i)
        i >>= 1;
    return i;
}
uint getUpperPowerOfTwo(uint x)
{
    uint i = 1;
    while (i < x)
        i += i;
    return i;
}
uint getLowerPowerOfTwo(uint x)
{
    uint i = 1;
    while (i <= x)
        i += i;
    return i >> 1;
}
uint round_up(uint value, uint multiple) { return ((value + multiple - 1) / multiple) * multiple; }
uint round_down(uint value, uint multiple) { return value - value % multiple; }
#endif // MATHLIBRARY_H

#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/Shaders.list"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
#line 27 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/fsl_srt.h"
#line 40 "C:/dev/ceuavon_cli/native/shaders/FSL/fsl_srt.h"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/d3d12_srt.h"
#line 41 "C:/dev/ceuavon_cli/native/shaders/FSL/fsl_srt.h"
#line 28 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
#line 155 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"

SamplerState gSamplerPointClamp : register( s0 , space100 ) ;
#line 158 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerPointWrap : register( s1 , space100 ) ;
#line 160 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerBilinearClamp : register( s2 , space100 ) ;
#line 162 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerBilinearWrap : register( s3 , space100 ) ;
#line 164 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerTrilinearClamp : register( s4 , space100 ) ;
#line 166 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerTrilinearWrap : register( s5 , space100 ) ;
#line 168 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerPointMirror : register( s6 , space100 ) ;
#line 170 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerPointBorder : register( s7 , space100 ) ;
#line 172 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerTrilinearMirror : register( s8 , space100 ) ;
#line 174 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerTrilinearBorder : register( s9 , space100 ) ;
#line 176 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"
SamplerState gSamplerAnisotropic : register( s10 , space100 ) ;
#line 179 "C:/dev/ceuavon_cli/native/shaders/FSL/../../../../The-Forge/Common_3/Graphics/FSL/defaults.h"

#line 2 "C:/dev/ceuavon_cli/native/shaders/FSL/Shaders.list"
#line 22 "C:/dev/ceuavon_cli/native/shaders/FSL/Shaders.list"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/Shade.frag.fsl"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/Resources.h.fsl"



STRUCT(SceneData)
{
    float4x4 viewProj;
    float4x4 model;
    float4 screen;
#line 9
};

STRUCT(TriRecord)
{
    float4 normal;
    float4 color;
#line 15
};
#line 17 "C:/dev/ceuavon_cli/native/shaders/FSL/Resources.h.fsl"
#line 1 "C:/dev/ceuavon_cli/native/shaders/FSL/Global.srt.h"
#line 3 "C:/dev/ceuavon_cli/native/shaders/FSL/Global.srt.h"
        Tex2D(float4) gVisibility :  register(t0,space0);
        Buffer(TriRecord) gTriangles :  register(t1,space0);
        SamplerState gPointSampler :  register(s2,space0);
        CBUFFER(SceneData) gScene :  register(b0,space1);
#line 18 "C:/dev/ceuavon_cli/native/shaders/FSL/Resources.h.fsl"
#line 2 "C:/dev/ceuavon_cli/native/shaders/FSL/Shade.frag.fsl"

STRUCT(VSOutput)
{
    DATA(float4, Position, SV_Position);
#line 6
};

[RootSignature( "RootFlags(ALLOW_INPUT_ASSEMBLER_INPUT_LAYOUT)," "DescriptorTable(" "SRV(t0, numDescriptors = unbounded, space = " "3" ", offset = 0)," "CBV(b0, numDescriptors = unbounded, space = " "3" ", offset = 0)," "UAV(u0, numDescriptors = unbounded, space = " "3" ", offset = 0))," "DescriptorTable(" "SRV(t0, numDescriptors = unbounded, space = " "2" ", offset = 0)," "CBV(b0, numDescriptors = unbounded, space = " "2" ", offset = 0)," "UAV(u0, numDescriptors = unbounded, space = " "2" ", offset = 0))," "DescriptorTable(" "SRV(t0, numDescriptors = unbounded, space = " "1" ", offset = 0)," "CBV(b0, numDescriptors = unbounded, space = " "1" ", offset = 0)," "UAV(u0, numDescriptors = unbounded, space = " "1" ", offset = 0))," "DescriptorTable(" "SRV(t0, numDescriptors = unbounded, space = " "0" ", offset = 0)," "CBV(b0, numDescriptors = unbounded, space = " "0" ", offset = 0)," "UAV(u0, numDescriptors = unbounded, space = " "0" ", offset = 0))," "DescriptorTable(" "SAMPLER(s0, numDescriptors = unbounded, space = " "0" ", offset = 0))," "StaticSampler(s0, space = 100," "filter = FILTER_MIN_MAG_MIP_POINT," "addressU = TEXTURE_ADDRESS_CLAMP, addressV = TEXTURE_ADDRESS_CLAMP, addressW = TEXTURE_ADDRESS_CLAMP)," "StaticSampler(s1, space = 100," "filter = FILTER_MIN_MAG_MIP_POINT," "addressU = TEXTURE_ADDRESS_WRAP, addressV = TEXTURE_ADDRESS_WRAP, addressW = TEXTURE_ADDRESS_WRAP)," "StaticSampler(s2, space = 100," "filter = FILTER_MIN_MAG_LINEAR_MIP_POINT," "addressU = TEXTURE_ADDRESS_CLAMP, addressV = TEXTURE_ADDRESS_CLAMP, addressW = TEXTURE_ADDRESS_CLAMP)," "StaticSampler(s3, space = 100," "filter = FILTER_MIN_MAG_LINEAR_MIP_POINT," "addressU = TEXTURE_ADDRESS_WRAP, addressV = TEXTURE_ADDRESS_WRAP, addressW = TEXTURE_ADDRESS_WRAP)," "StaticSampler(s4, space = 100," "filter = FILTER_MIN_MAG_MIP_LINEAR," "addressU = TEXTURE_ADDRESS_CLAMP, addressV = TEXTURE_ADDRESS_CLAMP, addressW = TEXTURE_ADDRESS_CLAMP)," "StaticSampler(s5, space = 100," "filter = FILTER_MIN_MAG_MIP_LINEAR," "addressU = TEXTURE_ADDRESS_WRAP, addressV = TEXTURE_ADDRESS_WRAP, addressW = TEXTURE_ADDRESS_WRAP)," "StaticSampler(s6, space = 100," "filter = FILTER_MIN_MAG_MIP_POINT," "addressU = TEXTURE_ADDRESS_MIRROR, addressV = TEXTURE_ADDRESS_MIRROR, addressW = TEXTURE_ADDRESS_MIRROR)," "StaticSampler(s7, space = 100," "filter = FILTER_MIN_MAG_MIP_POINT, borderColor = STATIC_BORDER_COLOR_TRANSPARENT_BLACK," "addressU = TEXTURE_ADDRESS_BORDER, addressV = TEXTURE_ADDRESS_BORDER, addressW = TEXTURE_ADDRESS_BORDER)," "StaticSampler(s8, space = 100," "filter = FILTER_MIN_MAG_MIP_LINEAR," "addressU = TEXTURE_ADDRESS_MIRROR, addressV = TEXTURE_ADDRESS_MIRROR, addressW = TEXTURE_ADDRESS_MIRROR)," "StaticSampler(s9, space = 100," "filter = FILTER_MIN_MAG_MIP_LINEAR, borderColor = STATIC_BORDER_COLOR_TRANSPARENT_BLACK," "addressU = TEXTURE_ADDRESS_BORDER, addressV = TEXTURE_ADDRESS_BORDER, addressW = TEXTURE_ADDRESS_BORDER)," "StaticSampler(s10, space = 100," "filter = FILTER_ANISOTROPIC, maxAnisotropy = 8," "addressU = TEXTURE_ADDRESS_WRAP, addressV = TEXTURE_ADDRESS_WRAP, addressW = TEXTURE_ADDRESS_WRAP)" )]
float4 PS_MAIN(VSOutput In): SV_TARGET
{
    //INIT_MAIN;
    float4 background = float4(15.0 / 255.0, 16.0 / 255.0, 20.0 / 255.0, 1.0);
    uint2 pixel = uint2(In.Position.xy);
    float4 raw = LoadTex2D(gVisibility, gPointSampler, pixel, 0);
    uint triangleId = uint(round(raw.r * 255.0));
    if (triangleId == 0u)
    {
        return (background);
    }

    TriRecord record = gTriangles[triangleId - 1u];
    float3 normal = normalize(mul(gScene.model, float4(record.normal.xyz, 0.0)).xyz);
    float3 lightDir = normalize(float3(-0.4, 0.82, -0.32));
    float3 lightColor = float3(1.0, 0.97, 0.92);
    float lit = 0.28 + saturate(dot(normal, lightDir));
    return (float4(record.color.rgb * lit * lightColor, 1.0));
}
#line 23 "C:/dev/ceuavon_cli/native/shaders/FSL/Shaders.list"
