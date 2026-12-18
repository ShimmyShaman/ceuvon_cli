#include "ceuvon_render.h"

#include <stdio.h>
#include <string.h>

#define _CRT_SECURE_NO_WARNINGS

#include "Graphics/Interfaces/IGraphics.h"
#include "Application/Interfaces/IScreenshot.h"
#include "Resources/ResourceLoader/Interfaces/IResourceLoader.h"
#include "Utilities/Interfaces/IFileSystem.h"
#include "Utilities/Interfaces/ILog.h"
#include "Utilities/Log/Log.h"
#include "Utilities/RingBuffer.h"
#include "Graphics/FSL/defaults.h"
#include "shaders/FSL/Global.srt.h"
#include "Utilities/Interfaces/IMemory.h"

static const uint32_t FRAME_COUNT = 2;
static const uint32_t MAX_GUI_VERTICES = 6150;
static const uint32_t CUBE_INDEX_COUNT = 36;

static char g_error[512];

struct SceneDataCPU
{
    float view_proj[16];
    float model[16];
    float screen[4];
};

static TFRenderer*     g_renderer;
static TFQueue*        g_queue;
static TFSwapChain*    g_swap;
static GpuCmdRing      g_ring;
static TFSemaphore*    g_image_acquired[FRAME_COUNT];
static TFDescriptorSet* g_set_persistent;
static TFDescriptorSet* g_set_frame;
static TFShader*       g_visibility_shader;
static TFShader*       g_shade_shader;
static TFShader*       g_gui_shader;
static TFPipeline*     g_visibility_pipeline;
static TFPipeline*     g_shade_pipeline;
static TFPipeline*     g_gui_pipeline;
static TFSampler*      g_sampler;
static TFBuffer*       g_cube_vertices;
static TFBuffer*       g_cube_indices;
static TFBuffer*       g_triangles;
static TFBuffer*       g_scene[FRAME_COUNT];
static TFBuffer*       g_gui[FRAME_COUNT];
static TFRenderTarget* g_visibility;
static TFRenderTarget* g_depth;
static TFWindowHandle  g_window;
static uint32_t        g_width;
static uint32_t        g_height;
static uint32_t        g_frame;
static bool            g_ready;
static bool            g_screenshot;

static void set_error(const char* message)
{
    snprintf(g_error, sizeof(g_error), "%s", message);
}

const char* ceuvon_render_last_error(void) { return g_error; }

struct CubeVertex
{
    float position[3];
};

struct TriRecordCPU
{
    float normal[4];
    float color[4];
};

static void add_face(CubeVertex* vertices, uint16_t* indices, TriRecordCPU* triangles, uint32_t* vertex_count, uint32_t* index_count,
                      uint32_t* triangle_count, const float corners[8][3], const int quad[4], const float normal[3], const float color[3])
{
    uint16_t base = (uint16_t)*vertex_count;
    for (int i = 0; i < 4; ++i)
    {
        const float* corner = corners[quad[i]];
        vertices[*vertex_count].position[0] = corner[0];
        vertices[*vertex_count].position[1] = corner[1];
        vertices[*vertex_count].position[2] = corner[2];
        *vertex_count += 1;
    }
    const uint16_t local[6] = { 0, 1, 2, 0, 2, 3 };
    for (int i = 0; i < 6; ++i)
    {
        indices[*index_count] = base + local[i];
        *index_count += 1;
    }
    for (int i = 0; i < 2; ++i)
    {
        triangles[*triangle_count].normal[0] = normal[0];
        triangles[*triangle_count].normal[1] = normal[1];
        triangles[*triangle_count].normal[2] = normal[2];
        triangles[*triangle_count].normal[3] = 0;
        triangles[*triangle_count].color[0] = color[0];
        triangles[*triangle_count].color[1] = color[1];
        triangles[*triangle_count].color[2] = color[2];
        triangles[*triangle_count].color[3] = 1;
        *triangle_count += 1;
    }
}

