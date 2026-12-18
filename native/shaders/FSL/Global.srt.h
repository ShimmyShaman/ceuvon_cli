#pragma once

BEGIN_SRT(SrtData)
    BEGIN_SRT_SET(Persistent)
        DECL_TEXTURE(Persistent, Tex2D(float4), gVisibility)
        DECL_BUFFER(Persistent, Buffer(TriRecord), gTriangles)
        DECL_SAMPLER(Persistent, SamplerState, gPointSampler)
    END_SRT_SET(Persistent)
    BEGIN_SRT_SET(PerFrame)
        DECL_CBUFFER(PerFrame, CBUFFER(SceneData), gScene)
    END_SRT_SET(PerFrame)
END_SRT(SrtData)