static bool create_cube()
{
    const float minv = -0.6f;
    const float maxv = 0.6f;
    const float corners[8][3] = {
        { minv, minv, minv }, { maxv, minv, minv }, { maxv, maxv, minv }, { minv, maxv, minv },
        { minv, minv, maxv }, { maxv, minv, maxv }, { maxv, maxv, maxv }, { minv, maxv, maxv },
    };
    const int quads[6][4] = {
        { 4, 5, 6, 7 }, { 0, 3, 2, 1 }, { 5, 1, 2, 6 }, { 0, 4, 7, 3 }, { 7, 6, 2, 3 }, { 0, 1, 5, 4 },
    };
    const float normals[6][3] = {
        { 0, 0, 1 }, { 0, 0, -1 }, { 1, 0, 0 }, { -1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 },
    };
    const float colors[6][3] = {
        { 0.72f, 0.58f, 0.36f }, { 0.45f, 0.38f, 0.28f }, { 0.62f, 0.44f, 0.30f },
        { 0.36f, 0.42f, 0.34f }, { 0.78f, 0.70f, 0.48f }, { 0.30f, 0.28f, 0.24f },
    };

    CubeVertex    vertices[24];
    uint16_t      indices[36];
    TriRecordCPU triangles[12];
    uint32_t      vertex_count = 0;
    uint32_t      index_count = 0;
    uint32_t      triangle_count = 0;
    for (int face = 0; face < 6; ++face)
    {
        add_face(vertices, indices, triangles, &vertex_count, &index_count, &triangle_count, corners, quads[face], normals[face], colors[face]);
    }

    TFBufferLoadDesc vertices_desc = {};
    vertices_desc.mDesc.mDescriptors = TF_DESCRIPTOR_TYPE_VERTEX_BUFFER;
    vertices_desc.mDesc.mMemoryUsage = TF_RESOURCE_MEMORY_USAGE_GPU_ONLY;
    vertices_desc.mDesc.mSize = sizeof(vertices);
    vertices_desc.pData = vertices;
    vertices_desc.ppBuffer = &g_cube_vertices;
    addResource(&vertices_desc, NULL);

    TFBufferLoadDesc indices_desc = {};
    indices_desc.mDesc.mDescriptors = TF_DESCRIPTOR_TYPE_INDEX_BUFFER;
    indices_desc.mDesc.mMemoryUsage = TF_RESOURCE_MEMORY_USAGE_GPU_ONLY;
    indices_desc.mDesc.mSize = sizeof(indices);
    indices_desc.pData = indices;
    indices_desc.ppBuffer = &g_cube_indices;
    addResource(&indices_desc, NULL);

    TFBufferLoadDesc triangle_desc = {};
    triangle_desc.mDesc.mDescriptors = TF_DESCRIPTOR_TYPE_BUFFER;
    triangle_desc.mDesc.mMemoryUsage = TF_RESOURCE_MEMORY_USAGE_GPU_ONLY;
    triangle_desc.mDesc.mElementCount = 12;
    triangle_desc.mDesc.mStructStride = sizeof(TriRecordCPU);
    triangle_desc.mDesc.mSize = sizeof(triangles);
    triangle_desc.pData = triangles;
    triangle_desc.ppBuffer = &g_triangles;
    addResource(&triangle_desc, NULL);

    TFBufferLoadDesc scene_desc = {};
    scene_desc.mDesc.mDescriptors = TF_DESCRIPTOR_TYPE_UNIFORM_BUFFER;
    scene_desc.mDesc.mMemoryUsage = TF_RESOURCE_MEMORY_USAGE_CPU_TO_GPU;
    scene_desc.mDesc.mFlags = TF_BUFFER_CREATION_FLAG_PERSISTENT_MAP_BIT;
    scene_desc.mDesc.mSize = sizeof(SceneDataCPU);
    for (uint32_t i = 0; i < FRAME_COUNT; ++i)
    {
        scene_desc.ppBuffer = &g_scene[i];
        addResource(&scene_desc, NULL);
    }

    TFBufferLoadDesc gui_desc = {};
    gui_desc.mDesc.mDescriptors = TF_DESCRIPTOR_TYPE_VERTEX_BUFFER;
    gui_desc.mDesc.mMemoryUsage = TF_RESOURCE_MEMORY_USAGE_CPU_TO_GPU;
    gui_desc.mDesc.mFlags = TF_BUFFER_CREATION_FLAG_PERSISTENT_MAP_BIT;
    gui_desc.mDesc.mSize = MAX_GUI_VERTICES * sizeof(CeuvonGuiVertex);
    for (uint32_t i = 0; i < FRAME_COUNT; ++i)
    {
        gui_desc.ppBuffer = &g_gui[i];
        addResource(&gui_desc, NULL);
    }

    waitForAllResourceLoads();
    return g_cube_vertices && g_cube_indices && g_triangles && g_scene[0] && g_gui[0];
}

static bool create_targets()
{
    TFRenderTargetDesc visibility = {};
    visibility.mArraySize = 1;
    visibility.mDepth = 1;
    visibility.mWidth = g_width;
    visibility.mHeight = g_height;
    visibility.mMipLevels = 1;
    visibility.mSampleCount = TF_SAMPLE_COUNT_1;
    visibility.mFormat = TinyImageFormat_R8G8B8A8_UNORM;
    visibility.mStartState = TF_RESOURCE_STATE_SHADER_RESOURCE;
    visibility.mDescriptors = TF_DESCRIPTOR_TYPE_TEXTURE;
    visibility.mClearValue.r = 0;
    visibility.mClearValue.g = 0;
    visibility.mClearValue.b = 0;
    visibility.mClearValue.a = 1;
    visibility.pName = "Visibility";
    addRenderTarget(g_renderer, &visibility, &g_visibility);

    TFRenderTargetDesc depth = {};
    depth.mArraySize = 1;
    depth.mDepth = 1;
    depth.mWidth = g_width;
    depth.mHeight = g_height;
    depth.mMipLevels = 1;
    depth.mSampleCount = TF_SAMPLE_COUNT_1;
    depth.mFormat = TinyImageFormat_D32_SFLOAT;
    depth.mStartState = TF_RESOURCE_STATE_DEPTH_WRITE;
    depth.mClearValue.depth = 1;
    depth.pName = "Depth";
    addRenderTarget(g_renderer, &depth, &g_depth);
    return g_visibility && g_depth;
}

static void destroy_targets()
{
    if (g_depth)
    {
        removeRenderTarget(g_renderer, g_depth);
        g_depth = NULL;
    }
    if (g_visibility)
    {
        removeRenderTarget(g_renderer, g_visibility);
        g_visibility = NULL;
    }
}

static bool create_swapchain()
{
    TFSwapChainDesc desc = {};
    desc.mWindowHandle = g_window;
    desc.mPresentQueueCount = 1;
    desc.ppPresentQueues = &g_queue;
    desc.mWidth = g_width;
    desc.mHeight = g_height;
    desc.mImageCount = getRecommendedSwapchainImageCount(g_renderer, &g_window);
    desc.mColorFormat = getSupportedSwapchainFormat(g_renderer, &desc, TF_COLOR_SPACE_SDR_SRGB);
    desc.mColorSpace = TF_COLOR_SPACE_SDR_SRGB;
    desc.mEnableVsync = false;
    addSwapChain(g_renderer, &desc, &g_swap);
    return g_swap != NULL;
}

static TFVertexLayout cube_layout()
{
    TFVertexLayout layout = {};
    layout.mBindingCount = 1;
    layout.mBindings[0].mStride = sizeof(CubeVertex);
    layout.mAttribCount = 1;
    layout.mAttribs[0].mSemantic = TF_SEMANTIC_POSITION;
    layout.mAttribs[0].mFormat = TinyImageFormat_R32G32B32_SFLOAT;
    layout.mAttribs[0].mBinding = 0;
    layout.mAttribs[0].mLocation = 0;
    layout.mAttribs[0].mOffset = 0;
    return layout;
}

static TFVertexLayout gui_layout()
{
    TFVertexLayout layout = {};
    layout.mBindingCount = 1;
    layout.mBindings[0].mStride = sizeof(CeuvonGuiVertex);
    layout.mAttribCount = 2;
    layout.mAttribs[0].mSemantic = TF_SEMANTIC_POSITION;
    layout.mAttribs[0].mFormat = TinyImageFormat_R32G32_SFLOAT;
    layout.mAttribs[0].mBinding = 0;
    layout.mAttribs[0].mLocation = 0;
    layout.mAttribs[0].mOffset = 0;
    layout.mAttribs[1].mSemantic = TF_SEMANTIC_COLOR;
    layout.mAttribs[1].mFormat = TinyImageFormat_R32G32B32A32_SFLOAT;
    layout.mAttribs[1].mBinding = 0;
    layout.mAttribs[1].mLocation = 1;
    layout.mAttribs[1].mOffset = sizeof(float) * 2;
    return layout;
}

static bool create_pipelines()
{
    TFShaderLoadDesc visibility = {};
    visibility.mVert.pFileName = "visibility.vert";
    visibility.mFrag.pFileName = "visibility.frag";
    addShader(g_renderer, &visibility, &g_visibility_shader);

    TFShaderLoadDesc shade = {};
    shade.mVert.pFileName = "shade.vert";
    shade.mFrag.pFileName = "shade.frag";
    addShader(g_renderer, &shade, &g_shade_shader);

    TFShaderLoadDesc gui = {};
    gui.mVert.pFileName = "gui.vert";
    gui.mFrag.pFileName = "gui.frag";
    addShader(g_renderer, &gui, &g_gui_shader);
    if (!g_visibility_shader || !g_shade_shader || !g_gui_shader)
    {
        set_error("Failed to load FSL shaders from CompiledShaders");
        return false;
    }

    TFRasterizerStateDesc raster = {};
    raster.mCullMode = TF_CULL_MODE_BACK;
    raster.mFrontFace = TF_FRONT_FACE_CCW;

    TFRasterizerStateDesc none = {};
    none.mCullMode = TF_CULL_MODE_NONE;

    TFDepthStateDesc depth = {};
    depth.mDepthTest = true;
    depth.mDepthWrite = true;
    depth.mDepthFunc = TF_CMP_LEQUAL;

    TFVertexLayout cube = cube_layout();
    TinyImageFormat visibility_format = g_visibility->mFormat;
    TFPipelineDesc desc = {};
    desc.mType = TF_PIPELINE_TYPE_GRAPHICS;
    PIPELINE_LAYOUT_DESC(desc, SRT_LAYOUT_DESC(SrtData, Persistent), SRT_LAYOUT_DESC(SrtData, PerFrame), NULL, NULL);
    desc.mGraphicsDesc.mPrimitiveTopo = TF_PRIMITIVE_TOPO_TRI_LIST;
    desc.mGraphicsDesc.mRenderTargetCount = 1;
    desc.mGraphicsDesc.pColorFormats = &visibility_format;
    desc.mGraphicsDesc.mSampleCount = TF_SAMPLE_COUNT_1;
    desc.mGraphicsDesc.mDepthStencilFormat = g_depth->mFormat;
    desc.mGraphicsDesc.pDepthState = &depth;
    desc.mGraphicsDesc.pRasterizerState = &raster;
    desc.mGraphicsDesc.pShaderProgram = g_visibility_shader;
    desc.mGraphicsDesc.pVertexLayout = &cube;
    addPipeline(g_renderer, &desc, &g_visibility_pipeline);

    TinyImageFormat swap_format = g_swap->ppRenderTargets[0]->mFormat;
    desc.mGraphicsDesc.pColorFormats = &swap_format;
    desc.mGraphicsDesc.mDepthStencilFormat = TinyImageFormat_UNDEFINED;
    desc.mGraphicsDesc.pDepthState = NULL;
    desc.mGraphicsDesc.pRasterizerState = &none;
    desc.mGraphicsDesc.pShaderProgram = g_shade_shader;
    desc.mGraphicsDesc.pVertexLayout = NULL;
    addPipeline(g_renderer, &desc, &g_shade_pipeline);

    TFBlendStateDesc blend = {};
    blend.mSrcFactors[0] = TF_BC_SRC_ALPHA;
    blend.mDstFactors[0] = TF_BC_ONE_MINUS_SRC_ALPHA;
    blend.mSrcAlphaFactors[0] = TF_BC_ONE;
    blend.mDstAlphaFactors[0] = TF_BC_ONE_MINUS_SRC_ALPHA;
    blend.mBlendModes[0] = TF_BM_ADD;
    blend.mBlendAlphaModes[0] = TF_BM_ADD;
    blend.mColorWriteMasks[0] = TF_COLOR_MASK_ALL;
    blend.mRenderTargetMask = TF_BLEND_STATE_TARGET_0;
    TFVertexLayout gui_vertices = gui_layout();
    desc.mGraphicsDesc.pBlendState = &blend;
    desc.mGraphicsDesc.pShaderProgram = g_gui_shader;
    desc.mGraphicsDesc.pVertexLayout = &gui_vertices;
    addPipeline(g_renderer, &desc, &g_gui_pipeline);
    return g_visibility_pipeline && g_shade_pipeline && g_gui_pipeline;
}

static void bind_descriptors()
{
    TFDescriptorData persistent[3] = {};
    persistent[0].mIndex = SRT_RES_IDX(SrtData, Persistent, gVisibility);
    persistent[0].ppTextures = &g_visibility->pTexture;
    persistent[1].mIndex = SRT_RES_IDX(SrtData, Persistent, gTriangles);
    persistent[1].ppBuffers = &g_triangles;
    persistent[2].mIndex = SRT_RES_IDX(SrtData, Persistent, gPointSampler);
    persistent[2].ppSamplers = &g_sampler;
    updateDescriptorSet(g_renderer, 0, g_set_persistent, 3, persistent);

    for (uint32_t i = 0; i < FRAME_COUNT; ++i)
    {
        TFDescriptorData frame = {};
        frame.mIndex = SRT_RES_IDX(SrtData, PerFrame, gScene);
        frame.ppBuffers = &g_scene[i];
        updateDescriptorSet(g_renderer, i, g_set_frame, 1, &frame);
    }
}

int ceuvon_render_init(void* hwnd, uint32_t width, uint32_t height)
{
    g_error[0] = 0;
    if (!hwnd || width == 0 || height == 0)
    {
        set_error("The Forge renderer needs a window and a non-zero size");
        return 0;
    }
    if (!initMemAlloc("ceuvon"))
    {
        set_error("initMemAlloc failed");
        return 0;
    }
    TFFileSystemInitDesc fs = {};
    fs.pAppName = "ceuvon";
    if (!initFileSystem(&fs))
    {
        set_error("initFileSystem failed. PathStatement.txt must be next to the executable");
        return 0;
    }
    initLog("ceuvon", (LogLevel)(eINFO | eWARNING | eERROR));
    // The Forge release libraries still hit asserts. Leave them non-interactive so a missing
    // unit-test file does not break into the debugger.
    _EnableInteractiveMode(false);

    g_window.type = TF_WINDOW_HANDLE_TYPE_WIN32;
    g_window.window = (HWND)hwnd;
    g_width = width;
    g_height = height;

    TFRendererDesc settings = {};
    initGPUConfig(settings.pExtendedSettings);
    initRenderer("ceuvon", &settings, &g_renderer);
    if (!g_renderer)
    {
        set_error(getUnsupportedGPUMsg() ? getUnsupportedGPUMsg() : "initRenderer failed");
        return 0;
    }
    setGPUConfig(g_renderer->pContext->mGpus, g_renderer->pContext->mGpuCount, (uint32_t)(g_renderer->pGpu - g_renderer->pContext->mGpus),
                 settings.pExtendedSettings);

    TFQueueDesc queue = {};
    queue.mType = TF_QUEUE_TYPE_GRAPHICS;
    initQueue(g_renderer, &queue, &g_queue);

    GpuCmdRingDesc ring = {};
    ring.pQueue = g_queue;
    ring.mPoolCount = FRAME_COUNT;
    ring.mCmdPerPoolCount = 1;
    ring.mAddSyncPrimitives = true;
    initGpuCmdRing(g_renderer, &ring, &g_ring);
    for (uint32_t i = 0; i < FRAME_COUNT; ++i)
        initSemaphore(g_renderer, &g_image_acquired[i]);

    initResourceLoaderInterface(g_renderer);

    TFRootSignatureDesc rootsig = {};
    INIT_RS_DESC(rootsig, "default.rootsig", "compute.rootsig");
    initRootSignature(g_renderer, &rootsig);
    // Present checks the unit-test screenshot capturer. It stays idle; nothing requests a capture.
    initScreenshotCapturer(g_renderer, g_queue, "ceuvon");
    g_screenshot = true;

    TFSamplerDesc sampler = { TF_FILTER_NEAREST, TF_FILTER_NEAREST, TF_MIPMAP_MODE_NEAREST, TF_ADDRESS_MODE_CLAMP_TO_EDGE,
                              TF_ADDRESS_MODE_CLAMP_TO_EDGE, TF_ADDRESS_MODE_CLAMP_TO_EDGE };
    addSampler(g_renderer, &sampler, &g_sampler);

    if (!create_cube() || !create_swapchain() || !create_targets())
    {
        set_error("Failed to create Forge buffers, swapchain, or visibility targets");
        return 0;
    }

    TFDescriptorSetDesc persistent = SRT_SET_DESC(SrtData, Persistent, 1, 0);
    addDescriptorSet(g_renderer, &persistent, &g_set_persistent);
    TFDescriptorSetDesc per_frame = SRT_SET_DESC(SrtData, PerFrame, FRAME_COUNT, 0);
    addDescriptorSet(g_renderer, &per_frame, &g_set_frame);

    if (!create_pipelines())
        return 0;
    bind_descriptors();
    g_ready = true;
    return 1;
}

static void resize_targets(uint32_t width, uint32_t height)
{
    waitQueueIdle(g_queue);
    removePipeline(g_renderer, g_gui_pipeline);
    removePipeline(g_renderer, g_shade_pipeline);
    removePipeline(g_renderer, g_visibility_pipeline);
    g_gui_pipeline = NULL;
    g_shade_pipeline = NULL;
    g_visibility_pipeline = NULL;
    removeSwapChain(g_renderer, g_swap);
    g_swap = NULL;
    destroy_targets();
    g_width = width;
    g_height = height;
    create_swapchain();
    create_targets();
    create_pipelines();
    bind_descriptors();
}

int ceuvon_render_frame(const float view_proj[16], const float model[16], const CeuvonGuiVertex* gui_vertices, uint32_t gui_vertex_count,
                        uint32_t width, uint32_t height)
{
    if (!g_ready || !view_proj || !model || width == 0 || height == 0)
        return 0;
    if (gui_vertex_count > MAX_GUI_VERTICES)
    {
        set_error("GUI vertex buffer is too small for this frame");
        return 0;
    }
    if (width != g_width || height != g_height)
        resize_targets(width, height);
    if (!g_swap || !g_visibility || !g_depth)
        return 0;

    uint32_t image = 0;
    acquireNextImage(g_renderer, g_swap, g_image_acquired[g_frame], NULL, &image);
    GpuCmdRingElement elem = getNextGpuCmdRingElement(&g_ring, true, 1);
    TFFenceStatus     status;
    getFenceStatus(g_renderer, elem.pFence, &status);
    if (status == TF_FENCE_STATUS_INCOMPLETE)
        waitForFences(g_renderer, 1, &elem.pFence);

    SceneDataCPU scene = {};
    memcpy(scene.view_proj, view_proj, sizeof(scene.view_proj));
    memcpy(scene.model, model, sizeof(scene.model));
    scene.screen[0] = (float)width;
    scene.screen[1] = (float)height;
    TFBufferUpdateDesc scene_update = { g_scene[g_frame] };
    beginUpdateResource(&scene_update);
    memcpy(scene_update.pMappedData, &scene, sizeof(scene));
    endUpdateResource(&scene_update);

    if (gui_vertex_count > 0 && gui_vertices)
    {
        TFBufferUpdateDesc gui_update = { g_gui[g_frame] };
        beginUpdateResource(&gui_update);
        memcpy(gui_update.pMappedData, gui_vertices, gui_vertex_count * sizeof(CeuvonGuiVertex));
        endUpdateResource(&gui_update);
    }

    resetCmdPool(g_renderer, elem.pCmdPool);
    TFCmd* cmd = elem.pCmds[0];
    beginCmd(cmd);
    cmdBindDescriptorSet(cmd, 0, g_set_persistent);
    cmdBindDescriptorSet(cmd, g_frame, g_set_frame);

    TFRenderTarget* swap_target = g_swap->ppRenderTargets[image];
    TFRenderTargetBarrier to_draw[] = { { swap_target, TF_RESOURCE_STATE_PRESENT, TF_RESOURCE_STATE_RENDER_TARGET } };
    cmdResourceBarrier(cmd, 0, NULL, 0, NULL, 1, to_draw);

    // Hardware visibility pass. The cube is rigid, so its vertices are uploaded once.
    // Animated units will compute-pre-skin into this same vertex buffer before the draw.
    TFRenderTargetBarrier visibility_to_draw[] = {
        { g_visibility, TF_RESOURCE_STATE_SHADER_RESOURCE, TF_RESOURCE_STATE_RENDER_TARGET }
    };
    cmdResourceBarrier(cmd, 0, NULL, 0, NULL, 1, visibility_to_draw);

    TFBindRenderTargetsDesc visibility_pass = {};
    visibility_pass.mRenderTargetCount = 1;
    visibility_pass.mRenderTargets[0] = { g_visibility, TF_LOAD_ACTION_CLEAR };
    visibility_pass.mDepthStencil = { g_depth, TF_LOAD_ACTION_CLEAR };
    cmdBindRenderTargets(cmd, &visibility_pass);
    cmdSetViewport(cmd, 0, 0, (float)g_width, (float)g_height, 0, 1);
    cmdSetScissor(cmd, 0, 0, g_width, g_height);
    uint32_t cube_stride = sizeof(CubeVertex);
    cmdBindPipeline(cmd, g_visibility_pipeline);
    cmdBindVertexBuffer(cmd, 1, &g_cube_vertices, &cube_stride, NULL);
    cmdBindIndexBuffer(cmd, g_cube_indices, TF_INDEX_TYPE_UINT16, 0);
    cmdDrawIndexed(cmd, CUBE_INDEX_COUNT, 0, 0);
    cmdBindRenderTargets(cmd, NULL);

    TFRenderTargetBarrier visibility_to_read[] = {
        { g_visibility, TF_RESOURCE_STATE_RENDER_TARGET, TF_RESOURCE_STATE_SHADER_RESOURCE }
    };
    cmdResourceBarrier(cmd, 0, NULL, 0, NULL, 1, visibility_to_read);

    TFBindRenderTargetsDesc shade_pass = {};
    shade_pass.mRenderTargetCount = 1;
    shade_pass.mRenderTargets[0] = { swap_target, TF_LOAD_ACTION_DONTCARE };
    cmdBindRenderTargets(cmd, &shade_pass);
    cmdSetViewport(cmd, 0, 0, (float)width, (float)height, 0, 1);
    cmdSetScissor(cmd, 0, 0, width, height);
    cmdBindPipeline(cmd, g_shade_pipeline);
    cmdDraw(cmd, 3, 0);

    if (gui_vertex_count > 0)
    {
        uint32_t gui_stride = sizeof(CeuvonGuiVertex);
        cmdBindPipeline(cmd, g_gui_pipeline);
        cmdBindVertexBuffer(cmd, 1, &g_gui[g_frame], &gui_stride, NULL);
        cmdDraw(cmd, gui_vertex_count, 0);
    }
    cmdBindRenderTargets(cmd, NULL);

    TFRenderTargetBarrier to_present[] = { { swap_target, TF_RESOURCE_STATE_RENDER_TARGET, TF_RESOURCE_STATE_PRESENT } };
    cmdResourceBarrier(cmd, 0, NULL, 0, NULL, 1, to_present);
    endCmd(cmd);

    FlushResourceUpdateDesc flush = {};
    flushResourceUpdates(&flush);
    TFSemaphore*          waits[2] = { flush.pOutSubmittedSemaphore, g_image_acquired[g_frame] };
    TFQueueSubmitDesc     submit = {};
    submit.mCmdCount = 1;
    submit.ppCmds = &cmd;
    submit.mWaitSemaphoreCount = 2;
    submit.ppWaitSemaphores = waits;
    submit.mSignalSemaphoreCount = 1;
    submit.ppSignalSemaphores = &elem.pSemaphore;
    submit.pSignalFence = elem.pFence;
    queueSubmit(g_queue, &submit);

    TFQueuePresentDesc present = {};
    present.mIndex = (uint8_t)image;
    present.mWaitSemaphoreCount = 1;
    present.ppWaitSemaphores = &elem.pSemaphore;
    present.pSwapChain = g_swap;
    present.mSubmitDone = true;
    queuePresent(g_queue, &present);

    g_frame = (g_frame + 1) % FRAME_COUNT;
    return 1;
}

void ceuvon_render_shutdown(void)
{
    if (!g_renderer)
        return;
    if (g_queue)
        waitQueueIdle(g_queue);
    if (g_screenshot)
    {
        exitScreenshotCapturer();
        g_screenshot = false;
    }
    if (g_gui_pipeline)
        removePipeline(g_renderer, g_gui_pipeline);
    if (g_shade_pipeline)
        removePipeline(g_renderer, g_shade_pipeline);
    if (g_visibility_pipeline)
        removePipeline(g_renderer, g_visibility_pipeline);
    if (g_gui_shader)
        removeShader(g_renderer, g_gui_shader);
    if (g_shade_shader)
        removeShader(g_renderer, g_shade_shader);
    if (g_visibility_shader)
        removeShader(g_renderer, g_visibility_shader);
    if (g_set_frame)
        removeDescriptorSet(g_renderer, g_set_frame);
    if (g_set_persistent)
        removeDescriptorSet(g_renderer, g_set_persistent);
    if (g_swap)
        removeSwapChain(g_renderer, g_swap);
    destroy_targets();
    if (g_sampler)
        removeSampler(g_renderer, g_sampler);
    for (uint32_t i = 0; i < FRAME_COUNT; ++i)
    {
        if (g_gui[i])
            removeResource(g_gui[i]);
        if (g_scene[i])
            removeResource(g_scene[i]);
        if (g_image_acquired[i])
            exitSemaphore(g_renderer, g_image_acquired[i]);
    }
    if (g_triangles)
        removeResource(g_triangles);
    if (g_cube_indices)
        removeResource(g_cube_indices);
    if (g_cube_vertices)
        removeResource(g_cube_vertices);
    exitResourceLoaderInterface(g_renderer);
    exitGpuCmdRing(g_renderer, &g_ring);
    if (g_queue)
        exitQueue(g_renderer, g_queue);
    exitRenderer(g_renderer);
    exitGPUConfig();
    exitLog();
    exitFileSystem();
    exitMemAlloc();
    g_renderer = NULL;
    g_ready = false;
}
