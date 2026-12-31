function func_d3d11_silk_cube2
{
#requires -Version 7.0

# ============================================================
# Silk.NET 2.22.0 - Direct3D 11 spinning cube
#
# PowerShell 7+
# Windows
#
# No PowerShell cmdlets are used for the implementation.
#
# .NET:
#   - HttpClient
#   - ZIP extraction
#   - Assembly loading
#   - Reflection
#   - Roslyn compilation
#   - WinForms
#   - Stopwatch
#
# Silk.NET:
#   - Direct3D 11
#   - DXGI
#
# ============================================================


$ErrorActionPreference = 'Stop'


# ============================================================
# Configuration
# ============================================================

$SilkVersion = '2.22.0'
$RoslynVersion = '4.8.0'


# ============================================================
# Embedded cube texture (JPG, base64)
#
# The image is embedded directly in the script as a base64
# string so the script has no external file dependency. It is
# decoded to raw bytes below with [System.Convert], and later
# decoded from JPG to raw BGRA pixels with System.Drawing
# (no PowerShell cmdlets are used anywhere in this pipeline).
# ============================================================

$TextureBase64 =
@'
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


'@


$TextureBytes =
    [System.Convert]::FromBase64String(
        $TextureBase64
    )

$BaseDirectory =
    [System.IO.Path]::Combine(
        [System.Environment]::GetFolderPath(
            [System.Environment+SpecialFolder]::LocalApplicationData
        ),
        'SilkNetD3D11Cube'
    )

$PackageDirectory =
    [System.IO.Path]::Combine(
        $BaseDirectory,
        'packages'
    )

[System.IO.Directory]::CreateDirectory(
    $PackageDirectory
) | Out-Null


# ============================================================
# HTTP client
# ============================================================

$http =
    [System.Net.Http.HttpClient]::new()

$http.DefaultRequestHeaders.UserAgent.ParseAdd(
    'Silk.NET-2.22-D3D11-PowerShell'
)


# ============================================================
# Download helper
# ============================================================

function Download-Bytes
{
    param(
        [string]$Url
    )

    $task =
        $http.GetByteArrayAsync(
            $Url
        )

    return $task.GetAwaiter().GetResult()
}


# ============================================================
# Texture decode helper
#
# Decodes the embedded JPG into raw top-down BGRA32 pixel
# bytes so the D3D11 bridge can hand them straight to
# CreateTexture2D without needing any imaging types inside
# the Roslyn-compiled bridge itself.
#
# System.Drawing's Format32bppArgb, when read back via
# LockBits, stores each pixel in memory as B, G, R, A byte
# order on Windows - which matches DXGI's
# Format.FormatB8G8R8A8Unorm exactly, so no channel swizzling
# is needed.
# ============================================================

[System.Reflection.Assembly]::Load(
    'System.Drawing'
) | Out-Null


function Get-TexturePixels
{
    param(
        [byte[]]$JpegBytes
    )

    $memoryStream =
        [System.IO.MemoryStream]::new(
            $JpegBytes
        )

    $bitmap =
        [System.Drawing.Bitmap]::new(
            $memoryStream
        )

    $rect =
        [System.Drawing.Rectangle]::new(
            0,
            0,
            $bitmap.Width,
            $bitmap.Height
        )

    $bitmapData =
        $bitmap.LockBits(
            $rect,
            [System.Drawing.Imaging.ImageLockMode]::ReadOnly,
            [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
        )

    $byteCount =
        $bitmapData.Stride *
        $bitmap.Height

    $pixelBytes =
        [byte[]]::new(
            $byteCount
        )

    [System.Runtime.InteropServices.Marshal]::Copy(
        $bitmapData.Scan0,
        $pixelBytes,
        0,
        $byteCount
    )

    $bitmap.UnlockBits(
        $bitmapData
    )

    $result =
        @{
            Pixels = $pixelBytes
            Width  = $bitmap.Width
            Height = $bitmap.Height
            Stride = $bitmapData.Stride
        }

    $bitmap.Dispose()
    $memoryStream.Dispose()

    return $result
}


$TextureInfo =
    Get-TexturePixels -JpegBytes $TextureBytes


# ============================================================
# NuGet package downloader
# ============================================================

function Install-Package
{
    param(
        [string]$Id,

        [string]$Version
    )

    $idLower =
        $Id.ToLowerInvariant()

    $versionLower =
        $Version.ToLowerInvariant()

    $packageRoot =
        [System.IO.Path]::Combine(
            $PackageDirectory,
            "$idLower.$versionLower"
        )

    $nupkg =
        [System.IO.Path]::Combine(
            $packageRoot,
            "$idLower.$versionLower.nupkg"
        )

    $content =
        [System.IO.Path]::Combine(
            $packageRoot,
            'content'
        )

    [System.IO.Directory]::CreateDirectory(
        $packageRoot
    ) | Out-Null


    if (
        -not
        [System.IO.File]::Exists(
            $nupkg
        )
    )
    {
        [System.Console]::WriteLine(
            "Downloading $Id $Version ..."
        )

        $url =
            "https://api.nuget.org/v3-flatcontainer/" +
            "$idLower/$versionLower/" +
            "$idLower.$versionLower.nupkg"

        $bytes =
            Download-Bytes $url

        [System.IO.File]::WriteAllBytes(
            $nupkg,
            $bytes
        )
    }


    if (
        -not
        [System.IO.Directory]::Exists(
            $content
        )
    )
    {
        [System.Console]::WriteLine(
            "Extracting $Id $Version ..."
        )

        [System.IO.Compression.ZipFile]::ExtractToDirectory(
            $nupkg,
            $content
        )
    }


    return $content
}


# ============================================================
# Download required packages
# ============================================================

Install-Package `
    'Silk.NET.Direct3D11' `
    $SilkVersion | Out-Null

Install-Package `
    'Silk.NET.Core' `
    $SilkVersion | Out-Null

Install-Package `
    'Silk.NET.DXGI' `
    $SilkVersion | Out-Null

$http.Dispose()


# ============================================================
# Locate assemblies
# ============================================================

$allDlls =
    [System.IO.Directory]::GetFiles(
        $PackageDirectory,
        '*.dll',
        [System.IO.SearchOption]::AllDirectories
    )


$SilkCore = $null
$SilkD3D11 = $null
$SilkDXGI = $null


foreach (
    $dll in $allDlls
)
{
    $name =
        [System.IO.Path]::GetFileName(
            $dll
        )


    if (
        $name -eq 'Silk.NET.Core.dll' -and
        $dll -match '\\lib\\'
    )
    {
        $SilkCore = $dll
    }


    if (
        $name -eq 'Silk.NET.Direct3D11.dll' -and
        $dll -match '\\lib\\'
    )
    {
        $SilkD3D11 = $dll
    }


    if (
        $name -eq 'Silk.NET.DXGI.dll' -and
        $dll -match '\\lib\\'
    )
    {
        $SilkDXGI = $dll
    }

}


if ($null -eq $SilkCore)
{
    throw 'Silk.NET.Core.dll was not found.'
}

if ($null -eq $SilkD3D11)
{
    throw 'Silk.NET.Direct3D11.dll was not found.'
}

if ($null -eq $SilkDXGI)
{
    throw 'Silk.NET.DXGI.dll was not found.'
}

# ============================================================
# Load assemblies
# ============================================================

[System.Reflection.Assembly]::LoadFrom(
    $SilkCore
) | Out-Null

[System.Reflection.Assembly]::LoadFrom(
    $SilkD3D11
) | Out-Null

[System.Reflection.Assembly]::LoadFrom(
    $SilkDXGI
) | Out-Null


# ============================================================
# API diagnostic
#
# This is intentionally performed before bridge compilation.
# ============================================================

[System.Console]::WriteLine('')
[System.Console]::WriteLine(
    '============================================================'
)
[System.Console]::WriteLine(
    'Silk.NET API diagnostic'
)
[System.Console]::WriteLine(
    '============================================================'
)


$d3dAssembly =
    [System.Reflection.Assembly]::LoadFrom(
        $SilkD3D11
    )

$dxgiAssembly =
    [System.Reflection.Assembly]::LoadFrom(
        $SilkDXGI
    )

$coreAssembly =
    [System.Reflection.Assembly]::LoadFrom(
        $SilkCore
    )


[System.Console]::WriteLine(
    'Silk.NET.Direct3D11: {0}',
    $d3dAssembly.GetName().Version
)

[System.Console]::WriteLine(
    'Silk.NET.DXGI:       {0}',
    $dxgiAssembly.GetName().Version
)

[System.Console]::WriteLine(
    'Silk.NET.Core:       {0}',
    $coreAssembly.GetName().Version
)


function Show-TypeMethods
{
    param(
        [System.Reflection.Assembly]$Assembly,

        [string]$TypeName,

        [string[]]$MethodNames
    )


    $type =
        $Assembly.GetType(
            $TypeName
        )


    if ($null -eq $type)
    {
        [System.Console]::WriteLine(
            "TYPE NOT FOUND: $TypeName"
        )

        return
    }


    [System.Console]::WriteLine('')
    [System.Console]::WriteLine(
        "TYPE: $TypeName"
    )


    $methods =
        $type.GetMethods(
            [System.Reflection.BindingFlags]::Public -
            [System.Reflection.BindingFlags]::Instance -
            [System.Reflection.BindingFlags]::Static
        )


    foreach (
        $methodName in $MethodNames
    )
    {
        foreach (
            $method in $methods
        )
        {
            if (
                $method.Name -eq $methodName
            )
            {
                [System.Console]::WriteLine(
                    '  {0}',
                    $method.ToString()
                )
            }
        }
    }
}


Show-TypeMethods `
    $d3dAssembly `
    'Silk.NET.Direct3D11.D3D11' `
    @(
        'CreateDevice',
        'CreateDeviceAndSwapChain'
    )


Show-TypeMethods `
    $d3dAssembly `
    'Silk.NET.Direct3D11.ID3D11Device' `
    @(
        'CreateVertexShader',
        'CreatePixelShader',
        'CreateInputLayout',
        'CreateBuffer',
        'CreateTexture2D',
        'CreateRenderTargetView',
        'CreateDepthStencilView'
    )


Show-TypeMethods `
    $d3dAssembly `
    'Silk.NET.Direct3D11.ID3D11DeviceContext' `
    @(
        'Map',
        'Unmap',
        'IASetPrimitiveTopology',
        'IASetVertexBuffers',
        'IASetIndexBuffer',
        'VSSetShader',
        'PSSetShader',
        'VSSetConstantBuffers',
        'DrawIndexed',
        'ClearRenderTargetView',
        'ClearDepthStencilView',
        'OMSetRenderTargets',
        'RSSetViewports'
    )


[System.Console]::WriteLine('')
[System.Console]::WriteLine(
    '============================================================'
)
[System.Console]::WriteLine(
    'End Silk.NET API diagnostic'
)
[System.Console]::WriteLine(
    '============================================================'
)
[System.Console]::WriteLine('')


# ============================================================
# Roslyn references
# ============================================================

$references =
    [System.Collections.Generic.List[
        Microsoft.CodeAnalysis.MetadataReference
    ]]::new()


$tpa =
    [System.AppContext]::GetData(
        'TRUSTED_PLATFORM_ASSEMBLIES'
    )


if ($null -eq $tpa)
{
    throw 'TRUSTED_PLATFORM_ASSEMBLIES is unavailable.'
}


$runtimeAssemblies =
    $tpa -split
        [System.IO.Path]::PathSeparator


foreach (
    $runtimeAssembly in $runtimeAssemblies
)
{
    if (
        [string]::IsNullOrWhiteSpace(
            $runtimeAssembly
        )
    )
    {
        continue
    }


    try
    {
        $references.Add(
            [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile(
                $runtimeAssembly
            )
        )
    }
    catch
    {
    }
}


$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile(
        $SilkCore
    )
)

$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile(
        $SilkD3D11
    )
)

$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile(
        $SilkDXGI
    )
)


# ============================================================
# C# Direct3D 11 bridge
#
# IMPORTANT:
#
# This version uses raw Silk.NET pointers instead of the
# ComPtr convenience overloads.
#
# This avoids the overload/ref/out problems encountered
# with the previous bridge.
# ============================================================

$bridgeSource = @'
using System;
using System.Numerics;
using System.Runtime.InteropServices;

using Silk.NET.Core.Native;
using Silk.NET.Direct3D11;
using Silk.NET.DXGI;


public unsafe sealed class CubeRenderer : IDisposable
{
    private D3D11 d3d11;

    private ID3D11Device* device;
    private ID3D11DeviceContext* context;
    private IDXGISwapChain* swapChain;

    private ID3D11RenderTargetView* renderTarget;
    private ID3D11DepthStencilView* depthView;

    private ID3D11Buffer* vertexBuffer;
    private ID3D11Buffer* indexBuffer;
    private ID3D11Buffer* constantBuffer;

    private ID3D11VertexShader* vertexShader;
    private ID3D11PixelShader* pixelShader;
    private ID3D11InputLayout* inputLayout;

    private ID3D11Texture2D* texture;
    private ID3D11ShaderResourceView* textureView;
    private ID3D11SamplerState* samplerState;

    private int width;
    private int height;


    [StructLayout(LayoutKind.Sequential)]
    private struct Vertex
    {
        public Vector3 Position;
        public Vector2 TexCoord;

        public Vertex(
            float x,
            float y,
            float z,
            float u,
            float v)
        {
            Position = new Vector3(x, y, z);
            TexCoord = new Vector2(u, v);
        }
    }


    [StructLayout(LayoutKind.Sequential)]
    private struct Constants
    {
        public Matrix4x4 Wvp;
    }


    public void Initialize(
        IntPtr hwnd,
        int w,
        int h)
    {
        width = w;
        height = h;

        d3d11 = D3D11.GetApi();


        var swapDesc =
            new SwapChainDesc
            {
                BufferCount = 1,

                BufferDesc =
                    new ModeDesc
                    {
                        Width = (uint)w,
                        Height = (uint)h,

                        Format =
                            Format.FormatR8G8B8A8Unorm,

                        RefreshRate =
                            new Rational(60, 1)
                    },

                BufferUsage =
                    DXGI.UsageRenderTargetOutput,

                OutputWindow = hwnd,

                SampleDesc =
                    new SampleDesc
                    {
                        Count = 1,
                        Quality = 0
                    },

                Windowed = true,

                SwapEffect =
                    SwapEffect.Discard
            };


        D3DFeatureLevel[] levels =
        {
            D3DFeatureLevel.Level111,
            D3DFeatureLevel.Level110
        };


        D3DFeatureLevel selected =
            D3DFeatureLevel.Level110;


        fixed (
            D3DFeatureLevel* pLevels =
                levels)
        {
            ID3D11Device* newDevice = null;
            ID3D11DeviceContext* newContext = null;
            IDXGISwapChain* newSwapChain = null;


            int hr =
                d3d11.CreateDeviceAndSwapChain(
                    default,
                    D3DDriverType.Hardware,
                    default,
                    0,
                    pLevels,
                    (uint)levels.Length,
                    D3D11.SdkVersion,
                    ref swapDesc,
                    &newSwapChain,
                    &newDevice,
                    ref selected,
                    &newContext
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            device = newDevice;
            context = newContext;
            swapChain = newSwapChain;
        }


        CreateRenderTargets();

        CreateGeometry();
    }


    // ------------------------------------------------------
    // Resize
    //
    // Called whenever the host window's client area changes
    // size. The swap chain's back buffer is a fixed-resolution
    // texture created in Initialize(); DXGI does NOT resize it
    // automatically when the window changes size, it just
    // stretches that fixed buffer to fill the new client area
    // on Present, non-uniformly if width and height didn't
    // change by the same ratio. That's what turns the cube
    // into a cuboid on resize.
    //
    // The fix: release the views that reference the old back
    // buffer, ask the swap chain to actually reallocate its
    // buffer at the new size (ResizeBuffers), update the width/
    // height fields the projection's aspect-ratio math reads
    // from, and recreate the render-target/depth views and
    // viewport at the new size.
    // ------------------------------------------------------

    public void Resize(
        int w,
        int h)
    {
        if (swapChain == null)
            return;

        if (w <= 0 || h <= 0)
            return;

        if (w == width && h == height)
            return;


        // Nothing may still be bound to the old back buffer's
        // render target view when ResizeBuffers is called, or
        // it fails with an "outstanding references" error.
        context->OMSetRenderTargets(
            0,
            null,
            null
        );


        if (renderTarget != null)
        {
            renderTarget->Release();
            renderTarget = null;
        }

        if (depthView != null)
        {
            depthView->Release();
            depthView = null;
        }


        int hr =
            swapChain->ResizeBuffers(
                0,
                (uint)w,
                (uint)h,
                Format.FormatUnknown,
                0
            );

        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);


        width = w;
        height = h;

        CreateRenderTargets();
    }


    private void CreateRenderTargets()
{
ID3D11Texture2D* backBuffer = null;

Guid iid =
    SilkMarshal.GuidOf<ID3D11Texture2D>();

int hr =
    swapChain->GetBuffer(
        0,
        &iid,
        (void**)&backBuffer
    );


    if (hr < 0)
        Marshal.ThrowExceptionForHR(hr);


    try
    {
        ID3D11RenderTargetView* newRenderTarget =
            null;

        hr =
            device->CreateRenderTargetView(
                (ID3D11Resource*)backBuffer,
                null,
                &newRenderTarget
            );

        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);

        renderTarget =
            newRenderTarget;
    }
    finally
    {
        if (backBuffer != null)
            backBuffer->Release();
    }


    var depthDesc =
        new Texture2DDesc
        {
            Width = (uint)width,
            Height = (uint)height,

            MipLevels = 1,
            ArraySize = 1,

            Format =
                Format.FormatD24UnormS8Uint,

            SampleDesc =
                new SampleDesc
                {
                    Count = 1,
                    Quality = 0
                },

            Usage = Usage.Default,

            BindFlags =
                (uint)BindFlag.DepthStencil
        };


    ID3D11Texture2D* depthTexture = null;


    hr =
        device->CreateTexture2D(
            &depthDesc,
            null,
            &depthTexture
        );


    if (hr < 0)
        Marshal.ThrowExceptionForHR(hr);


    try
    {
        ID3D11DepthStencilView* newDepthView =
            null;


        hr =
            device->CreateDepthStencilView(
                (ID3D11Resource*)depthTexture,
                null,
                &newDepthView
            );


        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);


        depthView =
            newDepthView;
    }
    finally
    {
        if (depthTexture != null)
            depthTexture->Release();
    }


    // IMPORTANT:
    // renderTarget is a class field, so don't use
    // &renderTarget directly.

    ID3D11RenderTargetView* rtv =
        renderTarget;


    context->OMSetRenderTargets(
        1,
        &rtv,
        depthView
    );


    var viewport =
        new Viewport
        {
            TopLeftX = 0,
            TopLeftY = 0,

            Width = width,
            Height = height,

            MinDepth = 0,
            MaxDepth = 1
        };


    context->RSSetViewports(
        1,
        &viewport
    );
}

    private void CreateGeometry()
    {
        // Each face gets its own 4 vertices (24 total instead
        // of 8) so that no two faces share a vertex. If faces
        // shared corner vertices, the GPU would interpolate
        // texture coordinates from a corner shared by two
        // faces, causing the texture to smear across the
        // shared edge. Giving every face its own 4 vertices
        // means each face gets a clean, independent copy of
        // the full texture.
        //
        // Each face maps the whole image onto itself: UV (0,0)
        // is the top-left corner of the image and (1,1) is the
        // bottom-right corner, per the two in-plane axes of
        // that face.
        Vertex[] vertices =
        {
            // Front face (z = -1)
            new Vertex(-1, -1, -1,  1, 1),
            new Vertex(-1,  1, -1,  1, 0),
            new Vertex( 1,  1, -1,  0, 0),
            new Vertex( 1, -1, -1,  0, 1),

            // Back face (z = 1)
            new Vertex(-1, -1,  1,  0, 1),
            new Vertex( 1,  1,  1,  1, 0),
            new Vertex(-1,  1,  1,  0, 0),
            new Vertex( 1, -1,  1,  1, 1),

            // Left face (x = -1)
            new Vertex(-1, -1,  1,  1, 1),
            new Vertex(-1,  1,  1,  1, 0),
            new Vertex(-1,  1, -1,  0, 0),
            new Vertex(-1, -1, -1,  0, 1),

            // Right face (x = 1)
            new Vertex( 1, -1, -1,  1, 1),
            new Vertex( 1,  1, -1,  1, 0),
            new Vertex( 1,  1,  1,  0, 0),
            new Vertex( 1, -1,  1,  0, 1),

            // Top face (y = 1)
            new Vertex(-1,  1, -1,  1, 1),
            new Vertex(-1,  1,  1,  1, 0),
            new Vertex( 1,  1,  1,  0, 0),
            new Vertex( 1,  1, -1,  0, 1),

            // Bottom face (y = -1)
            new Vertex(-1, -1,  1,  0, 0),
            new Vertex(-1, -1, -1,  0, 1),
            new Vertex( 1, -1, -1,  1, 1),
            new Vertex( 1, -1,  1,  1, 0)
        };


        // Same two triangles per face as before, just
        // reindexed against each face's own 4 vertices
        // (0-3, 4-7, 8-11, ...) instead of the shared 8.
        uint[] indices =
        {
             0,  2,  1,
             0,  3,  2,

             4,  6,  5,
             4,  5,  7,

             8,  10, 9,
             8, 11, 10,

            12, 14, 13,
            12, 15, 14,

            16, 18, 17,
            16, 19, 18,

            20, 22, 21,
            20, 23, 22
        };


        fixed (
            Vertex* pVertices =
                vertices)
        {
            var desc =
                new BufferDesc
                {
                    ByteWidth =
                        (uint)(
                            sizeof(Vertex) *
                            vertices.Length),

                    Usage =
                        Usage.Default,

                    BindFlags =
                        (uint)BindFlag.VertexBuffer
                };


            var data =
                new SubresourceData
                {
                    PSysMem = pVertices
                };


            ID3D11Buffer* newVertexBuffer =
                null;


            int hr =
                device->CreateBuffer(
                    &desc,
                    &data,
                    &newVertexBuffer
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            vertexBuffer =
                newVertexBuffer;
        }


        fixed (
            uint* pIndices =
                indices)
        {
            var desc =
                new BufferDesc
                {
                    ByteWidth =
                        (uint)(
                            sizeof(uint) *
                            indices.Length),

                    Usage =
                        Usage.Default,

                    BindFlags =
                        (uint)BindFlag.IndexBuffer
                };


            var data =
                new SubresourceData
                {
                    PSysMem = pIndices
                };


            ID3D11Buffer* newIndexBuffer =
                null;


            int hr =
                device->CreateBuffer(
                    &desc,
                    &data,
                    &newIndexBuffer
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            indexBuffer =
                newIndexBuffer;
        }


        var constantDesc =
            new BufferDesc
            {
                ByteWidth =
                    (uint)sizeof(Constants),

                Usage =
                    Usage.Dynamic,

                BindFlags =
                    (uint)BindFlag.ConstantBuffer,

                CPUAccessFlags =
                    (uint)CpuAccessFlag.Write
            };


        ID3D11Buffer* newConstantBuffer =
            null;


        int result =
            device->CreateBuffer(
                &constantDesc,
                null,
                &newConstantBuffer
            );


        if (result < 0)
            Marshal.ThrowExceptionForHR(result);


        constantBuffer =
            newConstantBuffer;
    }


    public void SetShaders(
        byte[] vsBytecode,
        byte[] psBytecode)
    {
        fixed (
            byte* pVS =
                vsBytecode)
        {
            ID3D11VertexShader* newVertexShader =
                null;


            int hr =
                device->CreateVertexShader(
                    pVS,
                    (nuint)vsBytecode.Length,
                    null,
                    &newVertexShader
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            vertexShader =
                newVertexShader;


            IntPtr positionName =
                Marshal.StringToCoTaskMemAnsi(
                    "POSITION");


            IntPtr texCoordName =
                Marshal.StringToCoTaskMemAnsi(
                    "TEXCOORD");


            try
            {
                InputElementDesc[] elements =
                {
                    new InputElementDesc
                    {
                        SemanticName =
                            (byte*)positionName,

                        SemanticIndex = 0,

                        Format =
                            Format.FormatR32G32B32Float,

                        InputSlot = 0,

                        AlignedByteOffset = 0,

                        InputSlotClass =
                            InputClassification.PerVertexData,

                        InstanceDataStepRate = 0
                    },

                    new InputElementDesc
                    {
                        SemanticName =
                            (byte*)texCoordName,

                        SemanticIndex = 0,

                        Format =
                            Format.FormatR32G32Float,

                        InputSlot = 0,

                        AlignedByteOffset = 12,

                        InputSlotClass =
                            InputClassification.PerVertexData,

                        InstanceDataStepRate = 0
                    }
                };


                fixed (
                    InputElementDesc* pElements =
                        elements)
                {
                    ID3D11InputLayout* newInputLayout =
                        null;


                    int hr2 =
                        device->CreateInputLayout(
                            pElements,
                            2,
                            pVS,
                            (nuint)vsBytecode.Length,
                            &newInputLayout
                        );


                    if (hr2 < 0)
                        Marshal.ThrowExceptionForHR(hr2);


                    inputLayout =
                        newInputLayout;
                }
            }
            finally
            {
                Marshal.FreeCoTaskMem(
                    positionName);

                Marshal.FreeCoTaskMem(
                    texCoordName);
            }
        }


        fixed (
            byte* pPS =
                psBytecode)
        {
            ID3D11PixelShader* newPixelShader =
                null;


            int hr =
                device->CreatePixelShader(
                    pPS,
                    (nuint)psBytecode.Length,
                    null,
                    &newPixelShader
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            pixelShader =
                newPixelShader;
        }
    }


    public void LoadTexture(
        byte[] pixels,
        int texWidth,
        int texHeight,
        int rowPitch)
    {
        fixed (
            byte* pPixels =
                pixels)
        {
            var texDesc =
                new Texture2DDesc
                {
                    Width = (uint)texWidth,
                    Height = (uint)texHeight,

                    MipLevels = 1,
                    ArraySize = 1,

                    Format =
                        Format.FormatB8G8R8A8Unorm,

                    SampleDesc =
                        new SampleDesc
                        {
                            Count = 1,
                            Quality = 0
                        },

                    Usage = Usage.Immutable,

                    BindFlags =
                        (uint)BindFlag.ShaderResource
                };


            var subresource =
                new SubresourceData
                {
                    PSysMem = pPixels,
                    SysMemPitch = (uint)rowPitch
                };


            ID3D11Texture2D* newTexture = null;


            int hr =
                device->CreateTexture2D(
                    &texDesc,
                    &subresource,
                    &newTexture
                );


            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);


            texture = newTexture;
        }


        // Passing null for the description creates a view of
        // the entire resource using the texture's own format,
        // which is exactly what's needed here.
        ID3D11ShaderResourceView* newTextureView = null;


        int hr2 =
            device->CreateShaderResourceView(
                (ID3D11Resource*)texture,
                null,
                &newTextureView
            );


        if (hr2 < 0)
            Marshal.ThrowExceptionForHR(hr2);


        textureView = newTextureView;


        var samplerDesc =
            new SamplerDesc
            {
                Filter =
                    Filter.MinMagMipLinear,

                AddressU =
                    TextureAddressMode.Wrap,

                AddressV =
                    TextureAddressMode.Wrap,

                AddressW =
                    TextureAddressMode.Wrap,

                ComparisonFunc =
                    ComparisonFunc.Never,

                MinLOD = 0,

                MaxLOD = float.MaxValue
            };


        ID3D11SamplerState* newSampler = null;


        int hr3 =
            device->CreateSamplerState(
                &samplerDesc,
                &newSampler
            );


        if (hr3 < 0)
            Marshal.ThrowExceptionForHR(hr3);


        samplerState = newSampler;
    }


    public void Render(
        float time)
    {
        float* clear =
            stackalloc float[4];


        clear[0] = 0.02f;
        clear[1] = 0.04f;
        clear[2] = 0.08f;
        clear[3] = 1.0f;


        context->ClearRenderTargetView(
            renderTarget,
            clear
        );


        context->ClearDepthStencilView(
            depthView,
            (uint)ClearFlag.Depth |
            (uint)ClearFlag.Stencil,
            1.0f,
            0
        );


        Matrix4x4 world =
            Matrix4x4.CreateRotationY(time) *
            Matrix4x4.CreateRotationX(time * 0.7f);


        Matrix4x4 view =
            Matrix4x4.CreateLookAt(
                new Vector3(
                    0,
                    0,
                    -6),

                Vector3.Zero,

                Vector3.UnitY
            );


        // Perspective projection: nearer things are drawn larger.
        // 38 degrees vertical FOV at distance 6 keeps the rotating
        // cube (corner radius about 1.73) fully on screen in a
        // square window.
        Matrix4x4 projection =
            Matrix4x4.CreatePerspectiveFieldOfView(
                MathF.PI * 38.0f / 180.0f,
                (float)width / (float)height,
                0.1f,
                200.0f
            );


        Constants constants =
            new Constants
            {
                Wvp =
                    Matrix4x4.Transpose(
                        world *
                        view *
                        projection)
            };


        MappedSubresource mapped =
            default;


        int hr =
            context->Map(
                (ID3D11Resource*)constantBuffer,
                0,
                Map.WriteDiscard,
                0,
                &mapped
            );


        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);


        *(Constants*)mapped.PData =
            constants;


        context->Unmap(
            (ID3D11Resource*)constantBuffer,
            0
        );


        uint stride =
            (uint)sizeof(Vertex);

        uint offset = 0;


        ID3D11Buffer* vb =
            vertexBuffer;


        context->IASetVertexBuffers(
            0,
            1,
            &vb,
            &stride,
            &offset
        );


        context->IASetIndexBuffer(
            indexBuffer,
            Format.FormatR32Uint,
            0
        );


context->IASetPrimitiveTopology(
    (D3DPrimitiveTopology)4
);


        context->IASetInputLayout(
            inputLayout
        );


        context->VSSetShader(
            vertexShader,
            null,
            0
        );


        ID3D11Buffer* cb =
            constantBuffer;


        context->VSSetConstantBuffers(
            0,
            1,
            &cb
        );


        context->PSSetShader(
            pixelShader,
            null,
            0
        );


        ID3D11ShaderResourceView* srv =
            textureView;


        context->PSSetShaderResources(
            0,
            1,
            &srv
        );


        ID3D11SamplerState* sampler =
            samplerState;


        context->PSSetSamplers(
            0,
            1,
            &sampler
        );


        context->DrawIndexed(
            36,
            0,
            0
        );


        // SyncInterval = 0 disables the vsync wait, so the
        // swap chain presents as fast as it can instead of
        // being capped to the monitor's refresh rate.
        swapChain->Present(
            0,
            0
        );
    }


    public void Dispose()
    {
        if (samplerState != null)
        {
            samplerState->Release();
            samplerState = null;
        }


        if (textureView != null)
        {
            textureView->Release();
            textureView = null;
        }


        if (texture != null)
        {
            texture->Release();
            texture = null;
        }


        if (inputLayout != null)
        {
            inputLayout->Release();
            inputLayout = null;
        }


        if (pixelShader != null)
        {
            pixelShader->Release();
            pixelShader = null;
        }


        if (vertexShader != null)
        {
            vertexShader->Release();
            vertexShader = null;
        }


        if (constantBuffer != null)
        {
            constantBuffer->Release();
            constantBuffer = null;
        }


        if (indexBuffer != null)
        {
            indexBuffer->Release();
            indexBuffer = null;
        }


        if (vertexBuffer != null)
        {
            vertexBuffer->Release();
            vertexBuffer = null;
        }


        if (depthView != null)
        {
            depthView->Release();
            depthView = null;
        }


        if (renderTarget != null)
        {
            renderTarget->Release();
            renderTarget = null;
        }


        if (swapChain != null)
        {
            swapChain->Release();
            swapChain = null;
        }


        if (context != null)
        {
            context->Release();
            context = null;
        }


        if (device != null)
        {
            device->Release();
            device = null;
        }


        d3d11.Dispose();
    }
}
'@


# ============================================================
# Compile C# bridge
# ============================================================

$tree =
    [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText(
        $bridgeSource
    )


$options =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilationOptions]::new(
        [Microsoft.CodeAnalysis.OutputKind]::DynamicallyLinkedLibrary
    )


$options =
    $options.WithAllowUnsafe(
        $true
    )


$compilation =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create(
        'SilkD3D11CubeBridge' + $([System.Random]::new().Next()),    #append random string to avoid 'Assembly with same name is already loaded' when ran multiple times
        [Microsoft.CodeAnalysis.SyntaxTree[]]@(
            $tree
        ),
        $references,
        $options
    )


$stream =
    [System.IO.MemoryStream]::new()


$result =
    $compilation.Emit(
        $stream
    )


if (
    -not $result.Success
)
{
    $builder =
        [System.Text.StringBuilder]::new()


    foreach (
        $diagnostic in
        $result.Diagnostics
    )
    {
        if (
            $diagnostic.Severity -eq
            [Microsoft.CodeAnalysis.DiagnosticSeverity]::Error
        )
        {
            $builder.AppendLine(
                $diagnostic.ToString()
            ) | Out-Null
        }
    }


    throw (
        "C# bridge compilation failed:`n" +
        $builder.ToString()
    )
}


$stream.Position = 0


$bridgeAssembly =
    [System.Runtime.Loader.AssemblyLoadContext]::Default.LoadFromStream(
        $stream
    )


$rendererType =
    $bridgeAssembly.GetType(
        'CubeRenderer'
    )


if ($null -eq $rendererType)
{
    throw 'CubeRenderer was not found.'
}


# ============================================================
# Shader compiler bridge
# ============================================================

$shaderSource = @'
using System;
using System.Runtime.InteropServices;


public static class ShaderCompiler
{
    [DllImport(
        "d3dcompiler_47.dll",
        CallingConvention =
            CallingConvention.StdCall
    )]
    private static extern int D3DCompile(
        string source,

        UIntPtr sourceLength,

        string sourceName,

        IntPtr defines,

        IntPtr include,

        string entryPoint,

        string target,

        uint flags1,

        uint flags2,

        out IntPtr code,

        out IntPtr error
    );


    public static byte[] Compile(
        string source,

        string entry,

        string target
    )
    {
        IntPtr code;
        IntPtr error;


        int hr =
            D3DCompile(
                source,

                (UIntPtr)
                    System.Text.Encoding.UTF8.GetByteCount(
                        source
                    ),

                "cube.hlsl",

                IntPtr.Zero,

                IntPtr.Zero,

                entry,

                target,

                0,

                0,

                out code,

                out error
            );


        if (hr < 0)
        {
            string message =
                "D3DCompile failed: 0x" +
                hr.ToString("X8");


            if (
                error != IntPtr.Zero
            )
            {
                IntPtr vtable =
                    Marshal.ReadIntPtr(
                        error
                    );


                IntPtr getPointer =
                    Marshal.ReadIntPtr(
                        vtable,
                        IntPtr.Size * 3
                    );


                IntPtr getSize =
                    Marshal.ReadIntPtr(
                        vtable,
                        IntPtr.Size * 4
                    );


                var pointerDelegate =
                    Marshal.GetDelegateForFunctionPointer<
                        GetPointerDelegate>(
                            getPointer
                        );


                var sizeDelegate =
                    Marshal.GetDelegateForFunctionPointer<
                        GetSizeDelegate>(
                            getSize
                        );


                IntPtr pointer =
                    pointerDelegate(
                        error
                    );


                UIntPtr size =
                    sizeDelegate(
                        error
                    );


                if (
                    pointer != IntPtr.Zero
                )
                {
                    message +=
                        Environment.NewLine +
                        Marshal.PtrToStringAnsi(
                            pointer,
                            checked(
                                (int)size
                            )
                        );
                }
            }


            throw new InvalidOperationException(
                message
            );
        }


        try
        {
            IntPtr vtable =
                Marshal.ReadIntPtr(
                    code
                );


            IntPtr getPointer =
                Marshal.ReadIntPtr(
                    vtable,
                    IntPtr.Size * 3
                );


            IntPtr getSize =
                Marshal.ReadIntPtr(
                    vtable,
                    IntPtr.Size * 4
                );


            var pointerDelegate =
                Marshal.GetDelegateForFunctionPointer<
                    GetPointerDelegate>(
                        getPointer
                    );


            var sizeDelegate =
                Marshal.GetDelegateForFunctionPointer<
                    GetSizeDelegate>(
                        getSize
                    );


            IntPtr pointer =
                pointerDelegate(
                    code
                );


            UIntPtr size =
                sizeDelegate(
                    code
                );


            byte[] bytes =
                new byte[
                    checked(
                        (int)size
                    )
                ];


            Marshal.Copy(
                pointer,
                bytes,
                0,
                bytes.Length
            );


            return bytes;
        }
        finally
        {
            if (code != IntPtr.Zero)
            {
                Marshal.Release(
                    code
                );
            }


            if (error != IntPtr.Zero)
            {
                Marshal.Release(
                    error
                );
            }
        }
    }


    [UnmanagedFunctionPointer(
        CallingConvention.StdCall
    )]
    private delegate IntPtr GetPointerDelegate(
        IntPtr self
    );


    [UnmanagedFunctionPointer(
        CallingConvention.StdCall
    )]
    private delegate UIntPtr GetSizeDelegate(
        IntPtr self
    );
}


// ============================================================
// IdlePump
//
// Classic WinForms "game loop" helper. PeekMessage (with
// PM_NOREMOVE, i.e. flags = 0) reports whether any message is
// currently waiting in this thread's queue without consuming
// it. Hooking Application.Idle and rendering in a loop for as
// long as IsIdle() is true lets the cube render as fast as the
// CPU/GPU allow, instead of being throttled to a fixed Timer
// interval.
// ============================================================

[StructLayout(LayoutKind.Sequential)]
public struct NativeMessage
{
    public IntPtr Handle;
    public uint Message;
    public IntPtr WParam;
    public IntPtr LParam;
    public uint Time;
    public int X;
    public int Y;
}


public static class IdlePump
{
    [DllImport(
        "user32.dll",
        CharSet = CharSet.Auto
    )]
    private static extern bool PeekMessage(
        out NativeMessage message,
        IntPtr hWnd,
        uint messageFilterMin,
        uint messageFilterMax,
        uint flags
    );


    public static bool IsIdle()
    {
        NativeMessage message;

        return !PeekMessage(
            out message,
            IntPtr.Zero,
            0,
            0,
            0
        );
    }
}
'@


$shaderTree =
    [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText(
        $shaderSource
    )


$shaderCompilation =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create(
        'ShaderCompiler' + $([System.Random]::new().Next()), #append random string to avoid 'Assembly with same name is already loaded' when ran multiple times
        [Microsoft.CodeAnalysis.SyntaxTree[]]@(
            $shaderTree
        ),
        $references,
        $options
    )


$shaderStream =
    [System.IO.MemoryStream]::new()


$shaderResult =
    $shaderCompilation.Emit(
        $shaderStream
    )


if (
    -not $shaderResult.Success
)
{
    $builder =
        [System.Text.StringBuilder]::new()


    foreach (
        $diagnostic in
        $shaderResult.Diagnostics
    )
    {
        if (
            $diagnostic.Severity -eq
            [Microsoft.CodeAnalysis.DiagnosticSeverity]::Error
        )
        {
            $builder.AppendLine(
                $diagnostic.ToString()
            ) | Out-Null
        }
    }


    throw (
        "Shader compiler compilation failed:`n" +
        $builder.ToString()
    )
}


$shaderStream.Position = 0


$shaderAssembly =
    [System.Runtime.Loader.AssemblyLoadContext]::Default.LoadFromStream(
        $shaderStream
    )


$shaderCompilerType =
    $shaderAssembly.GetType(
        'ShaderCompiler'
    )


$compileMethod =
    $shaderCompilerType.GetMethod(
        'Compile'
    )


$idlePumpType =
    $shaderAssembly.GetType(
        'IdlePump'
    )


if ($null -eq $idlePumpType)
{
    throw 'IdlePump was not found.'
}


$isIdleMethod =
    $idlePumpType.GetMethod(
        'IsIdle'
    )


# ============================================================
# HLSL
# ============================================================

$vertexShader =
@'
cbuffer MatrixBuffer : register(b0)
{
    matrix WorldViewProjection;
};


struct VSInput
{
    float3 Position : POSITION;

    float2 TexCoord : TEXCOORD;
};


struct VSOutput
{
    float4 Position : SV_POSITION;

    float2 TexCoord : TEXCOORD;
};


VSOutput main(
    VSInput input
)
{
    VSOutput output;


    output.Position =
        mul(
            float4(
                input.Position,
                1.0
            ),
            WorldViewProjection
        );


    output.TexCoord =
        input.TexCoord;


    return output;
}
'@


$pixelShader =
@'
Texture2D CubeTexture : register(t0);
SamplerState CubeSampler : register(s0);


struct PSInput
{
    float4 Position : SV_POSITION;

    float2 TexCoord : TEXCOORD;
};


float4 main(
    PSInput input
)
    : SV_TARGET
{
    return
        CubeTexture.Sample(
            CubeSampler,
            input.TexCoord
        );
}
'@


# ============================================================
# Compile shaders
# ============================================================

$vs =
    $compileMethod.Invoke(
        $null,
        @(
            $vertexShader,
            'main',
            'vs_5_0'
        )
    )


$ps =
    $compileMethod.Invoke(
        $null,
        @(
            $pixelShader,
            'main',
            'ps_5_0'
        )
    )


# ============================================================
# WinForms
# ============================================================

[System.Reflection.Assembly]::Load(
    'System.Windows.Forms'
) | Out-Null

[System.Reflection.Assembly]::Load(
    'System.Drawing'
) | Out-Null


$form =
    [System.Windows.Forms.Form]::new()


$BaseTitle =
    'Silk.NET 2.22.0 - Direct3D 11 spinning cube'


$form.Text =
    $BaseTitle


$form.ClientSize =
    [System.Drawing.Size]::new(
        640,
        640
    )


$form.StartPosition =
    [System.Windows.Forms.FormStartPosition]::CenterScreen


$form.FormBorderStyle =
    [System.Windows.Forms.FormBorderStyle]::Sizable


$renderer =
    [System.Activator]::CreateInstance(
        $rendererType
    )


# ============================================================
# Stopwatch
# ============================================================

$stopwatch =
    [System.Diagnostics.Stopwatch]::StartNew()


# ============================================================
# FPS tracking
#
# A hashtable is used instead of plain script-scope variables
# because it is a reference type: mutating its entries from
# inside the Timer.Tick scriptblock works reliably without
# needing $script: scope qualifiers on every access.
# ============================================================

$FpsState =
    @{
        FrameCount   = 0
        Stopwatch    = [System.Diagnostics.Stopwatch]::StartNew()
        CurrentFps   = 0.0
    }


# ============================================================
# FPS overlay label
#
# A child control drawn directly over the render area (the
# D3D11 swap chain writes to this same form's client area, and
# Windows composites the label on top of it). Using a label
# instead of the window title means the FPS shows up right
# over the cube instead of in the caption bar.
# ============================================================

$fpsLabel =
    [System.Windows.Forms.Label]::new()


$fpsLabel.AutoSize =
    $true

$fpsLabel.BackColor =
    [System.Drawing.Color]::Black

$fpsLabel.ForeColor =
    [System.Drawing.Color]::Lime

$fpsLabel.Font =
    [System.Drawing.Font]::new(
        'Consolas',
        12,
        [System.Drawing.FontStyle]::Bold
    )

$fpsLabel.Location =
    [System.Drawing.Point]::new(
        10,
        10
    )

$fpsLabel.Text =
    'FPS: --'


$form.Controls.Add(
    $fpsLabel
)

$fpsLabel.BringToFront()


# ============================================================
# Rotation speed overlay label
#
# Sits directly below the FPS label and shows the current
# speed multiplier plus the key hint, so the control scheme
# is discoverable without needing separate instructions.
# ============================================================

$speedLabel =
    [System.Windows.Forms.Label]::new()


$speedLabel.AutoSize =
    $true

$speedLabel.BackColor =
    [System.Drawing.Color]::Black

$speedLabel.ForeColor =
    [System.Drawing.Color]::Lime

$speedLabel.Font =
    [System.Drawing.Font]::new(
        'Consolas',
        12,
        [System.Drawing.FontStyle]::Bold
    )

$speedLabel.Location =
    [System.Drawing.Point]::new(
        10,
        36
    )

$speedLabel.Text =
    'Speed: 1.0x  (<- / -> to adjust)'


$form.Controls.Add(
    $speedLabel
)

$speedLabel.BringToFront()


# ============================================================
# Rotation state
#
# The cube's rotation angle is accumulated frame-by-frame as
# (deltaTime * Speed) rather than fed the stopwatch's raw
# elapsed time directly. That way, changing Speed changes the
# rate the angle grows from then on, with no jump or snap in
# the cube's current orientation when the speed changes.
#
# A hashtable is used for the same reason as $FpsState: it's a
# reference type, so the KeyDown handler below (which runs in
# its own scriptblock) can mutate Speed and have that mutation
# seen by the idle/render loop.
# ============================================================

$RotationState =
    @{
        Angle       = 0.0
        Speed       = 1.0
        LastElapsed = $stopwatch.Elapsed.TotalSeconds
    }

$RotationState.MinSpeed = 0.0
$RotationState.MaxSpeed = 15.0
$RotationState.SpeedStep = 0.1


# ============================================================
# Keyboard: rotation speed control
#
# KeyPreview lets the form see arrow-key presses before any
# child control (like the labels) would, so no control needs
# focus for this to work.
# ============================================================

$form.KeyPreview =
    $true

$form.Add_KeyDown(
    [System.Windows.Forms.KeyEventHandler]{

        param(
            $sender,
            $eventArgs
        )


        if (
            $eventArgs.KeyCode -eq
                [System.Windows.Forms.Keys]::Left
        )
        {
            $RotationState.Speed =
                [Math]::Max(
                    $RotationState.MinSpeed,
                    $RotationState.Speed -
                        $RotationState.SpeedStep
                )
        }
        elseif (
            $eventArgs.KeyCode -eq
                [System.Windows.Forms.Keys]::Right
        )
        {
            $RotationState.Speed =
                [Math]::Min(
                    $RotationState.MaxSpeed,
                    $RotationState.Speed +
                        $RotationState.SpeedStep
                )
        }
        else
        {
            return
        }


        $speedLabel.Text =
            'Speed: {0:0.0}x  (<- / -> to adjust)' -f
            $RotationState.Speed
    }
)


# ============================================================
# Form shown
# ============================================================

$form.Add_Shown(
    [System.EventHandler]{

        param(
            $sender,
            $args
        )


        $renderer.Initialize(
            $form.Handle,
            $form.ClientSize.Width,
            $form.ClientSize.Height
        )


        $renderer.SetShaders(
            [byte[]]$vs,
            [byte[]]$ps
        )


        $renderer.LoadTexture(
            [byte[]]$TextureInfo.Pixels,
            [int]$TextureInfo.Width,
            [int]$TextureInfo.Height,
            [int]$TextureInfo.Stride
        )
    }
)


# ============================================================
# Resize handling
#
# ClientSizeChanged fires for every kind of client-area resize
# (dragging an edge, maximizing, restoring, DPI changes moving
# the window, etc.), unlike Resize which is caption/state-
# based. Minimized windows report a ClientSize of 0x0, which
# is guarded against both here and inside Resize() itself.
# ============================================================

$form.Add_ClientSizeChanged(
    [System.EventHandler]{

        param(
            $sender,
            $args
        )


        if (
            ($null -eq $renderer) -or
            ($form.WindowState -eq [System.Windows.Forms.FormWindowState]::Minimized)
        )
        {
            return
        }


        $renderer.Resize(
            [int]$form.ClientSize.Width,
            [int]$form.ClientSize.Height
        )
    }
)


# ============================================================
# Render loop
#
# Instead of a fixed-interval Timer (which caps the frame
# rate to roughly the timer resolution, ~60 fps), this hooks
# Application.Idle and renders in a tight loop for as long as
# the message queue is empty (IdlePump.IsIdle). Combined with
# Present(0, 0) in the renderer (no vsync wait), this lets the
# cube render as fast as the CPU/GPU allow, so the FPS counter
# shows the real, uncapped frame rate rather than one clamped
# by the timer or by vsync.
# ============================================================

$idleHandler =
    [System.EventHandler]{

        param(
            $sender,
            $args
        )


        while (
            (-not $form.IsDisposed) -and
            [bool]$isIdleMethod.Invoke(
                $null,
                $null
            )
        )
        {
            # --------------------------------------------------
            # Advance the rotation angle by (deltaTime * Speed)
            # instead of passing the stopwatch's raw elapsed
            # time straight into the renderer. See $RotationState
            # above for why.
            # --------------------------------------------------

            $currentElapsed =
                $stopwatch.Elapsed.TotalSeconds

            $deltaTime =
                $currentElapsed -
                $RotationState.LastElapsed

            $RotationState.LastElapsed =
                $currentElapsed

            $RotationState.Angle +=
                $deltaTime *
                $RotationState.Speed


            $renderer.Render(
                [float]$RotationState.Angle
            )


            # ------------------------------------------------
            # FPS calculation
            #
            # Frames are counted every iteration of the loop,
            # and the label is refreshed roughly twice a
            # second so the displayed number doesn't flicker
            # on every single frame.
            # ------------------------------------------------

            $FpsState.FrameCount++


            $elapsed =
                $FpsState.Stopwatch.Elapsed.TotalSeconds


            if (
                $elapsed -ge 0.5
            )
            {
                $FpsState.CurrentFps =
                    $FpsState.FrameCount /
                    $elapsed


                $fpsLabel.Text =
                    'FPS: {0:0.0}' -f
                    $FpsState.CurrentFps


                $FpsState.FrameCount = 0

                $FpsState.Stopwatch.Restart()
            }
        }
    }


[System.Windows.Forms.Application]::add_Idle(
    $idleHandler
)

# ============================================================
# Cleanup
# ============================================================

$form.Add_FormClosed(
    [System.Windows.Forms.FormClosedEventHandler]{

        param(
            $sender,
            $args
        )


        [System.Windows.Forms.Application]::remove_Idle(
            $idleHandler
        )


        if (
            $null -ne $renderer
        )
        {
            $renderer.Dispose()
        }
    }
)


# ============================================================
# Start
# ============================================================

[System.Windows.Forms.Application]::Run(
    $form
)
}

function func_d3d12_silk_cube2
{
#requires -Version 7.0

# ============================================================
# Silk.NET 2.22.0 - Direct3D 12 Rotating Textured Cube
# Diffuse Light from Upper-Left (camera-relative) with Toggle
#
# Press L to toggle lighting on/off
# Mouse: left-drag orbit, right-drag pan, scroll zoom
# PowerShell 7+
# Windows
# ============================================================

$ErrorActionPreference = 'Stop'

$SilkVersion = '2.22.0'

$BaseDirectory = [System.IO.Path]::Combine(
    [System.Environment]::GetFolderPath(
        [System.Environment+SpecialFolder]::LocalApplicationData
    ),
    'SilkNetD3D12Triangle'
)

$PackageDirectory = [System.IO.Path]::Combine(
    $BaseDirectory,
    'packages'
)

[System.IO.Directory]::CreateDirectory($PackageDirectory) | Out-Null

# ============================================================
# HTTP / NuGet helpers
# ============================================================

$http = [System.Net.Http.HttpClient]::new()
$http.DefaultRequestHeaders.UserAgent.ParseAdd(
    'Silk.NET-2.22-D3D12-PowerShell'
)

function Download-Bytes {
    param([string]$Url)

    $task = $http.GetByteArrayAsync($Url)
    return $task.GetAwaiter().GetResult()
}

function Install-Package {
    param(
        [string]$Id,
        [string]$Version
    )

    $idLower = $Id.ToLowerInvariant()
    $versionLower = $Version.ToLowerInvariant()

    $packageRoot = [System.IO.Path]::Combine(
        $PackageDirectory,
        "$idLower.$versionLower"
    )

    $nupkg = [System.IO.Path]::Combine(
        $packageRoot,
        "$idLower.$versionLower.nupkg"
    )

    $content = [System.IO.Path]::Combine(
        $packageRoot,
        'content'
    )

    [System.IO.Directory]::CreateDirectory($packageRoot) | Out-Null

    if (-not [System.IO.File]::Exists($nupkg)) {
        [System.Console]::WriteLine(
            "Downloading $Id $Version ..."
        )

        $url =
            "https://api.nuget.org/v3-flatcontainer/" +
            "$idLower/$versionLower/" +
            "$idLower.$versionLower.nupkg"

        [System.IO.File]::WriteAllBytes(
            $nupkg,
            (Download-Bytes $url)
        )
    }

    if (-not [System.IO.Directory]::Exists($content)) {
        [System.Console]::WriteLine(
            "Extracting $Id $Version ..."
        )

        [System.IO.Compression.ZipFile]::ExtractToDirectory(
            $nupkg,
            $content
        )
    }

    return $content
}

Install-Package 'Silk.NET.Direct3D12' $SilkVersion | Out-Null
Install-Package 'Silk.NET.Core'       $SilkVersion | Out-Null
Install-Package 'Silk.NET.DXGI'       $SilkVersion | Out-Null
Install-Package 'Silk.NET.Maths'      $SilkVersion | Out-Null

$http.Dispose()

# ============================================================
# Locate DLLs
# ============================================================

$allDlls = [System.IO.Directory]::GetFiles(
    $PackageDirectory,
    '*.dll',
    [System.IO.SearchOption]::AllDirectories
)

$SilkCore = $null
$SilkD3D12 = $null
$SilkDXGI = $null
$SilkMaths = $null

foreach ($dll in $allDlls) {
    $name = [System.IO.Path]::GetFileName($dll)

    if ($name -eq 'Silk.NET.Core.dll' -and $dll -match '\\lib\\') {
        $SilkCore = $dll
    }

    if ($name -eq 'Silk.NET.Direct3D12.dll' -and $dll -match '\\lib\\') {
        $SilkD3D12 = $dll
    }

    if ($name -eq 'Silk.NET.DXGI.dll' -and $dll -match '\\lib\\') {
        $SilkDXGI = $dll
    }

    if ($name -eq 'Silk.NET.Maths.dll' -and $dll -match '\\lib\\') {
        $SilkMaths = $dll
    }
}

if ($null -eq $SilkCore)   { throw 'Silk.NET.Core.dll was not found.' }
if ($null -eq $SilkD3D12)  { throw 'Silk.NET.Direct3D12.dll was not found.' }
if ($null -eq $SilkDXGI)   { throw 'Silk.NET.DXGI.dll was not found.' }
if ($null -eq $SilkMaths)  { throw 'Silk.NET.Maths.dll was not found.' }

[System.Reflection.Assembly]::LoadFrom($SilkCore) | Out-Null
[System.Reflection.Assembly]::LoadFrom($SilkD3D12) | Out-Null
[System.Reflection.Assembly]::LoadFrom($SilkDXGI) | Out-Null
[System.Reflection.Assembly]::LoadFrom($SilkMaths) | Out-Null

# ============================================================
# Roslyn references
# ============================================================

$references = [System.Collections.Generic.List[
    Microsoft.CodeAnalysis.MetadataReference
]]::new()

$tpa = [System.AppContext]::GetData(
    'TRUSTED_PLATFORM_ASSEMBLIES'
)

if ($null -eq $tpa) {
    throw 'TRUSTED_PLATFORM_ASSEMBLIES is unavailable.'
}

foreach ($runtimeAssembly in (
    $tpa -split [System.IO.Path]::PathSeparator
)) {
    if ([string]::IsNullOrWhiteSpace($runtimeAssembly)) {
        continue
    }

    try {
        $references.Add(
            [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile(
                $runtimeAssembly
            )
        )
    }
    catch {
    }
}

$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($SilkCore)
)
$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($SilkD3D12)
)
$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($SilkDXGI)
)
$references.Add(
    [Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($SilkMaths)
)

# ============================================================
# D3D12 bridge (with toggleable diffuse light)
# ============================================================

$bridgeSource = @'
using System;
using System.Runtime.InteropServices;
using Silk.NET.Core.Native;
using Silk.NET.Direct3D12;
using Silk.NET.DXGI;
using Silk.NET.Maths;

public sealed unsafe class TriangleRenderer : IDisposable
{
    private D3D12 d3d12;
    private DXGI dxgi;

    private ComPtr<ID3D12Device> device;
    private ComPtr<ID3D12CommandQueue> commandQueue;
    private readonly ComPtr<ID3D12CommandAllocator>[] commandAllocators = new ComPtr<ID3D12CommandAllocator>[2];
    private ComPtr<ID3D12GraphicsCommandList> commandList;

    private ComPtr<IDXGISwapChain3> swapChain;
    private ComPtr<IDXGIFactory4> factory;

    private ComPtr<ID3D12DescriptorHeap> rtvHeap;
    private ComPtr<ID3D12Resource> renderTargets0;
    private ComPtr<ID3D12Resource> renderTargets1;

    private ComPtr<ID3D12DescriptorHeap> dsvHeap;
    private ComPtr<ID3D12Resource> depthStencilBuffer;

    private ComPtr<ID3D12Resource> textureResource;
    private ComPtr<ID3D12DescriptorHeap> srvHeap;

    private ComPtr<ID3D12Resource> vertexBuffer;
    private ComPtr<ID3D12Resource> indexBuffer;
    private uint vertexCount;
    private uint indexCount;
    private ComPtr<ID3D12RootSignature> rootSignature;
    private ComPtr<ID3D12PipelineState> pipelineState;

    private ComPtr<ID3D12Fence> fence;
    private ulong fenceValue;
    private readonly ulong[] frameFenceValues = new ulong[2];
    private IntPtr fenceEvent;
    private IntPtr windowHandle;

    private uint rtvIncrement;
    private int width;
    private int height;

    private float yaw;
    private float pitch;
    private float distance = 3.0f;
    private float targetX;
    private float targetY;
    private float targetZ;

    private bool _useLighting = true;  // toggle for lighting

    private readonly System.Diagnostics.Stopwatch fpsStopwatch = System.Diagnostics.Stopwatch.StartNew();
    private int fpsFrameCount;
    private double fpsAccumulatedSeconds;

    public float CurrentFps { get; private set; }

    public string LastError { get; private set; }

    // Public method to toggle lighting
    public void SetLightingEnabled(bool enabled)
    {
        _useLighting = enabled;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Vertex
    {
        public float X, Y, Z;
        public float R, G, B;
        public float U, V;
        public float NX, NY, NZ;

        public Vertex(float x, float y, float z, float r, float g, float b, float u, float v, float nx, float ny, float nz)
        {
            X = x; Y = y; Z = z;
            R = r; G = g; B = b;
            U = u; V = v;
            NX = nx; NY = ny; NZ = nz;
        }
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct NativeRootSignatureDesc
    {
        public uint NumParameters;
        public IntPtr Parameters;
        public uint NumStaticSamplers;
        public IntPtr StaticSamplers;
        public uint Flags;
    }

    [DllImport("d3d12.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int D3D12SerializeRootSignature(
        ref NativeRootSignatureDesc desc,
        uint version,
        out IntPtr blob,
        out IntPtr errorBlob);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern uint WaitForSingleObject(IntPtr handle, uint milliseconds);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern IntPtr CreateEvent(IntPtr eventAttributes, bool manualReset, bool initialState, string name);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool CloseHandle(IntPtr handle);

    private static readonly string LogPath =
        System.IO.Path.Combine(
            System.Environment.GetFolderPath(System.Environment.SpecialFolder.Desktop),
            "d3d12_triangle_log.txt");

    private static void Log(string message)
    {
        try
        {
            System.IO.File.AppendAllText(
                LogPath,
                DateTime.Now.ToString("HH:mm:ss.fff") + "  " + message + Environment.NewLine);
        }
        catch { /* never let logging itself crash the app */ }
    }

    public void Initialize(IntPtr hwnd, int w, int h)
    {
        try
        {
            System.IO.File.WriteAllText(LogPath, "");
            Log("Initialize starting. hwnd=" + hwnd + " w=" + w + " h=" + h);

            windowHandle = hwnd;
            width = w;
            height = h;

            Log("Calling D3D12.GetApi()...");
            d3d12 = D3D12.GetApi();
            Log("D3D12.GetApi() returned OK.");

            Log("Calling DXGI.GetApi()...");
            dxgi = DXGI.GetApi();
            Log("DXGI.GetApi() returned OK.");

            Log("Calling CreateDevice()...");
            CreateDevice();
            Log("CreateDevice() returned OK.");

            Log("Calling CreateQueue()...");
            CreateQueue();
            Log("Calling CreateSwapChain()...");
            CreateSwapChain(hwnd);
            Log("Calling CreateRTVHeap()...");
            CreateRTVHeap();
            Log("Calling CreateRenderTargets()...");
            CreateRenderTargets();
            Log("Calling CreateDepthBuffer()...");
            CreateDepthBuffer();
            Log("Calling CreateCube()...");
            CreateCube();
            Log("Calling CreateRootSignature()...");
            CreateRootSignature();
            Log("Calling CreateCommandObjects()...");
            CreateCommandObjects();
            Log("Calling CreateFence()...");
            CreateFence();
            Log("Calling CreateTexture()...");
            CreateTexture();
            Log("Initialize completed successfully.");
        }
        catch (Exception ex)
        {
            Log("EXCEPTION: " + ex.GetType().FullName);
            Log("Message: " + ex.Message);
            Log("HResult: 0x" + ex.HResult.ToString("X8"));
            Log("StackTrace: " + ex.StackTrace);

            var inner = ex.InnerException;
            int depth = 0;
            while (inner != null && depth < 5)
            {
                Log("InnerException[" + depth + "]: " + inner.GetType().FullName +
                    " HResult=0x" + inner.HResult.ToString("X8") + " Message=" + inner.Message);
                inner = inner.InnerException;
                depth++;
            }

            LastError = ex.Message + "\n" + ex.StackTrace;
            throw;
        }
    }

    private void CreateDevice()
    {
        try
        {
            try
            {
                var debugHr = d3d12.GetDebugInterface(out ComPtr<ID3D12Debug> debugInterface);
                if (debugHr >= 0)
                {
                    debugInterface.EnableDebugLayer();
                    debugInterface.Dispose();
                    Log("D3D12 debug layer enabled.");
                }
                else
                {
                    Log("D3D12 debug layer unavailable (0x" + debugHr.ToString("X8") + ") - continuing without it.");
                }
            }
            catch (Exception debugEx)
            {
                Log("D3D12 debug layer setup skipped: " + debugEx.Message);
            }

            ComPtr<IUnknown> nullUnknown = default;
            var hr = d3d12.CreateDevice(nullUnknown, D3DFeatureLevel.Level110, out device);

            if (hr < 0)
            {
                string hwError = "0x" + hr.ToString("X8") + " (" + new System.ComponentModel.Win32Exception(hr).Message + ")";
                Console.WriteLine("Hardware device creation failed: " + hwError);
                Console.WriteLine("Retrying with WARP software adapter...");

                ComPtr<IDXGIFactory4> tempFactory = default;
                var factoryHr = dxgi.CreateDXGIFactory(out tempFactory);
                if (factoryHr < 0)
                {
                    Marshal.ThrowExceptionForHR(factoryHr);
                }

                var adapterGuid = SilkMarshal.GuidOf<IDXGIAdapter>();
                IDXGIAdapter* warpAdapterPtr = null;
                var warpHr = ((IDXGIFactory4*)tempFactory.Handle)->EnumWarpAdapter(&adapterGuid, (void**)&warpAdapterPtr);

                if (warpHr < 0)
                {
                    tempFactory.Dispose();
                    string combined = "Hardware device failed: " + hwError +
                        "\nWARP adapter enumeration also failed: 0x" + warpHr.ToString("X8");
                    throw new InvalidOperationException(combined);
                }

                var warpAdapter = new ComPtr<IDXGIAdapter>(warpAdapterPtr);
                var warpUnknown = new ComPtr<IUnknown>((IUnknown*)warpAdapterPtr);
                hr = d3d12.CreateDevice(warpUnknown, D3DFeatureLevel.Level110, out device);

                warpAdapter.Dispose();
                tempFactory.Dispose();

                if (hr < 0)
                {
                    string warpError = "0x" + hr.ToString("X8") + " (" + new System.ComponentModel.Win32Exception(hr).Message + ")";
                    throw new InvalidOperationException(
                        "Hardware device failed: " + hwError + "\nWARP device also failed: " + warpError);
                }

                Console.WriteLine("Device created successfully using WARP software adapter.");
            }
        }
        catch (Exception ex)
        {
            LastError = "CreateDevice failed: " + ex.Message;
            throw;
        }
    }

    private void CreateQueue()
    {
        try
        {
            var desc = new CommandQueueDesc
            {
                Type = CommandListType.Direct,
                Priority = (int)CommandQueuePriority.Normal,
                Flags = CommandQueueFlags.None,
                NodeMask = 0
            };

            var hr = device.CreateCommandQueue(&desc, out commandQueue);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
        }
        catch (Exception ex)
        {
            LastError = "CreateQueue failed: " + ex.Message;
            throw;
        }
    }

    private void CreateSwapChain(IntPtr hwnd)
    {
        try
        {
            var hr = dxgi.CreateDXGIFactory(out factory);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);

            var desc = new SwapChainDesc1
            {
                Width = (uint)width,
                Height = (uint)height,
                Format = Format.FormatR8G8B8A8Unorm,
                Stereo = false,
                SampleDesc = new SampleDesc(1, 0),
                BufferUsage = DXGI.UsageRenderTargetOutput,
                BufferCount = 2,
                Scaling = Scaling.Stretch,
                SwapEffect = SwapEffect.FlipDiscard,
                AlphaMode = AlphaMode.Ignore,
                Flags = 0
            };

            var factory2 = new ComPtr<IDXGIFactory2>((IDXGIFactory2*)factory.Handle);
            IDXGISwapChain1* temporary = null;
            
            hr = ((IDXGIFactory2*)factory2.Handle)->CreateSwapChainForHwnd(
                (IUnknown*)commandQueue.Handle,
                hwnd,
                &desc,
                null,
                null,
                &temporary);

            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);

            var guid = SilkMarshal.GuidOf<IDXGISwapChain3>();
            IDXGISwapChain3* swapChain3Ptr = null;
            hr = temporary->QueryInterface(&guid, (void**)&swapChain3Ptr);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
            swapChain = new ComPtr<IDXGISwapChain3>(swapChain3Ptr);
            temporary->Release();
        }
        catch (Exception ex)
        {
            LastError = "CreateSwapChain failed: " + ex.Message;
            throw;
        }
    }

    private void CreateRTVHeap()
    {
        try
        {
            var desc = new DescriptorHeapDesc
            {
                Type = DescriptorHeapType.Rtv,
                NumDescriptors = 2,
                Flags = DescriptorHeapFlags.None,
                NodeMask = 0
            };

            var hr = device.CreateDescriptorHeap(&desc, out rtvHeap);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);

            rtvIncrement = device.GetDescriptorHandleIncrementSize(DescriptorHeapType.Rtv);
        }
        catch (Exception ex)
        {
            LastError = "CreateRTVHeap failed: " + ex.Message;
            throw;
        }
    }

    private void CreateRenderTargets()
    {
        try
        {
            var handle = rtvHeap.GetCPUDescriptorHandleForHeapStart();

            var guid = SilkMarshal.GuidOf<ID3D12Resource>();
            ID3D12Resource* ptr0 = null;
            var hr = swapChain.GetBuffer(0, &guid, (void**)&ptr0);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
            renderTargets0 = new ComPtr<ID3D12Resource>(ptr0);

            ID3D12Resource* ptr1 = null;
            hr = swapChain.GetBuffer(1, &guid, (void**)&ptr1);
            if (hr < 0)
            {
                renderTargets0.Dispose();
                Marshal.ThrowExceptionForHR(hr);
            }
            renderTargets1 = new ComPtr<ID3D12Resource>(ptr1);

            device.CreateRenderTargetView(renderTargets0, null, handle);
            handle.Ptr += rtvIncrement;
            device.CreateRenderTargetView(renderTargets1, null, handle);
        }
        catch (Exception ex)
        {
            LastError = "CreateRenderTargets failed: " + ex.Message;
            throw;
        }
    }

    private void CreateDepthBuffer()
    {
        try
        {
            var dsvHeapDesc = new DescriptorHeapDesc
            {
                Type = (DescriptorHeapType)3,
                NumDescriptors = 1,
                Flags = DescriptorHeapFlags.None,
                NodeMask = 0
            };

            var hr = device.CreateDescriptorHeap(&dsvHeapDesc, out dsvHeap);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);

            CreateDepthResource();
        }
        catch (Exception ex)
        {
            LastError = "CreateDepthBuffer failed: " + ex.Message;
            throw;
        }
    }

    private void CreateDepthResource()
    {
        var heapProps = new HeapProperties
        {
            Type = (HeapType)1,
            CPUPageProperty = CpuPageProperty.Unknown,
            MemoryPoolPreference = MemoryPool.Unknown,
            CreationNodeMask = 1,
            VisibleNodeMask = 1
        };

        var resourceDesc = new ResourceDesc
        {
            Dimension = (ResourceDimension)3,
            Alignment = 0,
            Width = (ulong)width,
            Height = (uint)height,
            DepthOrArraySize = 1,
            MipLevels = 1,
            Format = (Format)40,
            SampleDesc = new SampleDesc(1, 0),
            Layout = (TextureLayout)0,
            Flags = (ResourceFlags)0x2
        };

        var hr = device.CreateCommittedResource(
            &heapProps,
            HeapFlags.None,
            &resourceDesc,
            (ResourceStates)0x10,
            null,
            out depthStencilBuffer);

        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);

        var dsvDesc = new DepthStencilViewDesc
        {
            Format = (Format)40,
            ViewDimension = (DsvDimension)3
        };

        var handle = dsvHeap.GetCPUDescriptorHandleForHeapStart();
        device.CreateDepthStencilView(depthStencilBuffer, &dsvDesc, handle);
    }

    private const string LogoImageBase64 =
        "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";


    private void CreateTexture()
    {
        try
        {
            byte[] imageBytes = Convert.FromBase64String(LogoImageBase64);

            using var ms = new System.IO.MemoryStream(imageBytes);
            using var decoded = new System.Drawing.Bitmap(ms);

            using var bitmap = new System.Drawing.Bitmap(
                decoded.Width, decoded.Height,
                System.Drawing.Imaging.PixelFormat.Format32bppArgb);
            using (var g = System.Drawing.Graphics.FromImage(bitmap))
            {
                g.DrawImage(decoded, 0, 0, decoded.Width, decoded.Height);
            }

            int texWidth = bitmap.Width;
            int texHeight = bitmap.Height;

            Log("Texture decoded: " + texWidth + "x" + texHeight);

            var bmpData = bitmap.LockBits(
                new System.Drawing.Rectangle(0, 0, texWidth, texHeight),
                System.Drawing.Imaging.ImageLockMode.ReadOnly,
                System.Drawing.Imaging.PixelFormat.Format32bppArgb);

            try
            {
                int srcStride = bmpData.Stride;
                int rowBytes = texWidth * 4;
                int alignedRowPitch = (rowBytes + 255) & ~255;
                ulong uploadSize = (ulong)(alignedRowPitch * texHeight);

                var texDesc = new ResourceDesc
                {
                    Dimension = (ResourceDimension)3,
                    Alignment = 0,
                    Width = (ulong)texWidth,
                    Height = (uint)texHeight,
                    DepthOrArraySize = 1,
                    MipLevels = 1,
                    Format = (Format)87,
                    SampleDesc = new SampleDesc(1, 0),
                    Layout = (TextureLayout)0,
                    Flags = ResourceFlags.None
                };

                var defaultHeapProps = new HeapProperties
                {
                    Type = (HeapType)1,
                    CPUPageProperty = CpuPageProperty.Unknown,
                    MemoryPoolPreference = MemoryPool.Unknown,
                    CreationNodeMask = 1,
                    VisibleNodeMask = 1
                };

                var hr = device.CreateCommittedResource(
                    &defaultHeapProps,
                    HeapFlags.None,
                    &texDesc,
                    (ResourceStates)0x400,
                    null,
                    out textureResource);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);

                var uploadBuffer = CreateUploadBuffer(uploadSize);

                var rawUpload = (ID3D12Resource*)uploadBuffer.Handle;
                void* mapped = null;
                hr = rawUpload->Map(0, null, &mapped);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);

                byte* srcBase = (byte*)bmpData.Scan0;
                byte* dstBase = (byte*)mapped;
                for (int row = 0; row < texHeight; row++)
                {
                    Buffer.MemoryCopy(
                        srcBase + row * srcStride,
                        dstBase + row * alignedRowPitch,
                        rowBytes,
                        rowBytes);
                }

                rawUpload->Unmap(0, null);

                commandAllocators[0].Reset();
                commandList.Reset(commandAllocators[0], (ID3D12PipelineState*)null);

                var srcLocation = new TextureCopyLocation
                {
                    PResource = (ID3D12Resource*)uploadBuffer.Handle,
                    Type = (TextureCopyType)1
                };
                srcLocation.PlacedFootprint.Offset = 0;
                srcLocation.PlacedFootprint.Footprint.Format = (Format)87;
                srcLocation.PlacedFootprint.Footprint.Width = (uint)texWidth;
                srcLocation.PlacedFootprint.Footprint.Height = (uint)texHeight;
                srcLocation.PlacedFootprint.Footprint.Depth = 1;
                srcLocation.PlacedFootprint.Footprint.RowPitch = (uint)alignedRowPitch;

                var dstLocation = new TextureCopyLocation
                {
                    PResource = (ID3D12Resource*)textureResource.Handle,
                    Type = (TextureCopyType)0
                };
                dstLocation.SubresourceIndex = 0;

                commandList.CopyTextureRegion(&dstLocation, 0, 0, 0, &srcLocation, (Box*)null);

                var barrier = new ResourceBarrier
                {
                    Type = ResourceBarrierType.Transition,
                    Flags = ResourceBarrierFlags.None,
                    Transition = new ResourceTransitionBarrier
                    {
                        PResource = (ID3D12Resource*)textureResource.Handle,
                        Subresource = D3D12.ResourceBarrierAllSubresources,
                        StateBefore = (ResourceStates)0x400,
                        StateAfter = (ResourceStates)0x80
                    }
                };

                commandList.ResourceBarrier(1, &barrier);
                commandList.Close();

                ID3D12CommandList* list = (ID3D12CommandList*)commandList.Handle;
                commandQueue.ExecuteCommandLists(1, &list);

                WaitForGpu();

                uploadBuffer.Dispose();
            }
            finally
            {
                bitmap.UnlockBits(bmpData);
            }

            var srvHeapDesc = new DescriptorHeapDesc
            {
                Type = (DescriptorHeapType)0,
                NumDescriptors = 1,
                Flags = (DescriptorHeapFlags)1,
                NodeMask = 0
            };

            var srvHr = device.CreateDescriptorHeap(&srvHeapDesc, out srvHeap);
            if (srvHr < 0)
                Marshal.ThrowExceptionForHR(srvHr);

            var srvDesc = new ShaderResourceViewDesc
            {
                Format = (Format)87,
                ViewDimension = (SrvDimension)4,
                Shader4ComponentMapping = 5768
            };
            srvDesc.Texture2D.MipLevels = 1;

            var cpuHandle = srvHeap.GetCPUDescriptorHandleForHeapStart();
            device.CreateShaderResourceView(textureResource, &srvDesc, cpuHandle);
            Log("Texture SRV created successfully.");
        }
        catch (Exception ex)
        {
            LastError = "CreateTexture failed: " + ex.Message;
            throw;
        }
    }

    private void CreateCube()
    {
        try
        {
            const float hw = 0.5f;

            Vertex[] vertices = new Vertex[24];
            int vi = 0;

            // Front (+Z) normal (0,0,1)
            vertices[vi++] = new Vertex(-hw, -hw,  hw, 0.2f, 0.4f, 1.0f, 0f, 1f, 0f, 0f, 1f);
            vertices[vi++] = new Vertex( hw, -hw,  hw, 0.2f, 0.4f, 1.0f, 1f, 1f, 0f, 0f, 1f);
            vertices[vi++] = new Vertex( hw,  hw,  hw, 0.2f, 0.4f, 1.0f, 1f, 0f, 0f, 0f, 1f);
            vertices[vi++] = new Vertex(-hw,  hw,  hw, 0.2f, 0.4f, 1.0f, 0f, 0f, 0f, 0f, 1f);

            // Back (-Z) normal (0,0,-1)
            vertices[vi++] = new Vertex( hw, -hw, -hw, 1.0f, 0.9f, 0.2f, 0f, 1f, 0f, 0f, -1f);
            vertices[vi++] = new Vertex(-hw, -hw, -hw, 1.0f, 0.9f, 0.2f, 1f, 1f, 0f, 0f, -1f);
            vertices[vi++] = new Vertex(-hw,  hw, -hw, 1.0f, 0.9f, 0.2f, 1f, 0f, 0f, 0f, -1f);
            vertices[vi++] = new Vertex( hw,  hw, -hw, 1.0f, 0.9f, 0.2f, 0f, 0f, 0f, 0f, -1f);

            // Left (-X) normal (-1,0,0)
            vertices[vi++] = new Vertex(-hw, -hw, -hw, 0.2f, 1.0f, 0.9f, 0f, 1f, -1f, 0f, 0f);
            vertices[vi++] = new Vertex(-hw, -hw,  hw, 0.2f, 1.0f, 0.9f, 1f, 1f, -1f, 0f, 0f);
            vertices[vi++] = new Vertex(-hw,  hw,  hw, 0.2f, 1.0f, 0.9f, 1f, 0f, -1f, 0f, 0f);
            vertices[vi++] = new Vertex(-hw,  hw, -hw, 0.2f, 1.0f, 0.9f, 0f, 0f, -1f, 0f, 0f);

            // Right (+X) normal (1,0,0)
            vertices[vi++] = new Vertex( hw, -hw,  hw, 1.0f, 0.2f, 0.2f, 0f, 1f, 1f, 0f, 0f);
            vertices[vi++] = new Vertex( hw, -hw, -hw, 1.0f, 0.2f, 0.2f, 1f, 1f, 1f, 0f, 0f);
            vertices[vi++] = new Vertex( hw,  hw, -hw, 1.0f, 0.2f, 0.2f, 1f, 0f, 1f, 0f, 0f);
            vertices[vi++] = new Vertex( hw,  hw,  hw, 1.0f, 0.2f, 0.2f, 0f, 0f, 1f, 0f, 0f);

            // Top (+Y) normal (0,1,0)
            vertices[vi++] = new Vertex(-hw,  hw,  hw, 0.2f, 1.0f, 0.2f, 0f, 1f, 0f, 1f, 0f);
            vertices[vi++] = new Vertex( hw,  hw,  hw, 0.2f, 1.0f, 0.2f, 1f, 1f, 0f, 1f, 0f);
            vertices[vi++] = new Vertex( hw,  hw, -hw, 0.2f, 1.0f, 0.2f, 1f, 0f, 0f, 1f, 0f);
            vertices[vi++] = new Vertex(-hw,  hw, -hw, 0.2f, 1.0f, 0.2f, 0f, 0f, 0f, 1f, 0f);

            // Bottom (-Y) normal (0,-1,0)
            vertices[vi++] = new Vertex(-hw, -hw, -hw, 0.9f, 0.2f, 1.0f, 0f, 1f, 0f, -1f, 0f);
            vertices[vi++] = new Vertex( hw, -hw, -hw, 0.9f, 0.2f, 1.0f, 1f, 1f, 0f, -1f, 0f);
            vertices[vi++] = new Vertex( hw, -hw,  hw, 0.9f, 0.2f, 1.0f, 1f, 0f, 0f, -1f, 0f);
            vertices[vi++] = new Vertex(-hw, -hw,  hw, 0.9f, 0.2f, 1.0f, 0f, 0f, 0f, -1f, 0f);

            vertexCount = (uint)vertices.Length;

            ushort[] indices = new ushort[36];
            int ii = 0;
            for (int face = 0; face < 6; face++)
            {
                ushort b = (ushort)(face * 4);
                indices[ii++] = (ushort)(b + 0);
                indices[ii++] = (ushort)(b + 1);
                indices[ii++] = (ushort)(b + 2);
                indices[ii++] = (ushort)(b + 0);
                indices[ii++] = (ushort)(b + 2);
                indices[ii++] = (ushort)(b + 3);
            }
            indexCount = (uint)indices.Length;

            ulong vbSize = (ulong)(sizeof(Vertex) * vertices.Length);
            vertexBuffer = CreateUploadBuffer(vbSize);

            var rawVb = (ID3D12Resource*)vertexBuffer.Handle;
            void* mappedVb = null;
            var hr = rawVb->Map(0, null, &mappedVb);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
            fixed (Vertex* p = vertices)
            {
                Buffer.MemoryCopy(p, mappedVb, vbSize, vbSize);
            }
            rawVb->Unmap(0, null);

            ulong ibSize = (ulong)(sizeof(ushort) * indices.Length);
            indexBuffer = CreateUploadBuffer(ibSize);

            var rawIb = (ID3D12Resource*)indexBuffer.Handle;
            void* mappedIb = null;
            hr = rawIb->Map(0, null, &mappedIb);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
            fixed (ushort* p = indices)
            {
                Buffer.MemoryCopy(p, mappedIb, ibSize, ibSize);
            }
            rawIb->Unmap(0, null);
        }
        catch (Exception ex)
        {
            LastError = "CreateCube failed: " + ex.Message;
            throw;
        }
    }

    private ComPtr<ID3D12Resource> CreateUploadBuffer(ulong bufferSize)
    {
        var desc = new ResourceDesc
        {
            Dimension = ResourceDimension.Buffer,
            Alignment = 0,
            Width = bufferSize,
            Height = 1,
            DepthOrArraySize = 1,
            MipLevels = 1,
            Format = Format.FormatUnknown,
            SampleDesc = new SampleDesc(1, 0),
            Layout = (TextureLayout)1,
            Flags = ResourceFlags.None
        };

        var heap = new HeapProperties
        {
            Type = HeapType.Upload,
            CPUPageProperty = CpuPageProperty.Unknown,
            MemoryPoolPreference = MemoryPool.Unknown,
            CreationNodeMask = 1,
            VisibleNodeMask = 1
        };

        var hr = device.CreateCommittedResource(
            &heap,
            HeapFlags.None,
            &desc,
            ResourceStates.GenericRead,
            null,
            out ComPtr<ID3D12Resource> resource);

        if (hr < 0)
            Marshal.ThrowExceptionForHR(hr);

        return resource;
    }

    private void CreateRootSignature()
    {
        try
        {
            // Root parameter 0: constants (MVP 16 + lightDir 4 = 20 floats)
            // lightDir.w is used as lighting toggle flag.
            var constParam = new RootParameter
            {
                ParameterType = (RootParameterType)1,
                Constants = new RootConstants
                {
                    ShaderRegister = 0,
                    RegisterSpace = 0,
                    Num32BitValues = 20
                },
                ShaderVisibility = (ShaderVisibility)0
            };

            var srvRange = new DescriptorRange
            {
                RangeType = (DescriptorRangeType)0,
                NumDescriptors = 1,
                BaseShaderRegister = 0,
                RegisterSpace = 0,
                OffsetInDescriptorsFromTableStart = 0
            };

            var srvParam = new RootParameter
            {
                ParameterType = (RootParameterType)0,
                ShaderVisibility = (ShaderVisibility)5
            };
            srvParam.DescriptorTable.NumDescriptorRanges = 1;
            srvParam.DescriptorTable.PDescriptorRanges = &srvRange;

            RootParameter* rootParams = stackalloc RootParameter[2];
            rootParams[0] = constParam;
            rootParams[1] = srvParam;

            var sampler = new StaticSamplerDesc
            {
                Filter = (Filter)0x15,
                AddressU = (TextureAddressMode)1,
                AddressV = (TextureAddressMode)1,
                AddressW = (TextureAddressMode)1,
                MipLODBias = 0,
                MaxAnisotropy = 1,
                ComparisonFunc = (ComparisonFunc)8,
                BorderColor = (StaticBorderColor)0,
                MinLOD = 0,
                MaxLOD = float.MaxValue,
                ShaderRegister = 0,
                RegisterSpace = 0,
                ShaderVisibility = (ShaderVisibility)5
            };

            var desc = new RootSignatureDesc
            {
                NumParameters = 2,
                PParameters = rootParams,
                NumStaticSamplers = 1,
                PStaticSamplers = &sampler,
                Flags = (RootSignatureFlags)1
            };

            ComPtr<ID3D10Blob> blob = default;
            ComPtr<ID3D10Blob> errorBlob = default;

            var hr = d3d12.SerializeRootSignature(ref desc, D3DRootSignatureVersion.Version1, ref blob, ref errorBlob);

            if (hr < 0)
            {
                string message = "SerializeRootSignature failed.";
                if (errorBlob.Handle != null)
                {
                    void* p = errorBlob.GetBufferPointer();
                    nuint size = errorBlob.GetBufferSize();
                    message += Environment.NewLine + Marshal.PtrToStringAnsi((IntPtr)p, (int)size);
                    errorBlob.Dispose();
                }
                throw new InvalidOperationException(message);
            }

            try
            {
                void* data = blob.GetBufferPointer();
                nuint size = blob.GetBufferSize();

                hr = device.CreateRootSignature(0, data, size, out rootSignature);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);
            }
            finally
            {
                blob.Dispose();
            }
        }
        catch (Exception ex)
        {
            LastError = "CreateRootSignature failed: " + ex.Message;
            throw;
        }
    }

    public void SetCamera(
        float newYaw, float newPitch, float newDistance,
        float newTargetX, float newTargetY, float newTargetZ)
    {
        yaw = newYaw;
        pitch = newPitch;
        distance = newDistance;
        targetX = newTargetX;
        targetY = newTargetY;
        targetZ = newTargetZ;
    }

    public void SetPipeline(byte[] vsBytecode, byte[] psBytecode)
    {
        try
        {
            var inputElements = new InputElementDesc[]
            {
                new InputElementDesc
                {
                    SemanticName = (byte*)Marshal.StringToCoTaskMemAnsi("POSITION"),
                    SemanticIndex = 0,
                    Format = Format.FormatR32G32B32Float,
                    InputSlot = 0,
                    AlignedByteOffset = 0,
                    InputSlotClass = InputClassification.PerVertexData,
                    InstanceDataStepRate = 0
                },
                new InputElementDesc
                {
                    SemanticName = (byte*)Marshal.StringToCoTaskMemAnsi("COLOR"),
                    SemanticIndex = 0,
                    Format = Format.FormatR32G32B32Float,
                    InputSlot = 0,
                    AlignedByteOffset = 12,
                    InputSlotClass = InputClassification.PerVertexData,
                    InstanceDataStepRate = 0
                },
                new InputElementDesc
                {
                    SemanticName = (byte*)Marshal.StringToCoTaskMemAnsi("TEXCOORD"),
                    SemanticIndex = 0,
                    Format = (Format)16,
                    InputSlot = 0,
                    AlignedByteOffset = 24,
                    InputSlotClass = InputClassification.PerVertexData,
                    InstanceDataStepRate = 0
                },
                new InputElementDesc
                {
                    SemanticName = (byte*)Marshal.StringToCoTaskMemAnsi("NORMAL"),
                    SemanticIndex = 0,
                    Format = Format.FormatR32G32B32Float,
                    InputSlot = 0,
                    AlignedByteOffset = 32,
                    InputSlotClass = InputClassification.PerVertexData,
                    InstanceDataStepRate = 0
                }
            };

            try
            {
                fixed (InputElementDesc* pInput = inputElements)
                fixed (byte* pVS = vsBytecode)
                fixed (byte* pPS = psBytecode)
                {
                    var inputLayout = new InputLayoutDesc
                    {
                        PInputElementDescs = pInput,
                        NumElements = 4
                    };

                    var rasterizer = new RasterizerDesc
                    {
                        FillMode = FillMode.Solid,
                        CullMode = CullMode.None,
                        FrontCounterClockwise = false,
                        DepthBias = 0,
                        DepthBiasClamp = 0,
                        SlopeScaledDepthBias = 0,
                        DepthClipEnable = true,
                        MultisampleEnable = false,
                        AntialiasedLineEnable = false,
                        ForcedSampleCount = 0,
                        ConservativeRaster = ConservativeRasterizationMode.Off
                    };

                    var blend = new BlendDesc
                    {
                        AlphaToCoverageEnable = false,
                        IndependentBlendEnable = false
                    };

                    for (int i = 0; i < 8; i++)
                    {
                        blend.RenderTarget[i] = new RenderTargetBlendDesc
                        {
                            BlendEnable = false,
                            LogicOpEnable = false,
                            SrcBlend = Blend.One,
                            DestBlend = Blend.Zero,
                            BlendOp = BlendOp.Add,
                            SrcBlendAlpha = Blend.One,
                            DestBlendAlpha = Blend.Zero,
                            BlendOpAlpha = BlendOp.Add,
                            LogicOp = LogicOp.Noop,
                            RenderTargetWriteMask = (byte)ColorWriteEnable.All
                        };
                    }

                    var depthStencil = new DepthStencilDesc
                    {
                        DepthEnable = true,
                        DepthWriteMask = (DepthWriteMask)1,
                        DepthFunc = (ComparisonFunc)2,
                        StencilEnable = false
                    };

                    var pso = new GraphicsPipelineStateDesc
                    {
                        PRootSignature = rootSignature,
                        VS = new ShaderBytecode
                        {
                            PShaderBytecode = pVS,
                            BytecodeLength = (nuint)vsBytecode.Length
                        },
                        PS = new ShaderBytecode
                        {
                            PShaderBytecode = pPS,
                            BytecodeLength = (nuint)psBytecode.Length
                        },
                        BlendState = blend,
                        SampleMask = uint.MaxValue,
                        RasterizerState = rasterizer,
                        DepthStencilState = depthStencil,
                        InputLayout = inputLayout,
                        PrimitiveTopologyType = PrimitiveTopologyType.Triangle,
                        NumRenderTargets = 1,
                        SampleDesc = new SampleDesc(1, 0),
                        DSVFormat = (Format)40
                    };
                    pso.RTVFormats[0] = Format.FormatR8G8B8A8Unorm;

                    var hr = device.CreateGraphicsPipelineState(&pso, out pipelineState);
                    if (hr < 0)
                        Marshal.ThrowExceptionForHR(hr);
                }
            }
            finally
            {
                Marshal.FreeCoTaskMem((IntPtr)inputElements[0].SemanticName);
                Marshal.FreeCoTaskMem((IntPtr)inputElements[1].SemanticName);
                Marshal.FreeCoTaskMem((IntPtr)inputElements[2].SemanticName);
                Marshal.FreeCoTaskMem((IntPtr)inputElements[3].SemanticName);
            }
        }
        catch (Exception ex)
        {
            LastError = "SetPipeline failed: " + ex.Message;
            throw;
        }
    }

    private void CreateCommandObjects()
    {
        try
        {
            for (int i = 0; i < commandAllocators.Length; i++)
            {
                var hr = device.CreateCommandAllocator(CommandListType.Direct, out commandAllocators[i]);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);
            }

            var hr2 = device.CreateCommandList(0, CommandListType.Direct, commandAllocators[0], pipelineState, out commandList);
            if (hr2 < 0)
                Marshal.ThrowExceptionForHR(hr2);
            commandList.Close();
        }
        catch (Exception ex)
        {
            LastError = "CreateCommandObjects failed: " + ex.Message;
            throw;
        }
    }

    private void CreateFence()
    {
        try
        {
            var hr = device.CreateFence(0, FenceFlags.None, out fence);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);
            fenceValue = 0;

            fenceEvent = CreateEvent(IntPtr.Zero, false, false, null);
            if (fenceEvent == IntPtr.Zero)
                throw new System.ComponentModel.Win32Exception();
        }
        catch (Exception ex)
        {
            LastError = "CreateFence failed: " + ex.Message;
            throw;
        }
    }

    private void WaitForGpu()
    {
        try
        {
            fenceValue++;
            var hr = commandQueue.Signal(fence, fenceValue);
            if (hr < 0)
                Marshal.ThrowExceptionForHR(hr);

            if (fence.GetCompletedValue() < fenceValue)
            {
                var fence1 = new ComPtr<ID3D12Fence1>((ID3D12Fence1*)fence.Handle);
                hr = fence1.SetEventOnCompletion(fenceValue, (void*)fenceEvent);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);
                WaitForSingleObject(fenceEvent, 0xFFFFFFFF);
            }
        }
        catch (Exception ex)
        {
            LastError = "WaitForGpu failed: " + ex.Message;
            throw;
        }
    }

    private void WaitForFrame(int index)
    {
        try
        {
            ulong target = frameFenceValues[index];
            if (target == 0) return;

            if (fence.GetCompletedValue() < target)
            {
                var fence1 = new ComPtr<ID3D12Fence1>((ID3D12Fence1*)fence.Handle);
                var hr = fence1.SetEventOnCompletion(target, (void*)fenceEvent);
                if (hr < 0)
                    Marshal.ThrowExceptionForHR(hr);
                WaitForSingleObject(fenceEvent, 0xFFFFFFFF);
            }
        }
        catch (Exception ex)
        {
            LastError = "WaitForFrame failed: " + ex.Message;
            throw;
        }
    }

    private static void Multiply4X4(float* a, float* b, float* result)
    {
        for (int row = 0; row < 4; row++)
        {
            for (int col = 0; col < 4; col++)
            {
                float sum = 0f;
                for (int k = 0; k < 4; k++)
                {
                    sum += a[row * 4 + k] * b[k * 4 + col];
                }
                result[row * 4 + col] = sum;
            }
        }
    }

    public void Render()
    {
        try
        {
            if (swapChain.Handle == null ||
                renderTargets0.Handle == null || renderTargets1.Handle == null ||
                depthStencilBuffer.Handle == null)
            {
                return;
            }

            int index = (int)swapChain.GetCurrentBackBufferIndex();

            ID3D12Resource* target = index == 0 ? renderTargets0 : renderTargets1;
            var rtv = rtvHeap.GetCPUDescriptorHandleForHeapStart();
            rtv.Ptr += (nuint)index * rtvIncrement;

            WaitForFrame(index);

            commandAllocators[index].Reset();
            commandList.Reset(commandAllocators[index], pipelineState);

            var viewport = new Viewport
            {
                TopLeftX = 0,
                TopLeftY = 0,
                Width = width,
                Height = height,
                MinDepth = 0.0f,
                MaxDepth = 1.0f
            };
            commandList.RSSetViewports(1, &viewport);

            var scissorRect = new Box2D<int>(0, 0, width, height);
            commandList.RSSetScissorRects(1, &scissorRect);

            var barrier = new ResourceBarrier
            {
                Type = ResourceBarrierType.Transition,
                Flags = ResourceBarrierFlags.None,
                Transition = new ResourceTransitionBarrier
                {
                    PResource = target,
                    Subresource = D3D12.ResourceBarrierAllSubresources,
                    StateBefore = ResourceStates.Present,
                    StateAfter = ResourceStates.RenderTarget
                }
            };

            commandList.ResourceBarrier(1, &barrier);

            float* clear = stackalloc float[4];
            clear[0] = 0.035f;
            clear[1] = 0.045f;
            clear[2] = 0.075f;
            clear[3] = 1.0f;

            CpuDescriptorHandle rtvHandle = rtv;
            CpuDescriptorHandle dsvHandle = dsvHeap.GetCPUDescriptorHandleForHeapStart();
            commandList.OMSetRenderTargets(1, &rtvHandle, false, &dsvHandle);

            var rawCommandList = (ID3D12GraphicsCommandList*)commandList.Handle;
            rawCommandList->ClearRenderTargetView(rtv, clear, 0, null);
            rawCommandList->ClearDepthStencilView(dsvHandle, (ClearFlags)0x1, 1.0f, 0, 0, null);

            commandList.SetGraphicsRootSignature(rootSignature);

            ID3D12DescriptorHeap* srvHeapPtr = (ID3D12DescriptorHeap*)srvHeap.Handle;
            commandList.SetDescriptorHeaps(1, &srvHeapPtr);
            commandList.SetGraphicsRootDescriptorTable(1, srvHeap.GetGPUDescriptorHandleForHeapStart());

            // --- Orbit camera: eye orbits around 'target' at 'distance' ---
            float cosYaw = MathF.Cos(yaw), sinYaw = MathF.Sin(yaw);
            float cosPitch = MathF.Cos(pitch), sinPitch = MathF.Sin(pitch);

            float fx = -sinYaw * cosPitch;
            float fy = -sinPitch;
            float fz = cosYaw * cosPitch;

            float eyeX = targetX - fx * distance;
            float eyeY = targetY - fy * distance;
            float eyeZ = targetZ - fz * distance;

            float rx = fz;
            float ry = 0f;
            float rz = -fx;
            float rlen = MathF.Sqrt(rx * rx + ry * ry + rz * rz);
            if (rlen > 0.0001f) { rx /= rlen; ry /= rlen; rz /= rlen; }

            float ux = fy * rz - fz * ry;
            float uy = fz * rx - fx * rz;
            float uz = fx * ry - fy * rx;

            float* view = stackalloc float[16];
            view[0] = rx; view[1] = ry; view[2] = rz; view[3] = -(rx * eyeX + ry * eyeY + rz * eyeZ);
            view[4] = ux; view[5] = uy; view[6] = uz; view[7] = -(ux * eyeX + uy * eyeY + uz * eyeZ);
            view[8] = fx; view[9] = fy; view[10] = fz; view[11] = -(fx * eyeX + fy * eyeY + fz * eyeZ);
            view[12] = 0f; view[13] = 0f; view[14] = 0f; view[15] = 1f;

            // --- Perspective projection ---
            float aspect = height != 0 ? (float)width / height : 1f;
            float fovY = MathF.PI / 3f;
            float nearZ = 0.1f;
            float farZ = 100f;
            float yScale = 1f / MathF.Tan(fovY / 2f);
            float xScale = yScale / aspect;

            float* proj = stackalloc float[16];
            for (int i = 0; i < 16; i++) proj[i] = 0f;
            proj[0] = xScale;
            proj[5] = yScale;
            proj[10] = farZ / (farZ - nearZ);
            proj[11] = -nearZ * farZ / (farZ - nearZ);
            proj[14] = 1f;

            float* mvp = stackalloc float[16];
            Multiply4X4(proj, view, mvp);

            // --- Compute camera-relative light direction (upper-left) ---
            float lx = -rx + ux;
            float ly = -ry + uy;
            float lz = -rz + uz;
            float len = MathF.Sqrt(lx*lx + ly*ly + lz*lz);
            if (len > 0.0001f) { lx /= len; ly /= len; lz /= len; }

            // Build constant buffer: 16 MVP + 4 lightDir
            // lightDir.w = useLighting ? 1 : 0
            float* constants = stackalloc float[20];
            for (int i = 0; i < 16; i++) constants[i] = mvp[i];

            constants[16] = lx;
            constants[17] = ly;
            constants[18] = lz;
            constants[19] = _useLighting ? 1.0f : 0.0f;

            commandList.SetGraphicsRoot32BitConstants(0, 20, constants, 0);

            commandList.IASetPrimitiveTopology((D3DPrimitiveTopology)4);

            var vbv = new VertexBufferView
            {
                BufferLocation = vertexBuffer.GetGPUVirtualAddress(),
                SizeInBytes = (uint)(sizeof(Vertex) * vertexCount),
                StrideInBytes = (uint)sizeof(Vertex)
            };

            var ibv = new IndexBufferView
            {
                BufferLocation = indexBuffer.GetGPUVirtualAddress(),
                SizeInBytes = (uint)(sizeof(ushort) * indexCount),
                Format = (Format)57
            };

            commandList.IASetVertexBuffers(0, 1, &vbv);
            commandList.IASetIndexBuffer(&ibv);
            commandList.DrawIndexedInstanced(indexCount, 1, 0, 0, 0);

            barrier.Transition.StateBefore = ResourceStates.RenderTarget;
            barrier.Transition.StateAfter = ResourceStates.Present;
            commandList.ResourceBarrier(1, &barrier);

            commandList.Close();

            ID3D12CommandList* list = (ID3D12CommandList*)commandList.Handle;
            commandQueue.ExecuteCommandLists(1, &list);
            swapChain.Present(0, 0);

            fenceValue++;
            var signalHr = commandQueue.Signal(fence, fenceValue);
            if (signalHr < 0)
                Marshal.ThrowExceptionForHR(signalHr);
            frameFenceValues[index] = fenceValue;

            double elapsedSeconds = fpsStopwatch.Elapsed.TotalSeconds;
            fpsStopwatch.Restart();
            fpsAccumulatedSeconds += elapsedSeconds;
            fpsFrameCount++;

            if (fpsAccumulatedSeconds >= 0.25)
            {
                CurrentFps = (float)(fpsFrameCount / fpsAccumulatedSeconds);
                fpsFrameCount = 0;
                fpsAccumulatedSeconds = 0;
            }
        }
        catch (Exception ex)
        {
            LastError = "Render failed: " + ex.Message;
            throw;
        }
    }

    public void Resize(int w, int h)
    {
        try
        {
            if (w <= 0 || h <= 0) return;
            if (swapChain.Handle == null) return;
            if (w == width && h == height) return;

            WaitForGpu();

            renderTargets0.Dispose();
            renderTargets0 = default;
            renderTargets1.Dispose();
            renderTargets1 = default;
            depthStencilBuffer.Dispose();
            depthStencilBuffer = default;

            swapChain.Dispose();
            swapChain = default;
            factory.Dispose();
            factory = default;

            width = w;
            height = h;

            CreateSwapChain(windowHandle);
            CreateRenderTargets();
            CreateDepthResource();
        }
        catch (Exception ex)
        {
            LastError = "Resize failed: " + ex.Message;
            throw;
        }
    }

    public void Dispose()
    {
        try
        {
            if (fenceEvent != IntPtr.Zero)
            {
                WaitForGpu();
                CloseHandle(fenceEvent);
                fenceEvent = IntPtr.Zero;
            }

            fence.Dispose();
            commandList.Dispose();
            commandAllocators[0].Dispose();
            commandAllocators[1].Dispose();
            pipelineState.Dispose();
            rootSignature.Dispose();
            vertexBuffer.Dispose();
            indexBuffer.Dispose();
            textureResource.Dispose();
            srvHeap.Dispose();
            renderTargets0.Dispose();
            renderTargets1.Dispose();
            rtvHeap.Dispose();
            depthStencilBuffer.Dispose();
            dsvHeap.Dispose();
            swapChain.Dispose();
            factory.Dispose();
            commandQueue.Dispose();
            device.Dispose();

            dxgi?.Dispose();
            d3d12?.Dispose();
        }
        catch (Exception ex)
        {
            LastError = "Dispose failed: " + ex.Message;
        }
    }
}
'@

# ============================================================
# Compile bridge
# ============================================================

Write-Host "Compiling D3D12 bridge..." -ForegroundColor Cyan

$tree = [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText(
    $bridgeSource
)

$options =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilationOptions]::new(
        [Microsoft.CodeAnalysis.OutputKind]::DynamicallyLinkedLibrary
    )

$options = $options.WithAllowUnsafe($true)

$compilation =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create(
        'SilkD3D12TriangleBridge' + [System.Random]::new().Next(),
        [Microsoft.CodeAnalysis.SyntaxTree[]]@($tree),
        $references,
        $options
    )

$stream = [System.IO.MemoryStream]::new()

$result = $compilation.Emit($stream)

if (-not $result.Success) {
    $builder = [System.Text.StringBuilder]::new()

    foreach ($diagnostic in $result.Diagnostics) {
        if (
            $diagnostic.Severity -eq
            [Microsoft.CodeAnalysis.DiagnosticSeverity]::Error
        ) {
            $builder.AppendLine(
                $diagnostic.ToString()
            ) | Out-Null
        }
    }

    throw (
        "C# D3D12 bridge compilation failed:`n" +
        $builder.ToString()
    )
}

$stream.Position = 0

$bridgeAssembly =
    [System.Runtime.Loader.AssemblyLoadContext]::Default.LoadFromStream(
        $stream
    )

$rendererType = $bridgeAssembly.GetType(
    'TriangleRenderer'
)

if ($null -eq $rendererType) {
    throw 'TriangleRenderer was not found.'
}

Write-Host "Bridge compiled successfully!" -ForegroundColor Green

# ============================================================
# Shader compiler
# ============================================================

$shaderSource = @'
using System;
using System.Runtime.InteropServices;

public static class ShaderCompiler
{
    [DllImport(
        "d3dcompiler_47.dll",
        CallingConvention = CallingConvention.StdCall)]
    private static extern int D3DCompile(
        string source,
        UIntPtr sourceLength,
        string sourceName,
        IntPtr defines,
        IntPtr include,
        string entryPoint,
        string target,
        uint flags1,
        uint flags2,
        out IntPtr code,
        out IntPtr error);

    public static byte[] Compile(
        string source,
        string entry,
        string target)
    {
        IntPtr code;
        IntPtr error;

        int hr = D3DCompile(
            source,
            (UIntPtr)System.Text.Encoding.UTF8.GetByteCount(source),
            "triangle.hlsl",
            IntPtr.Zero,
            IntPtr.Zero,
            entry,
            target,
            0,
            0,
            out code,
            out error);

        if (hr < 0)
        {
            string message =
                "D3DCompile failed: 0x" +
                hr.ToString("X8");

            if (error != IntPtr.Zero)
            {
                IntPtr vtable = Marshal.ReadIntPtr(error);

                IntPtr getPointer =
                    Marshal.ReadIntPtr(
                        vtable,
                        IntPtr.Size * 3);

                IntPtr getSize =
                    Marshal.ReadIntPtr(
                        vtable,
                        IntPtr.Size * 4);

                var pointerDelegate =
                    Marshal.GetDelegateForFunctionPointer<
                        GetPointerDelegate>(getPointer);

                var sizeDelegate =
                    Marshal.GetDelegateForFunctionPointer<
                        GetSizeDelegate>(getSize);

                IntPtr pointer =
                    pointerDelegate(error);

                UIntPtr size =
                    sizeDelegate(error);

                if (pointer != IntPtr.Zero)
                {
                    message +=
                        Environment.NewLine +
                        Marshal.PtrToStringAnsi(
                            pointer,
                            checked((int)size));
                }

                Marshal.Release(error);
            }

            throw new InvalidOperationException(message);
        }

        try
        {
            IntPtr vtable = Marshal.ReadIntPtr(code);

            IntPtr getPointer =
                Marshal.ReadIntPtr(
                    vtable,
                    IntPtr.Size * 3);

            IntPtr getSize =
                Marshal.ReadIntPtr(
                    vtable,
                    IntPtr.Size * 4);

            var pointerDelegate =
                Marshal.GetDelegateForFunctionPointer<
                    GetPointerDelegate>(getPointer);

            var sizeDelegate =
                Marshal.GetDelegateForFunctionPointer<
                    GetSizeDelegate>(getSize);

            IntPtr pointer =
                pointerDelegate(code);

            UIntPtr size =
                sizeDelegate(code);

            byte[] bytes = new byte[
                checked((int)size)
            ];

            Marshal.Copy(
                pointer,
                bytes,
                0,
                bytes.Length);

            return bytes;
        }
        finally
        {
            Marshal.Release(code);
        }
    }

    [UnmanagedFunctionPointer(
        CallingConvention.StdCall)]
    private delegate IntPtr GetPointerDelegate(
        IntPtr self);

    [UnmanagedFunctionPointer(
        CallingConvention.StdCall)]
    private delegate UIntPtr GetSizeDelegate(
        IntPtr self);
}
'@

$shaderTree =
    [Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText(
        $shaderSource
    )

$shaderCompilation =
    [Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create(
        'ShaderCompilerD3D12' + [System.Random]::new().Next(),
        [Microsoft.CodeAnalysis.SyntaxTree[]]@($shaderTree),
        $references,
        $options
    )

$shaderStream = [System.IO.MemoryStream]::new()

$shaderResult = $shaderCompilation.Emit($shaderStream)

if (-not $shaderResult.Success) {
    $builder = [System.Text.StringBuilder]::new()

    foreach ($diagnostic in $shaderResult.Diagnostics) {
        if (
            $diagnostic.Severity -eq
            [Microsoft.CodeAnalysis.DiagnosticSeverity]::Error
        ) {
            $builder.AppendLine(
                $diagnostic.ToString()
            ) | Out-Null
        }
    }

    throw (
        "Shader compiler bridge compilation failed:`n" +
        $builder.ToString()
    )
}

$shaderStream.Position = 0

$shaderAssembly =
    [System.Runtime.Loader.AssemblyLoadContext]::Default.LoadFromStream(
        $shaderStream
    )

$shaderCompilerType = $shaderAssembly.GetType(
    'ShaderCompiler'
)

$compileMethod = $shaderCompilerType.GetMethod(
    'Compile'
)

Write-Host "Shader compiler compiled successfully!" -ForegroundColor Green

# ============================================================
# HLSL with toggleable diffuse light
# ============================================================

$vertexShader = @'
cbuffer TransformBuffer : register(b0)
{
    row_major float4x4 mvp;
    float4 lightDir;   // w = lighting toggle (1.0 = on, 0.0 = off)
};

struct VSInput
{
    float3 Position : POSITION;
    float3 Color    : COLOR;
    float2 UV       : TEXCOORD0;
    float3 Normal   : NORMAL;
};

struct VSOutput
{
    float4 Position : SV_POSITION;
    float3 Color    : COLOR;
    float2 UV       : TEXCOORD0;
    float3 Normal   : NORMAL;
};

VSOutput main(VSInput input)
{
    VSOutput output;

    output.Position = mul(mvp, float4(input.Position, 1.0));

    output.Color = input.Color;
    output.UV = input.UV;
    output.Normal = normalize(input.Normal);

    return output;
}
'@

$pixelShader = @'
cbuffer TransformBuffer : register(b0)
{
    row_major float4x4 mvp;
    float4 lightDir;   // w = lighting toggle
};

Texture2D tex : register(t0);
SamplerState samp : register(s0);

struct PSInput
{
    float4 Position : SV_POSITION;
    float3 Color    : COLOR;
    float2 UV       : TEXCOORD0;
    float3 Normal   : NORMAL;
};

float4 main(PSInput input) : SV_TARGET
{
    float4 texColor = tex.Sample(samp, input.UV);

    // If lighting is off (lightDir.w == 0), just output texture
    if (lightDir.w < 0.5)
    {
        return texColor;
    }

    // Lighting on: diffuse + ambient
    float3 N = normalize(input.Normal);
    float3 L = normalize(lightDir.xyz);

    float diff = max(dot(N, L), 0.0);
    float3 diffuse = diff * float3(1.0, 1.0, 1.0);
    float3 ambient = 0.08 * float3(1.0, 1.0, 1.0);
    float3 lightColor = ambient + diffuse;

    float3 finalColor = texColor.rgb * lightColor;
    return float4(finalColor, 1.0);
}
'@

Write-Host "Compiling vertex shader..." -ForegroundColor Cyan
$vs = $compileMethod.Invoke(
    $null,
    @(
        $vertexShader,
        'main',
        'vs_5_0'
    )
)

Write-Host "Compiling pixel shader..." -ForegroundColor Cyan
$ps = $compileMethod.Invoke(
    $null,
    @(
        $pixelShader,
        'main',
        'ps_5_0'
    )
)

Write-Host "Shaders compiled successfully!" -ForegroundColor Green

# ============================================================
# WinForms
# ============================================================

[System.Reflection.Assembly]::Load(
    'System.Windows.Forms'
) | Out-Null

[System.Reflection.Assembly]::Load(
    'System.Drawing'
) | Out-Null

# ============================================================
# Render loop helper (PeekMessage-based Application.Idle loop)
# ============================================================

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

namespace RenderLoopHelper
{
    [StructLayout(LayoutKind.Sequential)]
    public struct NativeMessage
    {
        public IntPtr Handle;
        public uint Message;
        public IntPtr WParam;
        public IntPtr LParam;
        public uint Time;
        public int X;
        public int Y;
    }

    public static class NativeMethods
    {
        [DllImport("user32.dll", CharSet = CharSet.Auto)]
        public static extern bool PeekMessage(
            out NativeMessage msg,
            IntPtr hWnd,
            uint messageFilterMin,
            uint messageFilterMax,
            uint flags);
    }
}
'@

function Test-AppStillIdle {
    $msg = New-Object RenderLoopHelper.NativeMessage
    return -not [RenderLoopHelper.NativeMethods]::PeekMessage(
        [ref]$msg, [IntPtr]::Zero, 0, 0, 0
    )
}

$script:rendererReady = $false
$script:lightingEnabled = $true  # default on

$form = [System.Windows.Forms.Form]::new()
$form.Text = 'Silk.NET 2.22.0 - Diffuse Light (Press L to toggle)'
$form.ClientSize = [System.Drawing.Size]::new(640, 640)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::Sizable
$form.KeyPreview = $true

$setStyleMethod = $form.GetType().GetMethod(
    'SetStyle',
    [System.Reflection.BindingFlags]('NonPublic', 'Instance')
)
$controlStyles =
    [System.Windows.Forms.ControlStyles]::AllPaintingInWmPaint -bor
    [System.Windows.Forms.ControlStyles]::UserPaint -bor
    [System.Windows.Forms.ControlStyles]::Opaque -bor
    [System.Windows.Forms.ControlStyles]::ResizeRedraw
$setStyleMethod.Invoke($form, @($controlStyles, $true))

# ============================================================
# FPS overlay
# ============================================================

$fpsLabel = [System.Windows.Forms.Label]::new()
$fpsLabel.AutoSize = $true
$fpsLabel.BackColor = [System.Drawing.Color]::Black
$fpsLabel.ForeColor = [System.Drawing.Color]::Lime
$fpsLabel.Font = [System.Drawing.Font]::new('Consolas', 11, [System.Drawing.FontStyle]::Bold)
$fpsLabel.Location = [System.Drawing.Point]::new(8, 8)
$fpsLabel.Text = 'FPS: --'
$form.Controls.Add($fpsLabel)
$fpsLabel.BringToFront()

# ============================================================
# Controls info overlay (new)
# ============================================================

$infoLabel = [System.Windows.Forms.Label]::new()
$infoLabel.AutoSize = $true
$infoLabel.BackColor = [System.Drawing.Color]::Black
$infoLabel.ForeColor = [System.Drawing.Color]::LightGray
$infoLabel.Font = [System.Drawing.Font]::new('Consolas', 9, [System.Drawing.FontStyle]::Regular)
$infoLabel.Location = [System.Drawing.Point]::new(8, 28)  # below FPS label
$infoLabel.Text = 'L: toggle lighting | Left-drag: orbit | Right-drag: pan | Scroll: zoom'
$form.Controls.Add($infoLabel)
$infoLabel.BringToFront()

$fpsTimer = [System.Windows.Forms.Timer]::new()
$fpsTimer.Interval = 200
$fpsTimer.Add_Tick(
    {
        if ($script:rendererReady -and $null -ne $renderer) {
            $fpsLabel.Text = 'FPS: ' + $renderer.CurrentFps.ToString('F1')
        }
    }
)
$fpsTimer.Start()

$renderer = [System.Activator]::CreateInstance($rendererType)

# ============================================================
# Camera & Auto-Spin State
# ============================================================

$script:dragMode = 'none'
$script:lastMouseX = 0
$script:lastMouseY = 0
$script:yaw = 0.0
$script:pitch = 0.35
$script:distance = 3.0
$script:targetX = 0.0
$script:targetY = 0.0
$script:targetZ = 0.0
$script:mouseSensitivity = 0.01
$script:maxPitch = 1.48
$script:panSensitivity = 0.0025
$script:minDistance = 1.2
$script:maxDistance = 20.0

$script:autoSpin = $true
$script:spinSpeed = 0.6
$script:spinStopwatch = [System.Diagnostics.Stopwatch]::StartNew()
$script:lastSpinTime = 0.0

function Update-Camera {
    try {
        $renderer.SetCamera(
            [float]$script:yaw,
            [float]$script:pitch,
            [float]$script:distance,
            [float]$script:targetX,
            [float]$script:targetY,
            [float]$script:targetZ
        )
    }
    catch {
        Write-Host "ERROR updating camera:" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}

# Toggle lighting with 'L' key
$form.Add_KeyDown(
    [System.Windows.Forms.KeyEventHandler]{
        param($sender, $e)
        if ($e.KeyCode -eq [System.Windows.Forms.Keys]::L) {
            $script:lightingEnabled = -not $script:lightingEnabled
            $renderer.SetLightingEnabled($script:lightingEnabled)
            Write-Host "Lighting toggled: $($script:lightingEnabled)" -ForegroundColor Yellow
        }
        if ($e.KeyCode -eq [System.Windows.Forms.Keys]::Space) {
            $script:autoSpin = -not $script:autoSpin
        }
    }
)

$form.Add_Shown(
    [System.EventHandler]{
        param($sender, $args)

        try {
            Write-Host "Initializing renderer..." -ForegroundColor Cyan
            $renderer.Initialize(
                $form.Handle,
                [int]$form.ClientSize.Width,
                [int]$form.ClientSize.Height
            )

            Write-Host "Setting pipeline..." -ForegroundColor Cyan
            $renderer.SetPipeline(
                [byte[]]$vs,
                [byte[]]$ps
            )

            Update-Camera

            Write-Host "Rendering first frame..." -ForegroundColor Cyan
            $renderer.Render()
            Write-Host "✓ First frame rendered successfully!" -ForegroundColor Green

            $script:rendererReady = $true
        }
        catch {
            $errorMessage = $_.Exception.Message
            $errorStack = $_.Exception.StackTrace
            
            $lastError = $renderer.LastError
            if (-not [string]::IsNullOrEmpty($lastError)) {
                $errorMessage = $lastError
            }

            Write-Host "ERROR in Shown handler:" -ForegroundColor Red
            Write-Host $errorMessage -ForegroundColor Red
            Write-Host $errorStack -ForegroundColor Red
            
            [System.Windows.Forms.MessageBox]::Show(
                $errorMessage,
                "D3D12 Triangle Error",
                [System.Windows.Forms.MessageBoxButtons]::OK,
                [System.Windows.Forms.MessageBoxIcon]::Error
            )
            $form.Close()
        }
    }
)

$resizeDebounceTimer = [System.Windows.Forms.Timer]::new()
$resizeDebounceTimer.Interval = 15

$resizeDebounceTimer.Add_Tick(
    {
        $resizeDebounceTimer.Stop()

        try {
            if (
                (-not $script:rendererReady) -or
                ($null -eq $renderer) -or
                ($form.WindowState -eq
                    [System.Windows.Forms.FormWindowState]::Minimized)
            ) {
                return
            }

            $renderer.Resize(
                [int]$form.ClientSize.Width,
                [int]$form.ClientSize.Height
            )

            $renderer.Render()
        }
        catch {
            Write-Host "ERROR in resize handler:" -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor Red
            $script:rendererReady = $false
        }
    }
)

$form.Add_ClientSizeChanged(
    [System.EventHandler]{
        param($sender, $args)
        $resizeDebounceTimer.Stop()
        $resizeDebounceTimer.Start()
    }
)

$form.Add_MouseDown(
    [System.Windows.Forms.MouseEventHandler]{
        param($sender, $e)

        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $script:dragMode = 'orbit'
            $script:lastMouseX = $e.X
            $script:lastMouseY = $e.Y
            $form.Cursor = [System.Windows.Forms.Cursors]::SizeAll
        }
        elseif ($e.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
            $script:dragMode = 'pan'
            $script:lastMouseX = $e.X
            $script:lastMouseY = $e.Y
            $form.Cursor = [System.Windows.Forms.Cursors]::Hand
        }
    }
)

$form.Add_MouseMove(
    [System.Windows.Forms.MouseEventHandler]{
        param($sender, $e)

        if ($script:dragMode -eq 'none' -or -not $script:rendererReady) {
            return
        }

        $deltaX = $e.X - $script:lastMouseX
        $deltaY = $e.Y - $script:lastMouseY
        $script:lastMouseX = $e.X
        $script:lastMouseY = $e.Y

        if ($script:dragMode -eq 'orbit') {
            $script:yaw += $deltaX * $script:mouseSensitivity
            $script:pitch += $deltaY * $script:mouseSensitivity

            if ($script:pitch -gt $script:maxPitch) {
                $script:pitch = $script:maxPitch
            }
            if ($script:pitch -lt -$script:maxPitch) {
                $script:pitch = -$script:maxPitch
            }
        }
        elseif ($script:dragMode -eq 'pan') {
            $cosYaw = [Math]::Cos($script:yaw)
            $sinYaw = [Math]::Sin($script:yaw)
            $cosPitch = [Math]::Cos($script:pitch)
            $sinPitch = [Math]::Sin($script:pitch)

            $fx = -$sinYaw * $cosPitch
            $fy = -$sinPitch
            $fz = $cosYaw * $cosPitch

            $rx = $fz
            $ry = 0.0
            $rz = -$fx
            $rlen = [Math]::Sqrt(($rx * $rx) + ($ry * $ry) + ($rz * $rz))
            if ($rlen -gt 0.0001) {
                $rx = $rx / $rlen
                $ry = $ry / $rlen
                $rz = $rz / $rlen
            }

            $ux = ($fy * $rz) - ($fz * $ry)
            $uy = ($fz * $rx) - ($fx * $rz)
            $uz = ($fx * $ry) - ($fy * $rx)

            $panAmount = $script:distance * $script:panSensitivity

            $script:targetX -= $rx * $deltaX * $panAmount
            $script:targetY -= $ry * $deltaX * $panAmount
            $script:targetZ -= $rz * $deltaX * $panAmount

            $script:targetX += $ux * $deltaY * $panAmount
            $script:targetY += $uy * $deltaY * $panAmount
            $script:targetZ += $uz * $deltaY * $panAmount
        }

        Update-Camera
    }
)

$form.Add_MouseUp(
    [System.Windows.Forms.MouseEventHandler]{
        param($sender, $e)

        if (
            $e.Button -eq [System.Windows.Forms.MouseButtons]::Left -or
            $e.Button -eq [System.Windows.Forms.MouseButtons]::Right
        ) {
            $script:dragMode = 'none'
            $form.Cursor = [System.Windows.Forms.Cursors]::Default
        }
    }
)

$form.Add_MouseWheel(
    [System.Windows.Forms.MouseEventHandler]{
        param($sender, $e)

        if (-not $script:rendererReady) {
            return
        }

        $zoomFactor = 1.0 - ($e.Delta / 1200.0)
        $script:distance *= $zoomFactor

        if ($script:distance -lt $script:minDistance) {
            $script:distance = $script:minDistance
        }
        if ($script:distance -gt $script:maxDistance) {
            $script:distance = $script:maxDistance
        }

        Update-Camera
    }
)

$form.Add_FormClosing(
    [System.Windows.Forms.FormClosingEventHandler]{
        param($sender, $args)
        $script:rendererReady = $false
        $fpsTimer.Stop()
        $resizeDebounceTimer.Stop()
    }
)

$form.Add_FormClosed(
    [System.Windows.Forms.FormClosedEventHandler]{
        param($sender, $args)

        try {
            if ($null -ne $renderer) {
                $renderer.Dispose()
            }
        }
        catch {
            Write-Host "ERROR in FormClosed handler:" -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor Red
        }
    }
)

# ============================================================
# Continuous Render & Auto-Spin Loop
# ============================================================
[System.Windows.Forms.Application]::add_Idle(
    [System.EventHandler]{
        param($sender, $args)

        while (Test-AppStillIdle) {
            if (
                (-not $script:rendererReady) -or
                ($null -eq $renderer) -or
                ($form.WindowState -eq
                    [System.Windows.Forms.FormWindowState]::Minimized)
            ) {
                break
            }

            try {
                $currentTime = $script:spinStopwatch.Elapsed.TotalSeconds
                $deltaTime = $currentTime - $script:lastSpinTime
                $script:lastSpinTime = $currentTime

                if ($script:autoSpin -and $script:dragMode -ne 'orbit') {
                    $script:yaw += $deltaTime * $script:spinSpeed
                    if ($script:yaw -ge ([Math]::PI * 2)) {
                        $script:yaw -= ([Math]::PI * 2)
                    }
                    Update-Camera
                }

                $renderer.Render()
            }
            catch {
                Write-Host "ERROR in render loop:" -ForegroundColor Red
                Write-Host $_.Exception.Message -ForegroundColor Red
                $script:rendererReady = $false
                break
            }
        }
    }
)


Write-Host "Starting application..." -ForegroundColor Cyan
Write-Host "Press L to toggle lighting on/off" -ForegroundColor Yellow
[System.Windows.Forms.Application]::Run($form)

}

function func_wpf_xaml2
{
<# Author      : Jim Moyle @jimmoyle   GitHub      : https://github.com/JimMoyle/GUIDemo #>

<# syntax which Visual Studio 2015 creates #>
$inputXML = @'
<Window x:Name="MyWindow" x:Class="GUIDemo.MainWindow"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        xmlns:d="http://schemas.microsoft.com/expression/blend/2008"
        xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006"
        xmlns:local="clr-namespace:GUIDemo"
        mc:Ignorable="d"
        Title="MainWindow" Height="350" Width="525">
    <Grid Background="#FF1187A8" RenderTransformOrigin="0.216,0.276">
        <Button x:Name="MyButton" Content="Run Program" HorizontalAlignment="Left" Margin="295,224,0,0" VerticalAlignment="Top" Width="75" RenderTransformOrigin="3.948,-3.193"/>
        <Image x:Name="Myimage" HorizontalAlignment="Left" Height="100" Margin="104,72,0,0" VerticalAlignment="Top" Width="100"/>
        <TextBox x:Name="MyTextBox" HorizontalAlignment="Left" Height="23" Margin="86,222,0,0" TextWrapping="Wrap" VerticalAlignment="Top" Width="157"/>
        <TextBlock HorizontalAlignment="Left" Margin="295,72,0,0" TextWrapping="Wrap" Text="@jimmoyle" VerticalAlignment="Top" FontSize="24"/>
    </Grid>
</Window>
'@


#========================================================
#code from previous script
#========================================================

#Add in the frameworks so that we can create the WPF GUI
Add-Type -AssemblyName presentationframework, presentationcore
#Create empty hashtable into which we will place the GUI objects
$wpf = @{ }
#Grab the content of the Visual Studio xaml file as a string
#$inputXML = Get-Content -Path ".\WPFGUIinTenLines\MainWindow.xaml"
#clean up xml there is syntax which Visual Studio 2015 creates which PoSH can't understand
$inputXMLClean = $inputXML -replace 'mc:Ignorable="d"','' -replace "x:N",'N' -replace 'x:Class=".*?"','' -replace 'd:DesignHeight="\d*?"','' -replace 'd:DesignWidth="\d*?"',''
#change string variable into xml
[xml]$xaml = $inputXMLClean
$reader = New-Object System.Xml.XmlNodeReader $xaml
#read xml data into xaml node reader object
$tempform = [Windows.Markup.XamlReader]::Load($reader)
#select each named node using an Xpath expression.
$namedNodes = $xaml.SelectNodes("//*[@*[contains(translate(name(.),'n','N'),'Name')]]")
#add all the named nodes as members to the $wpf variable, this also adds in the correct type for the objects.
$namedNodes | ForEach-Object {$wpf.Add($_.Name, $tempform.FindName($_.Name))}

#========================================================
#Your Code goes here
#========================================================


#This code runs when the button is clicked
$wpf.MyButton.add_Click({

$programname = $wpf.MytextBox.text

Start-Process $programname

	})

#=======================================================
#End of Your Code
#=======================================================


$wpf.MyWindow.ShowDialog() | Out-Null
}


function func_wpf_msgbox2
{

    Function New-WPFMessageBox {

    # For examples for use, see my blog:
    # https://smsagent.wordpress.com/2017/08/24/a-customisable-wpf-messagebox-for-powershell/
    
    # Define Parameters
    [CmdletBinding()]
    Param
    (
        # The popup Content
        [Parameter(Mandatory=$True,Position=0)]
        [Object]$Content,

        # The window title
        [Parameter(Mandatory=$false,Position=1)]
        [string]$Title,

        # The buttons to add
        [Parameter(Mandatory=$false,Position=2)]
        [ValidateSet('OK','OK-Cancel','Abort-Retry-Ignore','Yes-No-Cancel','Yes-No','Retry-Cancel','Cancel-TryAgain-Continue','None')]
        [array]$ButtonType = 'OK',

        # The buttons to add
        [Parameter(Mandatory=$false,Position=3)]
        [array]$CustomButtons,

        # Content font size
        [Parameter(Mandatory=$false,Position=4)]
        [int]$ContentFontSize = 14,

        # Title font size
        [Parameter(Mandatory=$false,Position=5)]
        [int]$TitleFontSize = 14,

        # BorderThickness
        [Parameter(Mandatory=$false,Position=6)]
        [int]$BorderThickness = 0,

        # CornerRadius
        [Parameter(Mandatory=$false,Position=7)]
        [int]$CornerRadius = 8,

        # ShadowDepth
        [Parameter(Mandatory=$false,Position=8)]
        [int]$ShadowDepth = 3,

        # BlurRadius
        [Parameter(Mandatory=$false,Position=9)]
        [int]$BlurRadius = 20,

        # WindowHost
        [Parameter(Mandatory=$false,Position=10)]
        [object]$WindowHost,

        # Timeout in seconds,
        [Parameter(Mandatory=$false,Position=11)]
        [int]$Timeout,

        # Code for Window Loaded event,
        [Parameter(Mandatory=$false,Position=12)]
        [scriptblock]$OnLoaded,

        # Code for Window Closed event,
        [Parameter(Mandatory=$false,Position=13)]
        [scriptblock]$OnClosed

    )

    # Dynamically Populated parameters
    DynamicParam {
        
        # ContentBackground
        $ContentBackground = 'ContentBackground'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $RuntimeParameterDictionary = New-Object System.Management.Automation.RuntimeDefinedParameterDictionary
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.ContentBackground = "White"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($ContentBackground, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($ContentBackground, $RuntimeParameter)
        

        # FontFamily
        $FontFamily = 'FontFamily'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute)  
        $arrSet = [System.Drawing.FontFamily]::Families | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)
        $AttributeCollection.Add($ValidateSetAttribute)
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($FontFamily, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($FontFamily, $RuntimeParameter)
        $PSBoundParameters.FontFamily = "Segui"

        # TitleFontWeight
        $TitleFontWeight = 'TitleFontWeight'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Windows.FontWeights] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.TitleFontWeight = "Normal"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($TitleFontWeight, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($TitleFontWeight, $RuntimeParameter)

        # ContentFontWeight
        $ContentFontWeight = 'ContentFontWeight'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Windows.FontWeights] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.ContentFontWeight = "Normal"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($ContentFontWeight, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($ContentFontWeight, $RuntimeParameter)
        

        # ContentTextForeground
        $ContentTextForeground = 'ContentTextForeground'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.ContentTextForeground = "Black"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($ContentTextForeground, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($ContentTextForeground, $RuntimeParameter)

        # TitleTextForeground
        $TitleTextForeground = 'TitleTextForeground'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.TitleTextForeground = "Black"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($TitleTextForeground, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($TitleTextForeground, $RuntimeParameter)

        # BorderBrush
        $BorderBrush = 'BorderBrush'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.BorderBrush = "Black"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($BorderBrush, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($BorderBrush, $RuntimeParameter)


        # TitleBackground
        $TitleBackground = 'TitleBackground'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.TitleBackground = "White"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($TitleBackground, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($TitleBackground, $RuntimeParameter)

        # ButtonTextForeground
        $ButtonTextForeground = 'ButtonTextForeground'
        $AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        $ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        $ParameterAttribute.Mandatory = $False
        $AttributeCollection.Add($ParameterAttribute) 
        $arrSet = [System.Drawing.Brushes] | Get-Member -Static -MemberType Property | Select -ExpandProperty Name 
        $ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        $AttributeCollection.Add($ValidateSetAttribute)
        $PSBoundParameters.ButtonTextForeground = "Black"
        $RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($ButtonTextForeground, [string], $AttributeCollection)
        $RuntimeParameterDictionary.Add($ButtonTextForeground, $RuntimeParameter)

        # Sound
        #$Sound = 'Sound'
        #$AttributeCollection = New-Object System.Collections.ObjectModel.Collection[System.Attribute]
        #$ParameterAttribute = New-Object System.Management.Automation.ParameterAttribute
        #$ParameterAttribute.Mandatory = $False
        #$ParameterAttribute.Position = 14
        #$AttributeCollection.Add($ParameterAttribute) 
        #$arrSet = (Get-ChildItem "$env:SystemDrive\Windows\Media" -Filter Windows* | Select -ExpandProperty Name).Replace('.wav','')
        #$ValidateSetAttribute = New-Object System.Management.Automation.ValidateSetAttribute($arrSet)    
        #$AttributeCollection.Add($ValidateSetAttribute)
        #$RuntimeParameter = New-Object System.Management.Automation.RuntimeDefinedParameter($Sound, [string], $AttributeCollection)
        #$RuntimeParameterDictionary.Add($Sound, $RuntimeParameter)

        return $RuntimeParameterDictionary
    }

    Begin {
        Add-Type -AssemblyName PresentationFramework
    }
    
    Process {

# Define the XAML markup
[XML]$Xaml = @"
<Window 
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        x:Name="Window" Title="" SizeToContent="WidthAndHeight" WindowStartupLocation="CenterScreen" WindowStyle="None" ResizeMode="NoResize" AllowsTransparency="True" Background="Transparent" Opacity="1">
    <Window.Resources>
        <Style TargetType="{x:Type Button}">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border>
                            <Grid Background="{TemplateBinding Background}">
                                <ContentPresenter />
                            </Grid>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Border x:Name="MainBorder" Margin="10" CornerRadius="$CornerRadius" BorderThickness="$BorderThickness" BorderBrush="$($PSBoundParameters.BorderBrush)" Padding="0" >
        <Border.Effect>
            <DropShadowEffect x:Name="DSE" Color="Black" Direction="270" BlurRadius="$BlurRadius" ShadowDepth="$ShadowDepth" Opacity="0.6" />
        </Border.Effect>
        <Border.Triggers>
            <EventTrigger RoutedEvent="Window.Loaded">
                <BeginStoryboard>
                    <Storyboard>
                        <DoubleAnimation Storyboard.TargetName="DSE" Storyboard.TargetProperty="ShadowDepth" From="0" To="$ShadowDepth" Duration="0:0:1" AutoReverse="False" />
                        <DoubleAnimation Storyboard.TargetName="DSE" Storyboard.TargetProperty="BlurRadius" From="0" To="$BlurRadius" Duration="0:0:1" AutoReverse="False" />
                    </Storyboard>
                </BeginStoryboard>
            </EventTrigger>
        </Border.Triggers>
        <Grid >
            <Border Name="Mask" CornerRadius="$CornerRadius" Background="$($PSBoundParameters.ContentBackground)" />
            <Grid x:Name="Grid" Background="$($PSBoundParameters.ContentBackground)">
                <Grid.OpacityMask>
                    <VisualBrush Visual="{Binding ElementName=Mask}"/>
                </Grid.OpacityMask>
                <StackPanel Name="StackPanel" >                   
                    <TextBox Name="TitleBar" IsReadOnly="True" IsHitTestVisible="False" Text="$Title" Padding="10" FontFamily="$($PSBoundParameters.FontFamily)" FontSize="$TitleFontSize" Foreground="$($PSBoundParameters.TitleTextForeground)" FontWeight="$($PSBoundParameters.TitleFontWeight)" Background="$($PSBoundParameters.TitleBackground)" HorizontalAlignment="Stretch" VerticalAlignment="Center" Width="Auto" HorizontalContentAlignment="Center" BorderThickness="0"/>
                    <DockPanel Name="ContentHost" Margin="0,10,0,10"  >
                    </DockPanel>
                    <DockPanel Name="ButtonHost" LastChildFill="False" HorizontalAlignment="Center" >
                    </DockPanel>
                </StackPanel>
            </Grid>
        </Grid>
    </Border>
</Window>
"@

[XML]$ButtonXaml = @"
<Button xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Width="Auto" Height="30" FontFamily="Segui" FontSize="16" Background="Transparent" Foreground="White" BorderThickness="1" Margin="10" Padding="20,0,20,0" HorizontalAlignment="Right" Cursor="Hand"/>
"@

[XML]$ButtonTextXaml = @"
<TextBlock xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" FontFamily="$($PSBoundParameters.FontFamily)" FontSize="16" Background="Transparent" Foreground="$($PSBoundParameters.ButtonTextForeground)" Padding="20,5,20,5" HorizontalAlignment="Center" VerticalAlignment="Center"/>
"@

[XML]$ContentTextXaml = @"
<TextBlock xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Text="$Content" Foreground="$($PSBoundParameters.ContentTextForeground)" DockPanel.Dock="Right" HorizontalAlignment="Center" VerticalAlignment="Center" FontFamily="$($PSBoundParameters.FontFamily)" FontSize="$ContentFontSize" FontWeight="$($PSBoundParameters.ContentFontWeight)" TextWrapping="Wrap" Height="Auto" MaxWidth="500" MinWidth="50" Padding="10"/>
"@

    # Load the window from XAML
    $Window = [Windows.Markup.XamlReader]::Load((New-Object -TypeName System.Xml.XmlNodeReader -ArgumentList $xaml))

    # Custom function to add a button
    Function Add-Button {
        Param($Content)
        $Button = [Windows.Markup.XamlReader]::Load((New-Object -TypeName System.Xml.XmlNodeReader -ArgumentList $ButtonXaml))
        $ButtonText = [Windows.Markup.XamlReader]::Load((New-Object -TypeName System.Xml.XmlNodeReader -ArgumentList $ButtonTextXaml))
        $ButtonText.Text = "$Content"
        $Button.Content = $ButtonText
        $Button.Add_MouseEnter({
            $This.Content.FontSize = "17"
        })
        $Button.Add_MouseLeave({
            $This.Content.FontSize = "16"
        })
        $Button.Add_Click({
            $Window.Close()
            Write-host $This.Content.Text
        })
        $Window.FindName('ButtonHost').AddChild($Button)
    }

    # Add buttons
    If ($ButtonType -eq "OK")
    {
        Add-Button -Content "OK"
    }

    If ($ButtonType -eq "OK-Cancel")
    {
        Add-Button -Content "OK"
        Add-Button -Content "Cancel"
    }

    If ($ButtonType -eq "Abort-Retry-Ignore")
    {
        Add-Button -Content "Abort"
        Add-Button -Content "Retry"
        Add-Button -Content "Ignore"
    }

    If ($ButtonType -eq "Yes-No-Cancel")
    {
        Add-Button -Content "Yes"
        Add-Button -Content "No"
        Add-Button -Content "Cancel"
    }

    If ($ButtonType -eq "Yes-No")
    {
        Add-Button -Content "Yes"
        Add-Button -Content "No"
    }

    If ($ButtonType -eq "Retry-Cancel")
    {
        Add-Button -Content "Retry"
        Add-Button -Content "Cancel"
    }

    If ($ButtonType -eq "Cancel-TryAgain-Continue")
    {
        Add-Button -Content "Cancel"
        Add-Button -Content "TryAgain"
        Add-Button -Content "Continue"
    }

    If ($ButtonType -eq "None" -and $CustomButtons)
    {
        Foreach ($CustomButton in $CustomButtons)
        {
            Add-Button -Content "$CustomButton"
        }
    }

    # Remove the title bar if no title is provided
    If ($Title -eq "")
    {
        $TitleBar = $Window.FindName('TitleBar')
        $Window.FindName('StackPanel').Children.Remove($TitleBar)
    }

    # Add the Content
    If ($Content -is [String])
    {
        # Replace double quotes with single to avoid quote issues in strings
        If ($Content -match '"')
        {
            $Content = $Content.Replace('"',"'")
        }
        
        # Use a text box for a string value...
        $ContentTextBox = [Windows.Markup.XamlReader]::Load((New-Object -TypeName System.Xml.XmlNodeReader -ArgumentList $ContentTextXaml))
        $Window.FindName('ContentHost').AddChild($ContentTextBox)
    }
    Else
    {
        # ...or add a WPF element as a child
        Try
        {
            $Window.FindName('ContentHost').AddChild($Content) 
        }
        Catch
        {
            $_
        }        
    }

    # Enable window to move when dragged
    $Window.FindName('Grid').Add_MouseLeftButtonDown({
        $Window.DragMove()
    })

    # Activate the window on loading
    If ($OnLoaded)
    {
        $Window.Add_Loaded({
            $This.Activate()
            Invoke-Command $OnLoaded
        })
    }
    Else
    {
        $Window.Add_Loaded({
            $This.Activate()
        })
    }
    

    # Stop the dispatcher timer if exists
    If ($OnClosed)
    {
        $Window.Add_Closed({
            If ($DispatcherTimer)
            {
                $DispatcherTimer.Stop()
            }
            Invoke-Command $OnClosed
        })
    }
    Else
    {
        $Window.Add_Closed({
            If ($DispatcherTimer)
            {
                $DispatcherTimer.Stop()
            }
        })
    }
    

    # If a window host is provided assign it as the owner
    If ($WindowHost)
    {
        $Window.Owner = $WindowHost
        $Window.WindowStartupLocation = "CenterOwner"
    }

    # If a timeout value is provided, use a dispatcher timer to close the window when timeout is reached
    If ($Timeout)
    {
        $Stopwatch = New-object System.Diagnostics.Stopwatch
        $TimerCode = {
            If ($Stopwatch.Elapsed.TotalSeconds -ge $Timeout)
            {
                $Stopwatch.Stop()
                $Window.Close()
            }
        }
        $DispatcherTimer = New-Object -TypeName System.Windows.Threading.DispatcherTimer
        $DispatcherTimer.Interval = [TimeSpan]::FromSeconds(1)
        $DispatcherTimer.Add_Tick($TimerCode)
        $Stopwatch.Start()
        $DispatcherTimer.Start()
    }

    # Play a sound
    If ($($PSBoundParameters.Sound))
    {
        $SoundFile = "$env:SystemDrive\Windows\Media\$($PSBoundParameters.Sound).wav"
        $SoundPlayer = New-Object System.Media.SoundPlayer -ArgumentList $SoundFile
        $SoundPlayer.Add_LoadCompleted({
            $This.Play()
            $This.Dispose()
        })
        $SoundPlayer.LoadAsync()
    }

    # Display the window
    $null = $window.Dispatcher.InvokeAsync{$window.ShowDialog()}.Wait()

    }
}

# Load required assemblies
Add-Type -AssemblyName PresentationFramework, PresentationCore , System.Windows.Forms

#https://smsagent.blog/2018/02/01/create-a-custom-toast-notification-with-wpf-and-powershell/
# Code to create a base64 string from an image file, so that you can include it in the script as a string
#$File = "C:\somepicturefile.png"
#$Image = [System.Drawing.Image]::FromFile($File)
#$MemoryStream = New-Object System.IO.MemoryStream
#$Image.Save($MemoryStream, $Image.RawFormat)
#[System.Byte[]]$Bytes = $MemoryStream.ToArray()
#$Base64 = [System.Convert]::ToBase64String($Bytes)
#$Image.Dispose()
#$MemoryStream.Dispose()
#$Base64 > c:\base64.txt

# Create the custom logo from Base64 string; this is a image file regulary compressed with 7z on commandline
$Base64='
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
AAAAAA==
'
Add-Type -Path "$env:SystemRoot\System32\WindowsPowerShell\v1.0\SharpSevenZip.dll"

# If this runs on its own and 7z.dll isn't in the x64 (or x86) folder next to SharpSevenZip.dll:
# [SharpSevenZip.SharpSevenZipBase]::SetLibraryPath("C:\Program Files\7-Zip\7z.dll")

$result = [System.Convert]::FromBase64String($Base64)
$zipStream = [System.IO.MemoryStream]::new($result)
$szExtractor = [SharpSevenZip.SharpSevenZipExtractor]::new($zipStream, $true, [SharpSevenZip.InArchiveFormat]::SevenZip)

foreach ($entry in $szExtractor.ArchiveFileData) {
    if ($entry.IsDirectory) { continue }

    $memStream = [System.IO.MemoryStream]::new()
    $szExtractor.ExtractFile($entry.Index, $memStream)
    $memStream.Position = 0

    $CustomImage = [System.Windows.Media.Imaging.BitmapImage]::new()
    $CustomImage.BeginInit()
    $CustomImage.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    $CustomImage.StreamSource = $memStream
    $CustomImage.EndInit()
    $memStream.Dispose()
}

$szExtractor.Dispose()
$zipStream.Dispose()

$Image = New-Object System.Windows.Controls.Image
$Image.Source = $CustomImage
$Image.Height = 512 #[System.Drawing.Image]::FromFile($CustomImage).Height / 2
$Image.Width = 512 #[System.Drawing.Image]::FromFile($CustomImage).Width / 2
 
$TextBlock = New-Object System.Windows.Controls.TextBlock
$TextBlock.Text = "My Logo"
$TextBlock.FontSize = "28"
$TextBlock.HorizontalAlignment = "Center"
 
$StackPanel = New-Object System.Windows.Controls.StackPanel
$StackPanel.AddChild($Image)
$StackPanel.AddChild($TextBlock)
 
New-WPFMessageBox -Content $StackPanel -Title "Messagebox with some logo" -TitleBackground LightSeaGreen -TitleTextForeground Black -ContentBackground LightSeaGreen

$ComputerName = "RandomPC"
Try
{
    New-PSSession -ComputerName $ComputerName -ErrorAction Stop
}
Catch
{
 
    # Create a text box
    $TextBox = New-Object System.Windows.Controls.TextBox
    $TextBox.Text = "Could not create a remote session to '$ComputerName'!"
    $TextBox.Padding = 5
    $TextBox.Margin = 5
    $TextBox.BorderThickness = 0
    $TextBox.FontSize = 16
    $TextBox.Width = "NaN"
    $TextBox.IsReadOnly = $True
 
    # Create an exander
    $Expander = New-Object System.Windows.Controls.Expander
    $Expander.Header = "Error details"
    $Expander.FontSize = 14
    $Expander.Padding = 5
    $Expander.Margin = "5,5,5,0"
 
    # Bind the expander width to the text box width, so the message box width does not change when expanded
    $Binding = New-Object System.Windows.Data.Binding
    $Binding.Path = [System.Windows.Controls.TextBox]::ActualWidthProperty
    $Binding.Mode = [System.Windows.Data.BindingMode]::OneWay
    $Binding.Source = $TextBox
    [void]$Expander.SetBinding([System.Windows.Controls.Expander]::WidthProperty,$Binding)
 
    # Create a textbox for the expander
    $ExpanderTextBox = New-Object System.Windows.Controls.TextBox
    $ExpanderTextBox.Text = "$_"
    $ExpanderTextBox.Padding = 5
    $ExpanderTextBox.BorderThickness = 0
    $ExpanderTextBox.FontSize = 16
    $ExpanderTextBox.TextWrapping = "Wrap"
    $ExpanderTextBox.IsReadOnly = $True
    $Expander.Content = $ExpanderTextBox
 
    # Assemble controls into a stackpanel
    $StackPanel = New-Object System.Windows.Controls.StackPanel
    $StackPanel.AddChild($TextBox)
    $StackPanel.AddChild($Expander)
 
    # Using no rounded corners as they do not stay true when the window resizes
    New-WPFMessageBox -Content $StackPanel -Title "PSSession Error" -TitleBackground Red -TitleFontSize 20 <# -Sound 'Windows Unlock' #> -CornerRadius 0



$Params = @{
    FontFamily = 'Arial'
    Title = ":("
    TitleFontSize = 80
    TitleTextForeground = 'White'
    TitleBackground = 'SteelBlue'
    ButtonType = 'OK'
    ContentFontSize = 16
    ContentTextForeground = 'White'
    ContentBackground = 'SteelBlue'
    ButtonTextForeground = 'White'
    BorderThickness = 0
}
New-WPFMessageBox @Params -Content "The script ran into a problem that it couldn't handle, and now it needs to exit. 
 
0x80050002

 See https://smsagent.wordpress.com/2017/08/24/a-customisable-wpf-messagebox-for-powershell/ for more exmaples"


}
}

function func_wpf_routedevents2
{
#https://learn-powershell.net/2014/08/10/powershell-and-wpf-radio-button/

#https://gist.githubusercontent.com/SMSAgentSoftware/8331a70fac978e4c998bbc8fe34094bb/raw/88c2e4e7850cfd5177f76751f9b13cfc21db840e/New-CustomToastNotification.ps1

#Build the GUI
[xml]$xaml = @"
<Window 
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    x:Name="Window" Title="Initial Window" WindowStartupLocation = "CenterScreen"
    SizeToContent = "WidthAndHeight" ShowInTaskbar = "True" Background = "red"> 
    <StackPanel x:Name='StackPanel'> 
        <RadioButton x:Name="Item1" Content = 'Item1'/>
        <RadioButton x:Name="Item2" Content = 'Item2'/>
        <RadioButton x:Name="Item3" Content = 'Item3'/>  
        <Separator/>
        <TextBox x:Name='textbox'/>      
    </StackPanel>
</Window>
"@
 
$reader=(New-Object System.Xml.XmlNodeReader $xaml)
$Window=[Windows.Markup.XamlReader]::Load( $reader )

$xaml.SelectNodes("//*[@*[contains(translate(name(.),'n','N'),'Name')]]") | ForEach {
    Set-Variable -Name ($_.Name) -Value $Window.FindName($_.Name) -Scope Script
}

#Bubble up event handler
[System.Windows.RoutedEventHandler]$Script:CheckedEventHandler = {
    $TextBox.Text = $_.source.name
}
$StackPanel.AddHandler([System.Windows.Controls.RadioButton]::CheckedEvent, $CheckedEventHandler)

$Window.Showdialog() | Out-Null
}


function func_pscore2exe2_2
{
# Requires PowerShell 7

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms   # Required for file/folder pickers

function ArgParser {
<#
.SYNOPSIS
    Replaces a script's Param(...) block with a manual -name value / positional / $argvw parser,
    preserving type constraints, Mandatory, ValidateSet/ValidateRange/ValidateScript/
    ValidateNotNullOrEmpty/ValidatePattern, and Alias.
.PARAMETER Path
    Path to the source .ps1 file.
.PARAMETER OutPath
    Where to write the result. Defaults to overwriting -Path.
#>
param(
    [Parameter(Mandatory)]
    [string]$Path,

    [string]$OutPath = $Path
)

$src = Get-Content -Path $Path -Raw

# --- Parse the file into an AST ---
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($src, [ref]$tokens, [ref]$errors)

if ($errors.Count -gt 0) {
    Write-Warning "Parser reported $($errors.Count) syntax error(s) in '$Path'. Proceeding anyway, but check the result."
    $errors | ForEach-Object { Write-Warning $_.Message }
}

# --- Find the top-level Param(...) block ---
$paramBlockAst = $ast.ParamBlock
if ($paramBlockAst) {

# --- Extract everything we care about for each parameter ---
$paramInfo = foreach ($p in $paramBlockAst.Parameters) {
    $name = $p.Name.VariablePath.UserPath

    if ($p.DefaultValue) {
        $defaultText = $p.DefaultValue.Extent.Text
    } else {
        $defaultText = '$null'
    }

    # Type constraint, e.g. [int]$var1 -> "int"
    $typeConstraint = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.TypeConstraintAst] } |
        Select-Object -First 1
    $typeName = if ($typeConstraint) { $typeConstraint.TypeName.Name } else { $null }

    # Parameter attribute (Mandatory)
    $paramAttrAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'Parameter' } |
        Select-Object -First 1

    $isMandatory = $false
    if ($paramAttrAst) {
        foreach ($namedArg in $paramAttrAst.NamedArguments) {
            if ($namedArg.ArgumentName -eq 'Mandatory') {
                if ($namedArg.ExpressionOmitted) {
                    $isMandatory = $true
                } else {
                    $isMandatory = [bool]($namedArg.Argument.Extent.Text -eq '$true')
                }
            }
        }
    }

    # ValidateSet
    $validateSetAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'ValidateSet' } |
        Select-Object -First 1
    $validateSetValues = if ($validateSetAst) {
        $validateSetAst.PositionalArguments | ForEach-Object { $_.Extent.Text }
    } else { $null }

    # ValidateRange
    $validateRangeAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'ValidateRange' } |
        Select-Object -First 1
    $validateRangeValues = if ($validateRangeAst) {
        $validateRangeAst.PositionalArguments | ForEach-Object { $_.Extent.Text }
    } else { $null }

    # ValidateScript — capture the raw scriptblock text, e.g. { $_ -gt 0 }
    $validateScriptAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'ValidateScript' } |
        Select-Object -First 1
    $validateScriptText = if ($validateScriptAst -and $validateScriptAst.PositionalArguments.Count -gt 0) {
        $validateScriptAst.PositionalArguments[0].Extent.Text
    } else { $null }

    # ValidateNotNullOrEmpty — presence-only flag
    $hasValidateNotNullOrEmpty = [bool](
        $p.Attributes | Where-Object {
            $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'ValidateNotNullOrEmpty'
        }
    )

    # ValidatePattern
    $validatePatternAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'ValidatePattern' } |
        Select-Object -First 1
    $validatePatternText = if ($validatePatternAst -and $validatePatternAst.PositionalArguments.Count -gt 0) {
        $validatePatternAst.PositionalArguments[0].Extent.Text
    } else { $null }

    # Alias — one or more alternate names
    $aliasAst = $p.Attributes |
        Where-Object { $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -eq 'Alias' } |
        Select-Object -First 1
    $aliasNames = if ($aliasAst) {
        $aliasAst.PositionalArguments | ForEach-Object { $_.Extent.Text.Trim("'`"") }
    } else { @() }

    # Warn about anything else we don't handle
    $handledAttrs = @('Parameter', 'ValidateSet', 'ValidateRange', 'ValidateScript', 'ValidateNotNullOrEmpty', 'ValidatePattern', 'Alias')
    $unhandled = $p.Attributes | Where-Object {
        $_ -is [System.Management.Automation.Language.AttributeAst] -and $_.TypeName.Name -notin $handledAttrs
    }
    foreach ($u in $unhandled) {
        Write-Warning "Parameter '$name' has attribute [$($u.TypeName.Name)] which is not preserved."
    }

    [PSCustomObject]@{
        Name                   = $name
        Default                = $defaultText
        Type                   = $typeName
        Mandatory              = $isMandatory
        ValidateSet            = $validateSetValues
        ValidateRange          = $validateRangeValues
        ValidateScript         = $validateScriptText
        ValidateNotNullOrEmpty = $hasValidateNotNullOrEmpty
        ValidatePattern        = $validatePatternText
        Aliases                = $aliasNames
    }
}

if (-not $paramInfo) {
    throw "Param(...) block in '$Path' has no parameters."
}

# --- Build the $paramDefs hashtable literal (defaults only) ---
$paramDefsLines = $paramInfo | ForEach-Object {
    "    '$($_.Name)' = $($_.Default)"
}
$paramDefsBlock = $paramDefsLines -join "`n"

# --- Build the $aliasMap hashtable literal: alias -> canonical name (includes self-mapping) ---
$aliasMapLines = foreach ($p in $paramInfo) {
    "    '$($p.Name)' = '$($p.Name)'"
    foreach ($a in $p.Aliases) {
        "    '$a' = '$($p.Name)'"
    }
}
$aliasMapBlock = $aliasMapLines -join "`n"

# --- Build the $positionalOrder array literal: canonical names in declaration order ---
$positionalOrderLine = '@(' + (($paramInfo | ForEach-Object { "'$($_.Name)'" }) -join ', ') + ')'

# --- Build per-parameter post-processing lines ---
$postLines = foreach ($p in $paramInfo) {
    $lines = New-Object System.Collections.Generic.List[string]

    # Mandatory check
    if ($p.Mandatory) {
        $lines.Add(@"
if (-not `$parsed.ContainsKey('$($p.Name)') -or `$null -eq `$parsed['$($p.Name)'] -or `$parsed['$($p.Name)'] -eq '') {
    throw "Missing required argument: -$($p.Name)"
}
"@)
    }

    # ValidateNotNullOrEmpty (checked pre-cast, on the raw string)
    if ($p.ValidateNotNullOrEmpty) {
        $lines.Add(@"
if ([string]::IsNullOrEmpty(`$parsed['$($p.Name)'])) {
    throw "Argument -$($p.Name) cannot be null or empty."
}
"@)
    }

    # ValidatePattern (checked pre-cast, on the raw string)
    if ($p.ValidatePattern) {
        $lines.Add(@"
if (`$parsed['$($p.Name)'] -notmatch $($p.ValidatePattern)) {
    throw "Value '`$(`$parsed['$($p.Name)'])' for -$($p.Name) does not match required pattern: $($p.ValidatePattern)"
}
"@)
    }

    # Type cast
    if ($p.Type) {
        $lines.Add("`$$($p.Name) = [$($p.Type)]`$parsed['$($p.Name)']")
    } else {
        $lines.Add("`$$($p.Name) = `$parsed['$($p.Name)']")
    }

    # ValidateSet check (post-cast)
    if ($p.ValidateSet) {
        $setLiteral = '@(' + ($p.ValidateSet -join ', ') + ')'

        # Build a human-readable, safely-escaped version for the error message:
        # strip surrounding quotes from each raw literal, then escape backtick/$/"
        # so it can't break out of the double-quoted string it gets embedded in.
        $setDisplayText = ($p.ValidateSet | ForEach-Object { $_.Trim("'`"") }) -join ', '
        $setDisplayTextEscaped = $setDisplayText -replace '`', '``' -replace '\$', '`$' -replace '"', '`"'

        $lines.Add(@"
if (`$$($p.Name) -notin $setLiteral) {
    throw "Value '`$$($p.Name)' for -$($p.Name) is not in the allowed set: $setDisplayTextEscaped"
}
"@)
    }

    # ValidateRange check (post-cast)
    if ($p.ValidateRange -and $p.ValidateRange.Count -eq 2) {
        $lines.Add(@"
if (`$$($p.Name) -lt $($p.ValidateRange[0]) -or `$$($p.Name) -gt $($p.ValidateRange[1])) {
    throw "Value '`$$($p.Name)' for -$($p.Name) is outside the allowed range ($($p.ValidateRange[0])..$($p.ValidateRange[1]))."
}
"@)
    }

    # ValidateScript check (post-cast, run against the final typed value as $_)
    if ($p.ValidateScript) {
        $lines.Add(@"
`$__validateScript_$($p.Name) = $($p.ValidateScript)
if (-not (& `$__validateScript_$($p.Name) `$$($p.Name))) {
    throw "Validation script failed for -$($p.Name) with value '`$$($p.Name)'."
}
"@)
    }

    $lines -join "`n"
}
$postBlock = $postLines -join "`n`n"

# --- Build the replacement code ---
$replacement = @"
`$paramDefs = @{
$paramDefsBlock
}

`$aliasMap = @{
$aliasMapBlock
}

`$positionalOrder = $positionalOrderLine

`$parsed = @{}
foreach (`$key in `$paramDefs.Keys) {
    `$parsed[`$key] = `$paramDefs[`$key]
}

if (`$null -eq `$argvw) { `$argvw = @() } else { `$argvw = @(`$argvw) }

`$filledByName = New-Object System.Collections.Generic.HashSet[string]
`$positionalIndex = 0
`$remainingArgs = New-Object System.Collections.Generic.List[string]

for (`$i = 0; `$i -lt `$argvw.Count; `$i++) {
    `$token = `$argvw[`$i]

    if (`$token -match '^-(.+)`$') {
        `$rawName = `$matches[1]

        if (`$aliasMap.ContainsKey(`$rawName)) {
            `$name = `$aliasMap[`$rawName]

            if (`$i + 1 -lt `$argvw.Count) {
                `$parsed[`$name] = `$argvw[`$i + 1]
                `$filledByName.Add(`$name) | Out-Null
                `$i++
            } else {
                Write-Warning "Flag '-`$rawName' was given with no value."
            }
        } else {
            Write-Warning "Unknown flag: -`$rawName"
        }
    } else {
        # Positional: find the next parameter (in declaration order) not already filled by name
        while (`$positionalIndex -lt `$positionalOrder.Count -and `$filledByName.Contains(`$positionalOrder[`$positionalIndex])) {
            `$positionalIndex++
        }

        if (`$positionalIndex -lt `$positionalOrder.Count) {
            `$name = `$positionalOrder[`$positionalIndex]
            `$parsed[`$name] = `$token
            `$filledByName.Add(`$name) | Out-Null
            `$positionalIndex++
        } else {
            `$remainingArgs.Add(`$token) | Out-Null
        }
    }
}

$postBlock
"@

# --- Splice the replacement into the original source using AST offsets ---
$start = $paramBlockAst.Extent.StartOffset
$end   = $paramBlockAst.Extent.EndOffset

$newSrc = ($src.Substring(0, $start) + $replacement + $src.Substring($end)) #-replace '\$args', '$$argvw'

Set-Content -Path $OutPath -Value $newSrc -NoNewline
Write-Host "Rewrote '$Path' -> '$OutPath'. Original Param(...) block replaced with `$argvw parser."
}
else { 
Write-Warning  "No Param(...) block found at the top level of '$Path'.";
$newSrc =  (Get-Content -Path $Path -Raw) -replace '\$args', '$$argvw'
Set-Content -Path $OutPath -Value $newSrc -NoNewline;}
}

<#
.SYNOPSIS
    Adds or replaces the main icon of an existing executable using  rcedit.
.DESCRIPTION
    This script accepts an image file (JPG, PNG, or ICO) and an executable path.
    It converts the image to a small, uncompressed ICO file, writes a simple .rc
    script, nd then uses rcedit
    to embed the icon into the executable.

    The icon is deliberately resized to a small size (default 48x48) so that the
    resulting ICO is stored as uncompressed BMP data rather than a PNG-compressed
    256x256 entry. This avoids the well-known Wine crash in winemenubuilder when
    it encounters PNG-compressed high-resolution icons.

.PARAMETER ImagePath
    Path to the source image (JPG, PNG, or ICO).
.PARAMETER ExePath
    Path to the target executable (e.g. C:\a.exe).
.PARAMETER OutputExePath
    Optional. If provided, the modified executable is saved to this path. Otherwise
    the original executable is overwritten (a backup is created automatically).
.PARAMETER IconSize
    Size in pixels of the square icon to generate. Default 48. Use 32 for maximum
    Wine compatibility, or up to 128 for slightly better fidelity. Values above
    128 may result in PNG-compressed ICO data and are not recommended for Wine.
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.png -ExePath C:\a.exe
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.jpg -ExePath C:\a.exe -IconSize 32
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.png -ExePath C:\a.exe -OutputExePath C:\a_icon.exe
#>
function AddIconToExe {
param(
    [Parameter(Mandatory=$true)]
    [string]$ImagePath,

    [Parameter(Mandatory=$true)]
    [string]$ExePath,

    [string]$OutputExePath,

    [ValidateRange(16, 128)]
    [int]$IconSize = 48
)

# ----------------------------------------------------------------------
# Helper: Ensure a required command exists in PATH
# ----------------------------------------------------------------------
function Assert-Command {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' not found in PATH. Please install it and try again."
    }
}

# ----------------------------------------------------------------------
# Validate inputs
# ----------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $ImagePath -PathType Leaf)) {
    throw "Image file not found: $ImagePath"
}
if (-not (Test-Path -LiteralPath $ExePath -PathType Leaf)) {
    throw "Executable file not found: $ExePath"
}

$imageExt = [System.IO.Path]::GetExtension($ImagePath).ToLowerInvariant()
if ($imageExt -notin '.jpg', '.jpeg', '.png', '.ico') {
    throw "Unsupported image format. Please supply a JPG, PNG, or ICO file."
}

Assert-Command 'windres'
Assert-Command 'rcedit'

# ----------------------------------------------------------------------
# Prepare a working directory
# ----------------------------------------------------------------------
$workDir = Join-Path $env:TEMP ("IconInject_" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $workDir -Force | Out-Null

try {
    # ------------------------------------------------------------------
    # 1. Convert image to a SMALL, UNCOMPRESSED ICO
    # ------------------------------------------------------------------
    # The icon is resized to $IconSize x $IconSize (default 48x48). At this
    # size, .NET's Icon.Save writes the pixel data as a classic BMP-format
    # ICO entry (BITMAPINFOHEADER + BGRA pixels + AND mask), NOT as a
    # PNG-compressed block. That is exactly what Wine needs.
    #
    # Why NOT 256x256: 256x256 ICO entries are conventionally stored as
    # compressed PNG data. Wine's winemenubuilder has a documented
    # out-of-bounds read on PNG-compressed icon resources, which is the
    # crash you observed.
    $icoPath = Join-Path $workDir 'icon.ico'
    if ($imageExt -eq '.ico') {
        # User supplied an ICO directly. We cannot easily re-encode it, so
        # pass it through unchanged but warn if it looks like it contains
        # a 256x256 PNG-compressed entry (bytes 0x89 0x50 0x4E 0x47 = "\x89PNG").
        Copy-Item -LiteralPath $ImagePath -Destination $icoPath -Force
        $icoBytes = [System.IO.File]::ReadAllBytes($icoPath)
        $pngSig  = [byte[]](0x89, 0x50, 0x4E, 0x47)
        $hasPng  = $false
        for ($i = 0; $i -le $icoBytes.Length - 4; $i++) {
            if ($icoBytes[$i] -eq $pngSig[0] -and
                $icoBytes[$i+1] -eq $pngSig[1] -and
                $icoBytes[$i+2] -eq $pngSig[2] -and
                $icoBytes[$i+3] -eq $pngSig[3]) {
                $hasPng = $true
                break
            }
        }
        if ($hasPng) {
            Write-Warning ("The supplied ICO contains PNG-compressed image data. " +
                           "This may crash Wine's winemenubuilder. Consider supplying " +
                           "a JPG/PNG source and letting the script generate a small ICO instead.")
        }
    } else {
        Add-Type -AssemblyName System.Drawing
        $srcBitmap = [System.Drawing.Bitmap]::FromFile($ImagePath)
        try {
            $size = $IconSize
            # Create a square canvas and draw the source scaled to fit.
            $resized = New-Object System.Drawing.Bitmap($size, $size)
            try {
                $graphics = [System.Drawing.Graphics]::FromImage($resized)
                try {
                    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $graphics.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                    $graphics.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                    $graphics.DrawImage($srcBitmap, 0, 0, $size, $size)
                } finally {
                    $graphics.Dispose()
                }

                # GetHicon -> Icon.FromHandle -> Icon.Save produces a BMP-format
                # ICO entry for sizes <= 128. No PNG compression is applied.
                $hIcon = $resized.GetHicon()
                $icon  = [System.Drawing.Icon]::FromHandle($hIcon)
                try {
                    $fileStream = [System.IO.File]::Create($icoPath)
                    try {
                        $icon.Save($fileStream)
                    } finally {
                        $fileStream.Dispose()
                    }
                } finally {
                    $icon.Dispose()
                    # The HICON returned by GetHicon leaks unless DestroyIcon is
                    # called. For a short-lived script the GC handles it; if you
                    # call this function in a long-running loop, add a P/Invoke
                    # to user32!DestroyIcon.
                }
            } finally {
                $resized.Dispose()
            }
        } finally {
            $srcBitmap.Dispose()
        }
    }

    Write-Host ("Generated ICO: {0} ({1}x{1}, {2} bytes)" -f `
        $icoPath, $IconSize, (Get-Item -LiteralPath $icoPath).Length) -ForegroundColor Green

    # ------------------------------------------------------------------
    # 2. Write a minimal .rc file
    # ------------------------------------------------------------------
    $rcPath = Join-Path $workDir 'icon.rc'
    $rcContent = @"
MAINICON ICON "$icoPath"
"@
    Set-Content -LiteralPath $rcPath -Value $rcContent -Encoding ASCII

    # ------------------------------------------------------------------
    # 4. Apply the icon to the executable using rcedit
    # ------------------------------------------------------------------
    # rcedit takes the .ico directly. The windres step above demonstrates
    # resource compilation, but rcedit is what actually rewrites the PE
    # icon resource. rcedit is fine with small BMP-format ICOs.
    $targetExe = if ($OutputExePath) { $OutputExePath } else { $ExePath }
<#    if (-not $OutputExePath) {
        $backup = "$ExePath.bak"
        Copy-Item -LiteralPath $ExePath -Destination $backup -Force
        Write-Host "Backup created: $backup" -ForegroundColor Yellow
    }
#>
    & rcedit $targetExe --set-icon $icoPath
    if ($LASTEXITCODE -ne 0) {
        throw "rcedit failed with exit code $LASTEXITCODE."
    }

    Write-Host "Icon successfully applied to: $targetExe" -ForegroundColor Green
}
finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
}
# ------------------------------------------------------------
# 1. Download mingw if missing
# ------------------------------------------------------------

if (![System.IO.File]::Exists("$env:ProgramData/mingw64/mingw64/bin/x86_64-w64-mingw32-gcc.exe")) {
    choco install mingw
    refreshenv
}
if (![System.IO.File]::Exists("$env:ProgramData/chocolatey/bin/rcedit.exe")) {
    choco install rcedit
    refreshenv
}

$x86mingwPath = "$env:ProgramData/mingw64/mingw64/bin/x86_64-w64-mingw32-gcc.exe"

# ------------------------------------------------------------
# 2. GUI (Simple StackPanel Layout)
# ------------------------------------------------------------
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="PSCore2Exe GUI" Height="720" Width="600"
        WindowStartupLocation="CenterScreen">

    <ScrollViewer VerticalScrollBarVisibility="Auto">
        <StackPanel Margin="10" Orientation="Vertical">


            <TextBlock Text="Script to convert:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="CommandBox" Width="450" Height="25"/>
                <Button Name="PickCommand" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <TextBlock Text="Output Executable:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="OutputBox" Width="450" Height="25"/>
                <Button Name="PickOutput" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <TextBlock Text="Optimization:"/>
            <ComboBox Name="OptimizationBox">
                <ComboBoxItem Content="-Oz" IsSelected="True" />
                <ComboBoxItem Content="-O0"/>
                <ComboBoxItem Content="-O1"/>
                <ComboBoxItem Content="-O2"/>
            </ComboBox>

            <TextBlock Text="Environment Variables (comma-separated KEY=VALUE): Not yet implemented!!!"/>
            <TextBox Name="EnvBox" Height="25"/>

            <TextBlock Text="Icon File:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="IconBox" Width="450" Height="25"/>
                <Button Name="PickIcon" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <CheckBox Name="CleanupBox" Content="Strip executable"/>

            <Button Name="RunButton" Content="Build Executable" Height="40" Margin="0,20,0,0"/>

            <TextBox Name="OutputLog" Height="150" Margin="0,10,0,0"
                     TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/>

        </StackPanel>
    </ScrollViewer>
</Window>
"@

# Load XAML
$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

# ------------------------------------------------------------
# Bind controls
# ------------------------------------------------------------
$InputBox   = $window.FindName("InputBox")
$CommandBox = $window.FindName("CommandBox")
$OutputBox  = $window.FindName("OutputBox")
$IconBox    = $window.FindName("IconBox")
$OutputLog  = $window.FindName("OutputLog")

# File pickers
function PickFile {
    param($textbox, $filter)

    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Filter = $filter
    if ($dlg.ShowDialog()) {
        $textbox.Text = $dlg.FileName
    }
}

function PickFolder {
    param($textbox)

    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($dlg.ShowDialog() -eq "OK") {
        $textbox.Text = $dlg.SelectedPath
    }
}

$window.FindName("PickCommand").Add_Click({
    PickFile $CommandBox "Executable|*.ps1"
})

$window.FindName("PickOutput").Add_Click({
    PickFile $OutputBox "Executable|*.exe"
})

$window.FindName("PickIcon").Add_Click({
    PickFile $IconBox "Image files (*.ico;*.png;*.jpg;*.jpeg)|*.ico;*.png;*.jpg;*.jpeg"
})

# ------------------------------------------------------------
# Correct flag mapping
# ------------------------------------------------------------
$FlagMap = @{
#    "RunnerBox"         = "runner"
     "OptimizationBox"   = ""
#     "TargetBox"         = ""
#    "UnpackDirBox"      = "unpack-directory"
#    "VersioningBox"     = "versioning"
#    "VerificationBox"   = "verification"
#    "VersionStringBox"  = "version-string"
#    "InfoBox"           = "show-information"
#    "ConsoleBox"        = "console"
#    "WorkDirBox"        = "current-dir"
}

# ------------------------------------------------------------
# Run wrappe.exe
# ------------------------------------------------------------
$window.FindName("RunButton").Add_Click({

    # Require input
#    if (-not $InputBox.Text) {
 #       [System.Windows.MessageBox]::Show(
#            "You must select an input file or directory.",
#            "Missing Required Field",
#            "OK",
 #           "Error"
 #       )
 #       return
 #   }

    # Require command
    if (-not $CommandBox.Text) {
        [System.Windows.MessageBox]::Show(
            "You must select a command executable.",
            "Missing Required Field",
            "OK",
            "Error"
        )
        return
    }


ArgParser $CommandBox.Text "$env:Temp\\a.ps1"
<# Minified version of CommandLineToArgvW #>
@'
function C1
{
[CmdletBinding()]param([string]$C2)begin{$D1=@"
            [DllImport("kernel32")]
            public static extern IntPtr LocalFree(IntPtr h);
"@;$B=Add-Type -MemberDefinition $D1 -Name 'B' -PassThru;$D2=@"
            [DllImport("shell32.dll", SetLastError = true)]
            public static extern IntPtr CommandLineToArgvW(
                [MarshalAs(UnmanagedType.LPWStr)] string l,
                out int p);
"@;$S=Add-Type -MemberDefinition $D2 -Name 'S' -PassThru;}process{$P1=0;$P2=$S::CommandLineToArgvW($C2, [ref]$P1);try{$P3=@();0..$P1|ForEach-Object {$P3+=[System.Runtime.InteropServices.Marshal]::PtrToStringUni(
                    [System.Runtime.InteropServices.Marshal]::ReadIntPtr($P2, $_ * [IntPtr]::Size)
                )}}finally{$B::LocalFree($P2)|Out-Null};$ret=@();for($i = 0;$i -lt $P1;$i += 1){$ret+=$P3[$i]};return $ret}
}; if($argv) {$argvw=C1 $argv.Substring(1)}
'@ |Out-File "$env:Temp\\argvw.ps1"

(gc -Path "$env:Temp\\a.ps1" -Raw) | Out-File "$env:Temp\\argvw.ps1" -Append


$bytes = [Text.Encoding]::UTF8.GetBytes([IO.File]::ReadAllText("$env:Temp\\argvw.ps1"))
$ms    = [IO.MemoryStream]::new()
$gz    = [IO.Compression.BrotliStream]::new($ms, [IO.Compression.CompressionLevel]::SmallestSize, $true) #[IO.Compression.GZipStream]::new($ms, [IO.Compression.CompressionLevel]::SmallestSize, $true)
$gz.Write($bytes, 0, $bytes.Length); $gz.Dispose()
$base64 = [Convert]::ToBase64String($ms.ToArray()); $ms.Dispose()


@"
`$([ScriptBlock]::Create(([IO.StreamReader]::new(([IO.Compression.BrotliStream]::new([IO.MemoryStream]::new([Convert]::FromBase64String('
"@ | Out-File "$env:Temp\\gzipargvw.ps1"
        
$base64 | Out-File "$env:Temp\\gzipargvw.ps1" -Append

@"
')),[IO.Compression.CompressionMode]'Decompress')),[Text.Encoding]::utf8)).ReadToEnd())).Invoke((`$argv) ? (`$argv.Substring(1)) : (`$null))`n
"@ | Out-File "$env:Temp\\gzipargvw.ps1" -Append


# ------------------------------------------------------------
# 3. Build the c file
# ------------------------------------------------------------

@'
// pwsh_stdin_pipe_w.c
//
// Wide-character version: runs
//     very_large_scriptblock | pwsh -Command -
// from C on Windows using wmain/WCHAR. The script is stored/passed around
// as a WCHAR* (and can arrive base64-encoded), but is converted to UTF-8
// before being written to pwsh's stdin pipe, since that's the encoding
// PowerShell's redirected-stdin reader expects on Windows.
//
// Compile (MSVC):   cl /D_UNICODE /DUNICODE pwsh_stdin_pipe_w.c crypt32.lib
// Compile (MinGW):  gcc -municode pwsh_stdin_pipe_w.c -o pwsh_stdin_pipe_w.exe -lcrypt32

#include <windows.h>
#include <wincrypt.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
#include <winternl.h>

typedef struct {
    HANDLE hPipeWrite;
    const unsigned char *data;
    size_t dataLen; // in bytes
} WriterThreadArgs;

// Runs on its own thread so writing a huge script never deadlocks against
// the pipe's limited internal buffer.
static DWORD WINAPI WriterThreadProc(LPVOID param) {
    WriterThreadArgs *args = (WriterThreadArgs *)param;
    const unsigned char *p = args->data;
    size_t remaining = args->dataLen;

    while (remaining > 0) {
        DWORD toWrite = (remaining > (1 << 20)) ? (1 << 20) : (DWORD)remaining; // chunk in 1MB pieces
        DWORD written = 0;
        if (!WriteFile(args->hPipeWrite, p, toWrite, &written, NULL)) {
            ////fprintf(stderr, "WriteFile failed: %lu\n", GetLastError());
            break;
        }
        p += written;
        remaining -= written;
    }

    CloseHandle(args->hPipeWrite); // signal EOF to the child's stdin
    return 0;
}

// Converts a WCHAR string to a newly malloc'd UTF-8 byte buffer (no BOM,
// no NUL terminator required by the caller, but one is appended for safety).
// PowerShell's redirected-stdin reader on Windows defaults to UTF-8, so this
// is the encoding pwsh actually expects on the pipe -- NOT UTF-16.
static unsigned char *WideToUtf8(const WCHAR *wide, size_t wideChars, size_t *outByteLen) {
    if (wideChars == 0) {
        unsigned char *empty = (unsigned char *)malloc(1);
        if (empty) empty[0] = '\0';
        if (outByteLen) *outByteLen = 0;
        return empty;
    }

    int needed = WideCharToMultiByte(CP_UTF8, 0, wide, (int)wideChars, NULL, 0, NULL, NULL);
    if (needed <= 0) {
        ////fprintf(stderr, "WideCharToMultiByte (sizing) failed: %lu\n", GetLastError());
        return NULL;
    }

    unsigned char *buffer = (unsigned char *)malloc((size_t)needed + 1);
    if (!buffer) {
        ////fprintf(stderr, "Out of memory allocating %d bytes\n", needed);
        return NULL;
    }

    int written = WideCharToMultiByte(CP_UTF8, 0, wide, (int)wideChars, (LPSTR)buffer, needed, NULL, NULL);
    if (written <= 0) {
        ////fprintf(stderr, "WideCharToMultiByte (convert) failed: %lu\n", GetLastError());
        free(buffer);
        return NULL;
    }

    buffer[written] = '\0';
    if (outByteLen) *outByteLen = (size_t)written;
    return buffer;
}

// Decodes a NUL-terminated base64 string (base64Src) into a newly
// allocated, NUL-terminated char* buffer, treating the decoded bytes
// directly as UTF-8 text (i.e. the base64 was produced by encoding raw
// UTF-8 bytes, such as from a UTF-8-encoded script file). No UTF-16LE
// parity check is needed since we no longer assume a WCHAR-aligned
// byte count.
//
// Returns NULL on failure. On success, the caller must free() the result.
// If outByteCount is non-NULL, it receives the number of bytes decoded
// (not counting the added NUL terminator).
char *Base64DecodeToUtf8String(const WCHAR *base64Src, size_t *outByteCount) {
    DWORD binaryLen = 0;

    // First pass: ask how many bytes the decoded data will occupy.
    if (!CryptStringToBinaryW(base64Src, 0, CRYPT_STRING_BASE64,
                               NULL, &binaryLen, NULL, NULL)) {
        ////fwprintf(stderr, L"CryptStringToBinaryW (sizing) failed: %lu\n", GetLastError());
        return NULL;
    }

    // Allocate room for the decoded bytes plus one extra byte for NUL.
    BYTE *buffer = (BYTE *)malloc((size_t)binaryLen + 1);
    if (!buffer) {
        ////fwprintf(stderr, L"Out of memory allocating %lu bytes\n", binaryLen);
        return NULL;
    }

    // Second pass: actually decode into the buffer.
    if (!CryptStringToBinaryW(base64Src, 0, CRYPT_STRING_BASE64,
                               buffer, &binaryLen, NULL, NULL)) {
        fputws(L"CryptStringToBinaryW failed\n", stderr);
        free(buffer);
        return NULL;
    }

    // NUL-terminate as a byte string.
    buffer[binaryLen] = '\0';

    if (outByteCount) {
        *outByteCount = (size_t)binaryLen;
    }

    return (char *)buffer;
}

int RunScriptViaStdin(const char *bscript) {
    HANDLE hPipeRead = NULL, hPipeWrite = NULL;
    SECURITY_ATTRIBUTES sa = { sizeof(sa), NULL, TRUE }; // handles inheritable by default

    if (!CreatePipe(&hPipeRead, &hPipeWrite, &sa, 0)) {
        fputws(L"CreatePipe failed\n", stderr);
        return 1;
    }

    // Only the READ end should be inherited by the child.
    // Prevent the WRITE end from being inherited, or the child process
    // will hold open a copy and never see EOF when we close ours.
    if (!SetHandleInformation(hPipeWrite, HANDLE_FLAG_INHERIT, 0)) {
        fputws(L"SetHandleInformation failed\n", stderr);
        CloseHandle(hPipeRead);
        CloseHandle(hPipeWrite);
        return 1;
    }

    STARTUPINFOW si;
    PROCESS_INFORMATION pi;
    ZeroMemory(&si, sizeof(si));
    si.cb = sizeof(si);
    si.dwFlags |= STARTF_USESTDHANDLES;
    si.hStdInput  = hPipeRead;
    si.hStdOutput = GetStdHandle(STD_OUTPUT_HANDLE);
    si.hStdError  = GetStdHandle(STD_ERROR_HANDLE);
    ZeroMemory(&pi, sizeof(pi));

    // "-Command -" tells PowerShell to read the script from standard input.
    // CreateProcessW requires a writable buffer for the command line.
    WCHAR cmdLine[] = L"pwsh -NoLogo -Command -";

    BOOL ok = CreateProcessW(
        NULL,           // application name (let CreateProcess parse cmdLine)
        cmdLine,        // must be a writable buffer
        NULL, NULL,
        TRUE,           // inherit handles (needed for hStdInput)
        0,
        NULL, NULL,
        &si, &pi
    );
    
        
    WCHAR *cl = GetCommandLineW();
    WCHAR* clbuf = (cl[0] == L'"') ? wcschr(cl + 1, L'"') + 1 : wcschr(cl, L' ');
    //FILE *fptr; fptr = fopen("c:\\log.txt", "a");fputws(L"clbuf is now: ",fptr); fputws(clbuf,fptr); fclose(fptr);

    // clbuf still comes from GetCommandLineW() as WCHAR, so it needs to be
    // converted to UTF-8 before it can be concatenated with bscript, which
    // is already UTF-8 (decoded straight from base64).
    size_t clbufUtf8Len = 0;
    unsigned char *clbufUtf8 = WideToUtf8(clbuf, wcslen(clbuf), &clbufUtf8Len);
    if (!clbufUtf8) {
        fputws(L"Failed to convert command line to UTF-8\n", stderr);
        CloseHandle(hPipeRead);
        CloseHandle(hPipeWrite);
        return 1;
    }

    size_t bscriptLen = strlen(bscript);
    char *script = (char *)malloc(clbufUtf8Len + bscriptLen + 32); // room for literals + NUL

    strcpy(script, "$argv =\"");
    strcat(script, (const char *)clbufUtf8);
    strcat(script, "\";");   
    strcat(script, bscript); //FILE *fptr = fopen("c:\\log.txt", "a");fputs("argv is now: ",fptr); fputs(script,fptr); fclose(fptr);

    free(clbufUtf8);

	//fputs(script, stderr);



    // The child has now inherited a copy of hPipeRead; the parent doesn't
    // need its own copy anymore.
    CloseHandle(hPipeRead);

    if (!ok) {
        fputws(L"CreateProcess failed \n", stderr);
        CloseHandle(hPipeWrite);
        free(script);
        return 1;
    }

    // script is already UTF-8 -- this is the encoding pwsh actually
    // expects on redirected stdin (not UTF-16) -- so no wide-to-UTF-8
    // conversion step is needed here anymore.
    size_t utf8Len = strlen(script);

    // Feed the script on a separate thread to avoid pipe-buffer deadlock.
    WriterThreadArgs args = { hPipeWrite, (const unsigned char *)script, utf8Len };
    HANDLE hWriter = CreateThread(NULL, 0, WriterThreadProc, &args, 0, NULL);

    WaitForSingleObject(pi.hProcess, INFINITE);

    if (hWriter) {
        WaitForSingleObject(hWriter, INFINITE); // should already be done
        CloseHandle(hWriter);
    }

    free(script);

    DWORD exitCode = 0;
    GetExitCodeProcess(pi.hProcess, &exitCode);

    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);

    return (int)exitCode;
}

DWORD mainCRTStartup(void) {
    // The base64 text below should now decode to the raw UTF-8 bytes of:
    //   Write-Host 'Hello from a piped script block'
    //   1..5 | ForEach-Object { Write-Host "Line $_" }
    // In practice this string will be huge; here it's just a placeholder.
    // NOTE: this placeholder constant was generated as base64-of-UTF-16LE
    // for the old scheme -- it must be regenerated as base64-of-UTF-8 to
    // match this version (e.g. `[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($script))`
    // instead of the old `...UTF8Encoding... -> UnicodeEncoding` route).
    // Pass a base64 string as argv[1] to override it, e.g. from a file.
    const WCHAR *base64Script =

    
'@ |Out-File "c:\a.c"

   'L"' + [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes([Scriptblock]::Create(([System.IO.File]::OpenText("$env:Temp\\gzipargvw.ps1").ReadToEnd())))) +'";' |Out-File "c:\a.c" -Append

@'

    size_t decodedLen = 0;
    char *decoded_script = Base64DecodeToUtf8String(base64Script, &decodedLen);
    if (!decoded_script) {
        fputws(L"Failed to decode\n", stderr); 
        return 1;
    }

    int exitCode = RunScriptViaStdin(decoded_script);

    free(decoded_script);

    return exitCode;
}
'@ |Out-File "c:\a.c" -Append

    $argsList = @("-municode -Wall -Wextra -nostartfiles ")
    #$argsList = @("")


    # Mapped flags
    foreach ($name in $FlagMap.Keys) {
        $ctrl = $window.FindName($name)
        if ($ctrl.Text) {
            $argsList += "$($FlagMap[$name])", $ctrl.Text
        }
    }
    
    $argsList += "c:\a.c"
    $argsList += "-nostdlib -lmsvcrt -lkernel32 -lntdll -s -lshell32 -lcrypt32  -o"    
    # Required arguments
    #$argsList += $InputBox.Text
    
    #$argsList += $([System.io.fileinfo]$CommandBox.Text).Directory.FullName

    
    #$argsList += "launcher.exe"
    
    #if ($CommandBox.Text) { $argsList += $CommandBox.Text }
    if ($OutputBox.Text)  { $exe = $OutputBox.Text }
    else { $exe = $CommandBox.Text.RePlace('.ps1','.exe') }
    $argsList += $exe
    #strip -R .reloc powershell64.exe

<#

    # Icon
    if ($IconBox.Text) {
        $argsList += "--icon", $IconBox.Text
    }

#>
    
    $OutputLog.Text = "Running x86_64-w64-mingw32-gcc $argsList"
    $proc = Start-Process -FilePath $x86mingwPath -ArgumentList $argsList -NoNewWindow -PassThru -Wait
    $OutputLog.Text += "`nExit code: $($proc.ExitCode)"

    if ($window.FindName("CleanupBox").IsChecked) {
       $OutputLog.Text += "`nRunning strip -R .reloc $exe"
       $proc = Start-Process -FilePath "$env:ProgramData/mingw64/mingw64/bin/strip.exe" -ArgumentList "-R .reloc $exe" -NoNewWindow -PassThru -Wait
    $OutputLog.Text += "`nExit code: $($proc.ExitCode)" }
 
   if ($IconBox.Text) {AddIconToExe $IconBox.Text $exe -IconSize 64 <#128#> }
 
})

# Show GUI
$window.ShowDialog() | Out-Null


}

function func_pscore2exe2
{
# Requires PowerShell 7

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms   # Required for file/folder pickers


<#
.SYNOPSIS
    Adds or replaces the main icon of an existing executable using  rcedit.
.DESCRIPTION
    This script accepts an image file (JPG, PNG, or ICO) and an executable path.
    It converts the image to a small, uncompressed ICO file, writes a simple .rc
    script, nd then uses rcedit
    to embed the icon into the executable.

    The icon is deliberately resized to a small size (default 48x48) so that the
    resulting ICO is stored as uncompressed BMP data rather than a PNG-compressed
    256x256 entry. This avoids the well-known Wine crash in winemenubuilder when
    it encounters PNG-compressed high-resolution icons.

.PARAMETER ImagePath
    Path to the source image (JPG, PNG, or ICO).
.PARAMETER ExePath
    Path to the target executable (e.g. C:\a.exe).
.PARAMETER OutputExePath
    Optional. If provided, the modified executable is saved to this path. Otherwise
    the original executable is overwritten (a backup is created automatically).
.PARAMETER IconSize
    Size in pixels of the square icon to generate. Default 48. Use 32 for maximum
    Wine compatibility, or up to 128 for slightly better fidelity. Values above
    128 may result in PNG-compressed ICO data and are not recommended for Wine.
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.png -ExePath C:\a.exe
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.jpg -ExePath C:\a.exe -IconSize 32
.EXAMPLE
    .\Add-IconToExe.ps1 -ImagePath .\logo.png -ExePath C:\a.exe -OutputExePath C:\a_icon.exe
#>
function AddIconToExe {
param(
    [Parameter(Mandatory=$true)]
    [string]$ImagePath,

    [Parameter(Mandatory=$true)]
    [string]$ExePath,

    [string]$OutputExePath,

    [ValidateRange(16, 128)]
    [int]$IconSize = 48
)

# ----------------------------------------------------------------------
# Helper: Ensure a required command exists in PATH
# ----------------------------------------------------------------------
function Assert-Command {
    param([string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command '$Name' not found in PATH. Please install it and try again."
    }
}

# ----------------------------------------------------------------------
# Validate inputs
# ----------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $ImagePath -PathType Leaf)) {
    throw "Image file not found: $ImagePath"
}
if (-not (Test-Path -LiteralPath $ExePath -PathType Leaf)) {
    throw "Executable file not found: $ExePath"
}

$imageExt = [System.IO.Path]::GetExtension($ImagePath).ToLowerInvariant()
if ($imageExt -notin '.jpg', '.jpeg', '.png', '.ico') {
    throw "Unsupported image format. Please supply a JPG, PNG, or ICO file."
}

Assert-Command 'windres'
Assert-Command 'rcedit'

# ----------------------------------------------------------------------
# Prepare a working directory
# ----------------------------------------------------------------------
$workDir = Join-Path $env:TEMP ("IconInject_" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $workDir -Force | Out-Null

try {
    # ------------------------------------------------------------------
    # 1. Convert image to a SMALL, UNCOMPRESSED ICO
    # ------------------------------------------------------------------
    # The icon is resized to $IconSize x $IconSize (default 48x48). At this
    # size, .NET's Icon.Save writes the pixel data as a classic BMP-format
    # ICO entry (BITMAPINFOHEADER + BGRA pixels + AND mask), NOT as a
    # PNG-compressed block. That is exactly what Wine needs.
    #
    # Why NOT 256x256: 256x256 ICO entries are conventionally stored as
    # compressed PNG data. Wine's winemenubuilder has a documented
    # out-of-bounds read on PNG-compressed icon resources, which is the
    # crash you observed.
    $icoPath = Join-Path $workDir 'icon.ico'
    if ($imageExt -eq '.ico') {
        # User supplied an ICO directly. We cannot easily re-encode it, so
        # pass it through unchanged but warn if it looks like it contains
        # a 256x256 PNG-compressed entry (bytes 0x89 0x50 0x4E 0x47 = "\x89PNG").
        Copy-Item -LiteralPath $ImagePath -Destination $icoPath -Force
        $icoBytes = [System.IO.File]::ReadAllBytes($icoPath)
        $pngSig  = [byte[]](0x89, 0x50, 0x4E, 0x47)
        $hasPng  = $false
        for ($i = 0; $i -le $icoBytes.Length - 4; $i++) {
            if ($icoBytes[$i] -eq $pngSig[0] -and
                $icoBytes[$i+1] -eq $pngSig[1] -and
                $icoBytes[$i+2] -eq $pngSig[2] -and
                $icoBytes[$i+3] -eq $pngSig[3]) {
                $hasPng = $true
                break
            }
        }
        if ($hasPng) {
            Write-Warning ("The supplied ICO contains PNG-compressed image data. " +
                           "This may crash Wine's winemenubuilder. Consider supplying " +
                           "a JPG/PNG source and letting the script generate a small ICO instead.")
        }
    } else {
        Add-Type -AssemblyName System.Drawing
        $srcBitmap = [System.Drawing.Bitmap]::FromFile($ImagePath)
        try {
            $size = $IconSize
            # Create a square canvas and draw the source scaled to fit.
            $resized = New-Object System.Drawing.Bitmap($size, $size)
            try {
                $graphics = [System.Drawing.Graphics]::FromImage($resized)
                try {
                    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                    $graphics.PixelOffsetMode   = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
                    $graphics.SmoothingMode     = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
                    $graphics.DrawImage($srcBitmap, 0, 0, $size, $size)
                } finally {
                    $graphics.Dispose()
                }

                # GetHicon -> Icon.FromHandle -> Icon.Save produces a BMP-format
                # ICO entry for sizes <= 128. No PNG compression is applied.
                $hIcon = $resized.GetHicon()
                $icon  = [System.Drawing.Icon]::FromHandle($hIcon)
                try {
                    $fileStream = [System.IO.File]::Create($icoPath)
                    try {
                        $icon.Save($fileStream)
                    } finally {
                        $fileStream.Dispose()
                    }
                } finally {
                    $icon.Dispose()
                    # The HICON returned by GetHicon leaks unless DestroyIcon is
                    # called. For a short-lived script the GC handles it; if you
                    # call this function in a long-running loop, add a P/Invoke
                    # to user32!DestroyIcon.
                }
            } finally {
                $resized.Dispose()
            }
        } finally {
            $srcBitmap.Dispose()
        }
    }

    Write-Host ("Generated ICO: {0} ({1}x{1}, {2} bytes)" -f `
        $icoPath, $IconSize, (Get-Item -LiteralPath $icoPath).Length) -ForegroundColor Green

    # ------------------------------------------------------------------
    # 2. Write a minimal .rc file
    # ------------------------------------------------------------------
    $rcPath = Join-Path $workDir 'icon.rc'
    $rcContent = @"
MAINICON ICON "$icoPath"
"@
    Set-Content -LiteralPath $rcPath -Value $rcContent -Encoding ASCII

    # ------------------------------------------------------------------
    # 4. Apply the icon to the executable using rcedit
    # ------------------------------------------------------------------
    # rcedit takes the .ico directly. The windres step above demonstrates
    # resource compilation, but rcedit is what actually rewrites the PE
    # icon resource. rcedit is fine with small BMP-format ICOs.
    $targetExe = if ($OutputExePath) { $OutputExePath } else { $ExePath }
<#    if (-not $OutputExePath) {
        $backup = "$ExePath.bak"
        Copy-Item -LiteralPath $ExePath -Destination $backup -Force
        Write-Host "Backup created: $backup" -ForegroundColor Yellow
    }
#>
    & rcedit $targetExe --set-icon $icoPath
    if ($LASTEXITCODE -ne 0) {
        throw "rcedit failed with exit code $LASTEXITCODE."
    }

    Write-Host "Icon successfully applied to: $targetExe" -ForegroundColor Green
}
finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
}



# ------------------------------------------------------------
# 1. Download mingw if missing
# ------------------------------------------------------------

if (![System.IO.File]::Exists("$env:ProgramData/mingw64/mingw64/bin/x86_64-w64-mingw32-gcc.exe")) {
    choco install mingw
    refreshenv
}
if (![System.IO.File]::Exists("$env:ProgramData/chocolatey/bin/rcedit.exe")) {
    choco install rcedit
    refreshenv
}

$x86mingwPath = "$env:ProgramData/mingw64/mingw64/bin/x86_64-w64-mingw32-gcc.exe"

# ------------------------------------------------------------
# 2. GUI (Simple StackPanel Layout)
# ------------------------------------------------------------
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="PSCore2Exe GUI" Height="720" Width="600"
        WindowStartupLocation="CenterScreen">

    <ScrollViewer VerticalScrollBarVisibility="Auto">
        <StackPanel Margin="10" Orientation="Vertical">


            <TextBlock Text="Script to convert:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="CommandBox" Width="450" Height="25"/>
                <Button Name="PickCommand" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <TextBlock Text="Output Executable:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="OutputBox" Width="450" Height="25"/>
                <Button Name="PickOutput" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <TextBlock Text="Optimization:"/>
            <ComboBox Name="OptimizationBox">
                <ComboBoxItem Content="-Oz" IsSelected="True" />
                <ComboBoxItem Content="-O0"/>
                <ComboBoxItem Content="-O1"/>
                <ComboBoxItem Content="-O2"/>
            </ComboBox>

            <TextBlock Text="Environment Variables (comma-separated KEY=VALUE): Not yet implemented!!!"/>
            <TextBox Name="EnvBox" Height="25"/>

            <TextBlock Text="Icon File:"/>
            <StackPanel Orientation="Horizontal">
                <TextBox Name="IconBox" Width="450" Height="25"/>
                <Button Name="PickIcon" Content="Browse" Width="80" Margin="5,0,0,0"/>
            </StackPanel>

            <CheckBox Name="CleanupBox" Content="Enable -Noprofile" IsChecked="True"/>

            <Button Name="RunButton" Content="Build Executable" Height="40" Margin="0,20,0,0"/>

            <TextBox Name="OutputLog" Height="150" Margin="0,10,0,0"
                     TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/>

        </StackPanel>
    </ScrollViewer>
</Window>
"@

# Load XAML
$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

# ------------------------------------------------------------
# Bind controls
# ------------------------------------------------------------
$InputBox   = $window.FindName("InputBox")
$CommandBox = $window.FindName("CommandBox")
$OutputBox  = $window.FindName("OutputBox")
$IconBox    = $window.FindName("IconBox")
$OutputLog  = $window.FindName("OutputLog")

# File pickers
function PickFile {
    param($textbox, $filter)

    $dlg = New-Object Microsoft.Win32.OpenFileDialog
    $dlg.Filter = $filter
    if ($dlg.ShowDialog()) {
        $textbox.Text = $dlg.FileName
    }
}

function PickFolder {
    param($textbox)

    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($dlg.ShowDialog() -eq "OK") {
        $textbox.Text = $dlg.SelectedPath
    }
}

$window.FindName("PickCommand").Add_Click({
    PickFile $CommandBox "Executable|*.ps1"
})

$window.FindName("PickOutput").Add_Click({
    PickFile $OutputBox "Executable|*.exe"
})

$window.FindName("PickIcon").Add_Click({
    PickFile $IconBox "Image files (*.ico;*.png;*.jpg;*.jpeg)|*.ico;*.png;*.jpg;*.jpeg"
})

# ------------------------------------------------------------
# Correct flag mapping
# ------------------------------------------------------------
$FlagMap = @{
#    "RunnerBox"         = "runner"
     "OptimizationBox"   = ""
#     "TargetBox"         = ""
#    "UnpackDirBox"      = "unpack-directory"
#    "VersioningBox"     = "versioning"
#    "VerificationBox"   = "verification"
#    "VersionStringBox"  = "version-string"
#    "InfoBox"           = "show-information"
#    "ConsoleBox"        = "console"
#    "WorkDirBox"        = "current-dir"
}

# ------------------------------------------------------------
# Run wrappe.exe
# ------------------------------------------------------------
$window.FindName("RunButton").Add_Click({

    # Require input
#    if (-not $InputBox.Text) {
 #       [System.Windows.MessageBox]::Show(
#            "You must select an input file or directory.",
#            "Missing Required Field",
#            "OK",
 #           "Error"
 #       )
 #       return
 #   }

    # Require command
    if (-not $CommandBox.Text) {
        [System.Windows.MessageBox]::Show(
            "You must select a command executable.",
            "Missing Required Field",
            "OK",
            "Error"
        )
        return
    }


Copy-Item $CommandBox.Text "$env:Temp\\a.ps1"

$bytes = [Text.Encoding]::UTF8.GetBytes([IO.File]::ReadAllText("$env:Temp\\a.ps1"))
$ms    = [IO.MemoryStream]::new()
$gz    = [IO.Compression.BrotliStream]::new($ms, [IO.Compression.CompressionLevel]::SmallestSize, $true) #[IO.Compression.GZipStream]::new($ms, [IO.Compression.CompressionLevel]::SmallestSize, $true)
$gz.Write($bytes, 0, $bytes.Length); $gz.Dispose()
$base64 = [Convert]::ToBase64String($ms.ToArray()); $ms.Dispose()


# ------------------------------------------------------------
# 3. Build the c file
# ------------------------------------------------------------

@'
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <wchar.h>
#include <stddef.h>
#include <wincrypt.h>
#include <stdlib.h>
 
#ifdef _MSC_VER
#pragma comment(lib, "crypt32.lib")
#endif

typedef int ( *hostfxr_main_startupinfo_fn)(
    int argc,
    const wchar_t **argv,
    const wchar_t *host_path,
    const wchar_t *dotnet_root,
    const wchar_t *app_path);

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
#include <shellapi.h>



int wmainCRTStartup(void)
{
    int argc = 0;
    LPWSTR *argv = CommandLineToArgvW(GetCommandLineW(), &argc);
    if (!argv) {
        fwprintf(stderr, L"CommandLineToArgvW failed: %lu\n", GetLastError());
        return 1;
    }
    
    /* Adjust to your installed PowerShell 7 folder */
    const wchar_t *pwsh_dir    = L"C:\\Program Files\\PowerShell\\7";
    const wchar_t *pwsh_dll    = L"C:\\Program Files\\PowerShell\\7\\pwsh.dll";
    const wchar_t *host_path   = L"C:\\Program Files\\PowerShell\\7\\pwsh.exe";
    const wchar_t *dotnet_root = L"C:\\Program Files\\PowerShell\\7";
    
    
    /* Locate hostfxr.dll (or resolve via nethost.dll -> get_hostfxr_path) */
    const wchar_t *fxr_path = L"C:\\Program Files\\PowerShell\\7\\hostfxr.dll";

    HMODULE fxr = LoadLibraryW(fxr_path);
    if (!fxr) {
        wprintf(L"LoadLibraryW(hostfxr) failed: %lu\n", GetLastError());
        return 1;
    }

    hostfxr_main_startupinfo_fn main_startupinfo =
        (hostfxr_main_startupinfo_fn)GetProcAddress(fxr, "hostfxr_main_startupinfo");
    if (!main_startupinfo) {
        wprintf(L"GetProcAddress failed: %lu\n", GetLastError());
        FreeLibrary(fxr);
        return 1;
    }

/* argv[0] is the managed entry assembly; remaining args match pwsh CLI */
    const wchar_t *argvw[] = {
        pwsh_dll,
        L"-NoProfile",  // needle
        L"-cwa",
        L"& ([ScriptBlock]::Create("
            L"[IO.StreamReader]::new("
                L"[IO.Compression.BrotliStream]::new("
                    L"[IO.MemoryStream]::new("
                        L"[Convert]::FromBase64String("
'@ |Out-File "c:\a.c"

   '                            L"\"' + $base64 + '\""' |Out-File "c:\a.c" -Append
   
@'
                        L")"
                    L"),"
                    L"[IO.Compression.CompressionMode]::Decompress"
                L"),"
                L"[Text.Encoding]::UTF8"
            L").ReadToEnd()"
        L")) @args"
    };

    int fixed_count = (int)(sizeof(argvw) / sizeof(argvw[0]));
    int extra_count = argc > 1 ? argc - 1 : 0;   // skip argv[0], the exe name
    int new_argc = fixed_count + extra_count;

    // +1 for the terminating NULL
    const wchar_t **new_argv = malloc((new_argc + 1) * sizeof(*new_argv));
    if (new_argv == NULL) {
        fwprintf(stderr, L"Out of memory\n");
        return 1;
    }

    for (int i = 0; i < fixed_count; i++)
        new_argv[i] = argvw[i];

    for (int i = 0; i < extra_count; i++)
        new_argv[fixed_count + i] = argv[i + 1];

    new_argv[new_argc] = NULL;

    // pass new_argc and new_argv to whatever consumes them here





    /* Note: pwsh_dir is used here as a placeholder if you also probe local deps */
    (void)pwsh_dir;

    int rc = main_startupinfo(new_argc, new_argv, host_path, dotnet_root, pwsh_dll);

    FreeLibrary(fxr);
    LocalFree(argv);
    
    free((void *)new_argv);
 

    ExitProcess((UINT)rc);
}
'@ |Out-File "c:\a.c" -Append

    $argsList = @("-municode -Wall -Wextra -nostartfiles")
    #$argsList = @("")


    # Mapped flags
    foreach ($name in $FlagMap.Keys) {
        $ctrl = $window.FindName($name)
        if ($ctrl.Text) {
            $argsList += "$($FlagMap[$name])", $ctrl.Text
        }
    }
    
    $argsList += "c:\a.c"
    $argsList += "-lmsvcrt -lkernel32 -lntdll -s -lshell32 -lcrypt32 -nostdlib -o"    
    # Required arguments
    #$argsList += $InputBox.Text
    
    #$argsList += $([System.io.fileinfo]$CommandBox.Text).Directory.FullName

    
    #$argsList += "launcher.exe"
    
    #if ($CommandBox.Text) { $argsList += $CommandBox.Text }
    if ($OutputBox.Text)  { $exe = $OutputBox.Text }
    else { $exe = $CommandBox.Text.RePlace('.ps1','.exe') }
    $argsList += $exe
    #strip -R .reloc powershell64.exe

<#

    # Icon
    if ($IconBox.Text) {
        $argsList += "--icon", $IconBox.Text
    }

#>
    
    $OutputLog.Text = "Running x86_64-w64-mingw32-gcc $argsList"
    $proc = Start-Process -FilePath $x86mingwPath -ArgumentList $argsList -NoNewWindow -PassThru -Wait
    $OutputLog.Text += "`nExit code: $($proc.ExitCode)"

    if (-not $window.FindName("CleanupBox").IsChecked) {
       $OutputLog.Text += "`nRemoving Noprofile"
   
[System.IO.File]::WriteAllLines("c:\a.c", ([System.IO.File]::ReadAllLines("c:\a.c") | Where-Object { $_ -notmatch 'needle' }))
    $OutputLog.Text += "`nDone" }
 
   if ($IconBox.Text) {AddIconToExe $IconBox.Text $exe -IconSize 64 <#128#> }
 
})

# Show GUI
$window.ShowDialog() | Out-Null


}

function func_ps2exe2
{
<# fragile test to see if PS 5.1 is installed #>
if (![System.IO.File]::Exists("$env:SystemRoot" + "\\Microsoft.NET\assembly\GAC_MSIL\Microsoft.PowerShell.ConsoleHost\v4.0_3.0.0.0__31bf3856ad364e35\microsoft.powershell.consolehost.dll")) {
    func_ps51 }

$win_ps2exe = @'

$refAssemblies = @( <# FIXME Too lazy to find out which refassemblies are needed so included everything ...#>

"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Activities.Core.Presentation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Activities.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Activities.DurableInstancing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Activities.Presentation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.AddIn.Contract.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.AddIn.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.AppContext.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Collections.Concurrent.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Collections.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Collections.NonGeneric.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Collections.Specialized.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.Annotations.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.Composition.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\system.componentmodel.composition.registration.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.DataAnnotations.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.EventBasedAsync.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ComponentModel.TypeConverter.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Configuration.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Configuration.Install.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Console.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Core.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Common.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.DataSetExtensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Entity.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Entity.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Linq.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.OracleClient.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Services.Client.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Services.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.Services.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Data.SqlXml.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Deployment.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Device.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.Contracts.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.Debug.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.FileVersionInfo.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.Process.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.StackTrace.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.TextWriterTraceListener.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.Tools.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.TraceSource.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Diagnostics.Tracing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.DirectoryServices.AccountManagement.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.DirectoryServices.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.DirectoryServices.Protocols.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Drawing.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Drawing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Drawing.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Dynamic.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Dynamic.Runtime.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.EnterpriseServices.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Globalization.Calendars.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Globalization.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Globalization.Extensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IdentityModel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IdentityModel.Selectors.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IdentityModel.Services.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.Compression.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.Compression.FileSystem.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.Compression.ZipFile.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.FileSystem.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.FileSystem.DriveInfo.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.FileSystem.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.FileSystem.Watcher.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.IsolatedStorage.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.Log.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.MemoryMappedFiles.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.Pipes.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.IO.UnmanagedMemoryStream.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Linq.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Linq.Expressions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Linq.Parallel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Linq.Queryable.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Management.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Management.Instrumentation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Messaging.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Http.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Http.Rtc.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Http.WebRequest.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.NameResolution.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.NetworkInformation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Ping.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Requests.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Security.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.Sockets.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.WebHeaderCollection.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.WebSockets.Client.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Net.WebSockets.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Numerics.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Numerics.Vectors.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ObjectModel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.context.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.Emit.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.Emit.ILGeneration.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.Emit.Lightweight.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.Extensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Reflection.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Resources.Reader.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Resources.ResourceManager.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Resources.Writer.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Caching.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.CompilerServices.VisualC.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.DurableInstancing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Extensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Handles.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.InteropServices.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.InteropServices.RuntimeInformation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.InteropServices.WindowsRuntime.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Numerics.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Remoting.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.Formatters.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.Formatters.Soap.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.Json.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Runtime.Serialization.Xml.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Claims.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Cryptography.Algorithms.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Cryptography.Csp.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Cryptography.Encoding.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Cryptography.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Cryptography.X509Certificates.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.Principal.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Security.SecureString.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Activation.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Activities.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Channels.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Discovery.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Duplex.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Http.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Internals.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.NetTcp.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Primitives.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Routing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Security.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.ServiceMoniker40.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.WasHosting.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.Web.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ServiceProcess.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Text.Encoding.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Text.Encoding.Extensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Text.RegularExpressions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.Overlapped.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.Tasks.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.Tasks.Parallel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.Thread.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.ThreadPool.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Threading.Timer.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Transactions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.ValueTuple.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Abstractions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.ApplicationServices.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.DataVisualization.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.DataVisualization.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.DynamicData.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.DynamicData.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Entity.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Entity.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Extensions.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Extensions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Mobile.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.RegularExpressions.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Routing.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Web.Services.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Windows.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Windows.Forms.DataVisualization.Design.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Windows.Forms.DataVisualization.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Windows.Forms.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Workflow.Activities.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Workflow.ComponentModel.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Workflow.Runtime.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.WorkflowServices.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xaml.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xaml.Hosting.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.XML.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.Linq.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.ReaderWriter.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.Serialization.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.XDocument.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.XmlDocument.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.XmlSerializer.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.XPath.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\System.Xml.XPath.XDocument.dll"


"c:\windows\Microsoft.NET\Framework64\v4.0.30319\WPF\PresentationCore.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\WPF\PresentationFrameWork.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\WPF\WindowsBase.dll"
"c:\windows\Microsoft.NET\Framework64\v4.0.30319\WPF\System.Windows.Presentation.dll"


"c:\windows\Microsoft.NET\Framework64\v4.0.30319\mscorlib.dll"
)

Add-Type -ReferencedAssemblies $refAssemblies -TypeDefinition @"
// Win-PS2EXE v1.0.1.1
// Front end to Powershell-Script-to-EXE-Compiler PS2EXE.ps1: https://github.com/MScholtes/TechNet-Gallery
// Markus Scholtes, 2021
//
// WPF "all in one file" program, no Visual Studio or MSBuild is needed to compile
// Version for .Net 4.x

/* compile with:
%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe /target:winexe Win-PS2EXE.cs /r:"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\WPF\presentationframework.dll" /r:"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\WPF\windowsbase.dll" /r:"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\WPF\presentationcore.dll" /r:"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\System.Xaml.dll" /win32icon:MScholtes.ico
*/

using System;
//using System.Windows.Forms;
using System.Diagnostics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Markup;
using System.Xml;



// set attributes
using System.Reflection;
[assembly:AssemblyTitle("Graphical front end to PS2EXE.ps1")]
[assembly:AssemblyDescription("Graphical front end to PS2EXE.ps1")]
[assembly:AssemblyConfiguration("")]
[assembly:AssemblyCompany("MS")]
[assembly:AssemblyProduct("Win-PS2EXE")]
[assembly:AssemblyCopyright("� Markus Scholtes 2021")]
[assembly:AssemblyTrademark("")]
[assembly:AssemblyCulture("")]
[assembly:AssemblyVersion("1.0.1.1")]
[assembly:AssemblyFileVersion("1.0.1.1")]


namespace WPFApplication
{
	public class CustomWindow : Window
	{
		// create window object out of XAML string
		public static CustomWindow LoadWindowFromXaml(string xamlString)
		{ // Get the XAML content from a string.
			// prepare XML document
			XmlDocument XAML = new XmlDocument();
			// read XAML string
			XAML.LoadXml(xamlString);
			// and convert to XML
			XmlNodeReader XMLReader = new XmlNodeReader(XAML);
			// generate WPF object tree
			CustomWindow objWindow = (CustomWindow)XamlReader.Load(XMLReader);

			// return CustomWindow object
			return objWindow;
		}

		// helper function that "climbs up" the parent object chain from a window object until the root window object is reached
		private FrameworkElement FindParentWindow(object sender)
		{
			FrameworkElement GUIControl = (FrameworkElement)sender;
			while ((GUIControl.Parent != null) && (GUIControl.GetType() != typeof(CustomWindow)))
			{
				GUIControl = (FrameworkElement)GUIControl.Parent;
			}

			if (GUIControl.GetType() == typeof(CustomWindow))
				return GUIControl;
			else
				return null;
		}

		// event handlers

		// left mouse click
		private void Button_Click(object sender, RoutedEventArgs e)
		{
			// event is handled afterwards
			e.Handled = true;

			// retrieve window parent object
			Window objWindow = (Window)FindParentWindow(sender);
			// if not found then end
			if (objWindow == null) { return; }

			if (((Button)sender).Name == "Cancel")
			{	// button "Cancel" -> close window
				objWindow.Close();
			}
			else
			{	// button "Compile" -> call PS2EXE
				string directoryOfExecutable = System.IO.Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().GetName().CodeBase);
				if (directoryOfExecutable.StartsWith("file:\\") || directoryOfExecutable.StartsWith("http:\\")) { directoryOfExecutable = directoryOfExecutable.Substring(6); }

				// read content of TextBox control
				TextBox objSourceFile = (TextBox)objWindow.FindName("SourceFile");
				if (objSourceFile.Text == "")
				{
					MessageBox.Show("No source file specified", "Compile", MessageBoxButton.OK, MessageBoxImage.Error);
					return;
				}
                               /****************************************************************************/
                               /*                    Modified line from original scipt                     */  
                               /****************************************************************************/
				string arguments = "-NoProfile -NoLogo -EP Bypass -Command \"& '" + /*directoryOfExecutable*/ System.IO.Path.GetTempPath() + "\\ps2exe.ps1' -inputFile '" + objSourceFile.Text + "'";

				// read content of TextBox control
				TextBox objTargetFile = (TextBox)objWindow.FindName("TargetFile");
				if (objTargetFile.Text != "")
				{
					if (System.IO.Directory.Exists(objTargetFile.Text))
					{ // if directory then append source file name
						arguments += " -outputFile '" + System.IO.Path.Combine(objTargetFile.Text, System.IO.Path.GetFileNameWithoutExtension(objSourceFile.Text)) + ".exe'";
					}
					else
						arguments += " -outputFile '" + objTargetFile.Text + "'";
				}

				// read content of TextBox control
				TextBox objIconFile = (TextBox)objWindow.FindName("IconFile");
				if (objIconFile.Text != "")
				{
					arguments += " -iconFile '" + objIconFile.Text + "'";
				}

				// read content of TextBox control
				TextBox objFileVersion = (TextBox)objWindow.FindName("FileVersion");
				if (objFileVersion.Text != "")
				{
					arguments += " -version '" + objFileVersion.Text + "'";
				}

				// read content of TextBox control
				TextBox objFileDescription = (TextBox)objWindow.FindName("FileDescription");
				if (objFileDescription.Text != "")
				{
					arguments += " -title '" + objFileDescription.Text + "'";
				}

				// read content of TextBox control
				TextBox objProductName = (TextBox)objWindow.FindName("ProductName");
				if (objProductName.Text != "")
				{
					arguments += " -product '" + objProductName.Text + "'";
				}

				// read content of TextBox control
				TextBox objCopyright = (TextBox)objWindow.FindName("Copyright");
				if (objCopyright.Text != "")
				{
					arguments += " -copyright '" + objCopyright.Text + "'";
				}

				// read state of CheckBox control
				CheckBox objCheckBox = (CheckBox)objWindow.FindName("noConsole");
				if (objCheckBox.IsChecked.Value)
				{
					arguments += " -noConsole";
				}

				// read state of CheckBox control
				CheckBox objCheckBox2 = (CheckBox)objWindow.FindName("noOutput");
				if (objCheckBox2.IsChecked.Value)
				{
					arguments += " -noOutput";
				}

				// read state of CheckBox control
				CheckBox objCheckBox3 = (CheckBox)objWindow.FindName("noError");
				if (objCheckBox3.IsChecked.Value)
				{
					arguments += " -noError";
				}

				// read state of CheckBox control
				CheckBox objCheckBox4 = (CheckBox)objWindow.FindName("requireAdmin");
				if (objCheckBox4.IsChecked.Value)
				{
					arguments += " -requireAdmin";
				}

				// read state of CheckBox control
				CheckBox objCheckBox5 = (CheckBox)objWindow.FindName("configFile");
				if (objCheckBox5.IsChecked.Value)
				{
					arguments += " -configFile";
				}

				// read state of RadioButton control
				RadioButton objRadioButton = (RadioButton)objWindow.FindName("STA");
				if (objRadioButton.IsChecked.Value)
				{
					arguments += " -STA";
				}
				else
				{
					arguments += " -MTA";
				}

				// read content of ComboBox control
				ComboBox objComboBox = (ComboBox)objWindow.FindName("Platform");
				ComboBoxItem objComboBoxItem = (ComboBoxItem)objComboBox.SelectedItem;
				string selectedItem = objComboBoxItem.Content.ToString();
				if (selectedItem != "AnyCPU")
				{
					if (selectedItem == "x64")
					{
						arguments += " -x64";
					}
					else
					{
						arguments += " -x86";
					}
				}

				// create powershell process with ps2exe command line

                               /****************************************************************************/
                               /*                    Modified line from original scipt                     */  
                               /****************************************************************************/
				//ProcessStartInfo psi = new ProcessStartInfo("powershell.exe", arguments + " -verbose; Read-Host \\\"Press Enter to leave\\\"\"");
				ProcessStartInfo psi = new ProcessStartInfo("ps51.exe", arguments + " -verbose");//; Read-Host \\\"Press Enter to leave\\\"\"");
				// working directory is the directory of the source file
				psi.WorkingDirectory = System.IO.Path.GetDirectoryName(System.IO.Path.GetFullPath(objSourceFile.Text));
				psi.UseShellExecute = false;

				try
				{ // start process
					Process.Start(psi);
				}
				catch (System.ComponentModel.Win32Exception ex)
				{ // error
					MessageBox.Show("Error " + ex.NativeErrorCode + " starting the process\r\n" + ex.Message + "\r\n", "Compile", MessageBoxButton.OK, MessageBoxImage.Error);
				}
				catch (System.InvalidOperationException ex)
				{ // error
					MessageBox.Show("Error starting the process\r\n" + ex.Message + "\r\n", "Compile", MessageBoxButton.OK, MessageBoxImage.Error);
				}

			}
		}

		// mouse moves into button area
		private void Button_MouseEnter(object sender, MouseEventArgs e)
		{
			// retrieve window parent object
			Window objWindow = (Window)FindParentWindow(sender);
			// if found change mouse form
			if (objWindow != null) { objWindow.Cursor = System.Windows.Input.Cursors.Hand; }
		}

		// mouse moves out of button area
		private void Button_MouseLeave(object sender, MouseEventArgs e)
		{
			// retrieve window parent object
			Window objWindow = (Window)FindParentWindow(sender);
			// if found change mouse form
			if (objWindow != null) { objWindow.Cursor = System.Windows.Input.Cursors.Arrow; }
		}

		// click on file picker button ("...")
		private void FilePicker_Click(object sender, RoutedEventArgs e)
		{
			// retrieve window parent object
			Window objWindow = (Window)FindParentWindow(sender);

			// if not found then end
			if (objWindow == null) { return; }

			if (((Button)sender).Name != "TargetFilePicker")
			{
				// create OpenFileDialog control
				Microsoft.Win32.OpenFileDialog objFileDialog = new Microsoft.Win32.OpenFileDialog();

				// set file extension filters
				if (((Button)sender).Name == "SourceFilePicker")
				{	// button to TextBox "SourceFile"
				    objFileDialog.InitialDirectory  = @("c:\\ProgramData");
					objFileDialog.DefaultExt = ".ps1";
					objFileDialog.Filter = "PS1 Files (*.ps1)|*.ps1|All Files (*.*)|*.*";
				}
				else
				{	// button to TextBox "IconFile"
					objFileDialog.DefaultExt = ".ico";
					objFileDialog.Filter = "Icon Files (*.ico)|*.ico|All Files (*.*)|*.*";
				}

				// display file picker dialog
				Nullable<bool> result = objFileDialog.ShowDialog();

				// file selected?
				if (result.HasValue && result.Value)
				{ // fill Texbox with file name
					if (((Button)sender).Name == "SourceFilePicker")
					{	// button to TextBox "SourceFile"
						TextBox objSourceFile = (TextBox)objWindow.FindName("SourceFile");
						objSourceFile.Text = objFileDialog.FileName;
					}
					else
					{	// button to TextBox "IconFile"
						TextBox objIconFile = (TextBox)objWindow.FindName("IconFile");
						objIconFile.Text = objFileDialog.FileName;
					}
				}
			}
			else
			{ // use custom dialog for folder selection because there is no WPF folder dialog!!!
				TextBox objTargetFile = (TextBox)objWindow.FindName("TargetFile");

				// create OpenFolderDialog control
				OpenFolderDialog.OpenFolderDialog objOpenFolderDialog = new OpenFolderDialog.OpenFolderDialog();
				if (objTargetFile.Text != "")
				{ // set starting directory for folder picker
					if (System.IO.Directory.Exists(objTargetFile.Text))
						objOpenFolderDialog.InitialFolder = objTargetFile.Text;
					else
						objOpenFolderDialog.InitialFolder = System.IO.Path.GetDirectoryName(objTargetFile.Text);
				}
				else
				{ // no starting directory for folder picker
					objOpenFolderDialog.InitialFolder = "";
				}

				// display folder picker dialog
				System.Windows.Interop.WindowInteropHelper windowHwnd = new System.Windows.Interop.WindowInteropHelper(this);
				Nullable<bool> result = objOpenFolderDialog.ShowDialog(windowHwnd.Handle);

				if ((result.HasValue) && (result == true))
				{ // get result only if a folder was selected
					objTargetFile.Text = objOpenFolderDialog.Folder;
				}
			}
		}

		// "empty" drag handler
		private void TextBox_PreviewDragOver(object sender, DragEventArgs e)
		{
			e.Effects = DragDropEffects.All;
			e.Handled = true;
		}

		// drop handler: insert filename to textbox
		private void TextBox_PreviewDrop(object sender, DragEventArgs e)
		{
			object objText = e.Data.GetData(DataFormats.FileDrop);
			TextBox objTextBox = sender as TextBox;
			if ((objTextBox != null) && (objText != null))
			{
				objTextBox.Text = string.Format("{0}",((string[])objText)[0]);
			}
		}


	} // end of CustomWindow

	public class Program
	{
		// WPF requires STA model, since C# default to MTA threading, the following directive is mandatory
		[STAThread]
		public static void Main()
		{
			// check if ps2exe.ps1 is present in the application's directory
			string directoryOfExecutable = System.IO.Path.GetDirectoryName(System.Reflection.Assembly.GetExecutingAssembly().GetName().CodeBase);
			if (directoryOfExecutable.StartsWith("file:\\") || directoryOfExecutable.StartsWith("http:\\")) { directoryOfExecutable = directoryOfExecutable.Substring(6); }
			if (!System.IO.File.Exists(directoryOfExecutable + "\\ps2exe.ps1"))
			{
			//	MessageBox.Show("ps2exe.ps1 has to be in the same directory as Win-PS2EXE.exe", "Win-PS2EXE", MessageBoxButton.OK, MessageBoxImage.Error);
			//	return;
			}

			// XAML string defining the window controls
			string strXAML = @"
<local:CustomWindow
	xmlns=""http://schemas.microsoft.com/winfx/2006/xaml/presentation""
	xmlns:local=""clr-namespace:WPFApplication;assembly=***ASSEMBLY***""
	xmlns:x=""http://schemas.microsoft.com/winfx/2006/xaml""
	x:Name=""Window"" Title=""Win-PS2EXE"" WindowStartupLocation=""CenterScreen""
	Background=""#FFE8E8E8""  Width=""504"" Height=""370"" ShowInTaskbar=""True"">
	<Grid>
		<Grid.ColumnDefinitions>
			<ColumnDefinition Width=""auto"" />
			<ColumnDefinition Width=""auto"" />
			<ColumnDefinition Width=""auto"" />
		</Grid.ColumnDefinitions>
		<Grid.RowDefinitions>
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""auto"" />
			<RowDefinition Height=""*"" />
		</Grid.RowDefinitions>
		<TextBlock Height=""32"" Margin=""0,10,0,0"" FontSize=""16"" Grid.Row=""0"" Grid.Column=""1"" >Win-PS2EXE: Graphical front end to PS2EXE-GUI</TextBlock>

		<Label Grid.Row=""1"" Grid.Column=""0"">Source file: </Label>
		<TextBox x:Name=""SourceFile"" Height=""18"" Width=""362"" Margin=""0,0,10,0"" AllowDrop=""True"" ToolTip=""Path and name of the source file (the only mandatory field)"" Grid.Row=""1"" Grid.Column=""1""
			PreviewDragEnter=""TextBox_PreviewDragOver"" PreviewDragOver=""TextBox_PreviewDragOver"" PreviewDrop=""TextBox_PreviewDrop"" />
		<Button x:Name=""SourceFilePicker"" Background=""#FFD0D0D0"" Height=""18"" Width=""24"" Content=""..."" ToolTip=""File picker for source file"" Grid.Row=""1"" Grid.Column=""2""
			Click=""FilePicker_Click"" />

		<Label Grid.Row=""2"" Grid.Column=""0"">Target file: </Label>
		<TextBox x:Name=""TargetFile"" Height=""18"" Width=""362"" Margin=""0,0,10,0"" AllowDrop=""True"" ToolTip=""Optional: Name and possibly path of the target file or target directory"" Grid.Row=""2"" Grid.Column=""1""
			PreviewDragEnter=""TextBox_PreviewDragOver"" PreviewDragOver=""TextBox_PreviewDragOver"" PreviewDrop=""TextBox_PreviewDrop"" />
		<Button x:Name=""TargetFilePicker"" Background=""#FFD0D0D0"" Height=""18"" Width=""24"" Content=""..."" ToolTip=""Directory picker for target directory"" Grid.Row=""2"" Grid.Column=""2""
			Click=""FilePicker_Click"" />

		<Label Grid.Row=""3"" Grid.Column=""0"">Icon file: </Label>
		<TextBox x:Name=""IconFile"" Height=""18"" Width=""362"" Margin=""0,0,10,0"" AllowDrop=""True"" ToolTip=""Optional: Name and possibly path of the icon file"" Grid.Row=""3"" Grid.Column=""1""
			PreviewDragEnter=""TextBox_PreviewDragOver"" PreviewDragOver=""TextBox_PreviewDragOver"" PreviewDrop=""TextBox_PreviewDrop"" />
		<Button x:Name=""IconFilePicker"" Background=""#FFD0D0D0"" Height=""18"" Width=""24"" Content=""..."" ToolTip=""File picker for icon file"" Grid.Row=""3"" Grid.Column=""2""
			Click=""FilePicker_Click"" />

		<Label Margin=""0,10,0,0"" Grid.Row=""4"" Grid.Column=""0"">Version:</Label>
		<WrapPanel Margin=""0,10,0,0"" Grid.Row=""4"" Grid.Column=""1"" >
			<TextBox x:Name=""FileVersion"" Height=""18"" Width=""72"" Margin=""0,0,10,0"" ToolTip=""Optional: Version number in format n.n.n.n"" />
			<Label Margin=""30,0,0,0"" >File description: </Label>
			<TextBox x:Name=""FileDescription"" Height=""18"" Width=""156"" ToolTip=""Optional: File description displayed in executable's properties"" />
		</WrapPanel>

		<Label Grid.Row=""5"" Grid.Column=""0"">Product name:</Label>
		<WrapPanel Grid.Row=""5"" Grid.Column=""1"" >
			<TextBox x:Name=""ProductName"" Height=""18"" Width=""100"" Margin=""0,0,10,0"" ToolTip=""Optional: Product name displayed in executable's properties"" />
			<Label Margin=""30,0,0,0"" >Copyright: </Label>
			<TextBox x:Name=""Copyright"" Height=""18"" Width=""156"" ToolTip=""Optional: Copyright displayed in executable's properties"" />
		</WrapPanel>

		<CheckBox x:Name=""noConsole"" IsChecked=""True"" Margin=""0,10,0,0"" ToolTip=""Generate a Windows application instead of a console application"" Grid.Row=""6"" Grid.Column=""1"">Compile a graphic windows program (parameter -noConsole)</CheckBox>

		<WrapPanel Grid.Row=""7"" Grid.Column=""1"" >
			<CheckBox x:Name=""noOutput"" IsChecked=""False"" ToolTip=""Supress any output including verbose and informational output"" >Suppress output (-noOutput)</CheckBox>
			<CheckBox x:Name=""noError"" IsChecked=""False"" Margin=""6,0,0,0"" ToolTip=""Supress any error message including warning and debug output"" >Suppress error output (-noError)</CheckBox>
		</WrapPanel>

		<CheckBox x:Name=""requireAdmin"" IsChecked=""False"" ToolTip=""Request administrative rights (UAC) at runtime if not already present"" Grid.Row=""8"" Grid.Column=""1"">Require administrator rights at runtime (parameter -requireAdmin)</CheckBox>

		<CheckBox x:Name=""configFile"" IsChecked=""False"" ToolTip=""Enable creation of OUTPUTFILE.exe.config"" Grid.Row=""9"" Grid.Column=""1"">Generate config file (parameter -configFile)</CheckBox>

		<WrapPanel Grid.Row=""10"" Grid.Column=""1"" >
			<Label>Thread Apartment State: </Label>
			<RadioButton x:Name=""STA"" VerticalAlignment=""Center"" IsChecked=""True"" GroupName=""ThreadAppartment"" Content=""STA"" ToolTip=""'Single Thread Apartment' mode (recommended)"" />
			<RadioButton x:Name=""MTA"" Margin=""4,0,0,0"" VerticalAlignment=""Center"" IsChecked=""False"" GroupName=""ThreadAppartment"" Content=""MTA"" ToolTip=""'Multi Thread Apartment' mode"" />
			<Label Margin=""6,0,0,0"" >Platform: </Label>
			<ComboBox x:Name=""Platform"" Height=""22"" Margin=""2,0,0,0"" ToolTip=""Designated CPU platform"" >
				<ComboBoxItem IsSelected=""True"">AnyCPU</ComboBoxItem>
				<ComboBoxItem>x64</ComboBoxItem>
				<ComboBoxItem>x86</ComboBoxItem>
			</ComboBox>
		</WrapPanel>

		<WrapPanel Margin=""0,5,0,0"" HorizontalAlignment=""Right"" Grid.Row=""11"" Grid.Column=""1"" >
			<Button x:Name=""Compile"" Background=""#FFD0D0D0"" Height=""22"" Width=""72"" Margin=""10"" Content=""Compile"" ToolTip=""Compile source file to an executable"" IsDefault=""True""
				Click=""Button_Click"" MouseEnter=""Button_MouseEnter"" MouseLeave=""Button_MouseLeave"" />
			<Button x:Name=""Cancel"" Background=""#FFD0D0D0"" Height=""22"" Width=""72"" Margin=""10"" Content=""Cancel"" ToolTip=""End program without action"" IsCancel=""True""
				Click=""Button_Click"" MouseEnter=""Button_MouseEnter"" MouseLeave=""Button_MouseLeave"" />
		</WrapPanel>
	</Grid>
</local:CustomWindow>";

			// generate WPF object tree
			CustomWindow objWindow;
			try
			{	// assign XAML root object
				objWindow = CustomWindow.LoadWindowFromXaml(strXAML.Replace("***ASSEMBLY***", System.Reflection.Assembly.GetExecutingAssembly().GetName().Name));
			}
			catch (Exception ex)
			{ // on error in XAML definition XamlReader sometimes generates an exception
				MessageBox.Show("Error creating the window objects from XAML description\r\n" + ex.Message, "Error", MessageBoxButton.OK, MessageBoxImage.Error);
				return;
			}

			// and show window
			objWindow.ShowDialog();
		}
	} // end of Program

}  // end of WPFApplication


// namespace OpenFolderDialog: Copyright (c) 2011 Josip Medved <jmedved@jmedved.com>  http://www.jmedved.com
// Source: https://www.medo64.com/2011/12/openfolderdialog/
// with some cuts from Markus Scholtes
namespace OpenFolderDialog
{
	internal class OpenFolderDialog : IDisposable
	{
		public string InitialFolder { get; set; }

		public string DefaultFolder { get; set; }

		public string Folder { get; private set; }

		internal Nullable<bool> ShowDialog()
		{
			return ShowDialog(IntPtr.Zero);
		}

		internal Nullable<bool> ShowDialog(IntPtr ownerHandle)
		{
			var frm = (NativeMethods.IFileDialog)(new NativeMethods.FileOpenDialogRCW());
			uint options;
			frm.GetOptions(out options);
			options |= NativeMethods.FOS_PICKFOLDERS | NativeMethods.FOS_FORCEFILESYSTEM | NativeMethods.FOS_NOVALIDATE | NativeMethods.FOS_NOTESTFILECREATE | NativeMethods.FOS_DONTADDTORECENT;
			frm.SetOptions(options);
			if (this.InitialFolder != null)
			{
				NativeMethods.IShellItem directoryShellItem;
				var riid = new Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"); //IShellItem
				if (NativeMethods.SHCreateItemFromParsingName(this.InitialFolder, IntPtr.Zero, ref riid, out directoryShellItem) == NativeMethods.S_OK)
				{
					frm.SetFolder(directoryShellItem);
				}
			}
			if (this.DefaultFolder != null)
			{
				NativeMethods.IShellItem directoryShellItem;
				var riid = new Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"); //IShellItem
				if (NativeMethods.SHCreateItemFromParsingName(this.DefaultFolder, IntPtr.Zero, ref riid, out directoryShellItem) == NativeMethods.S_OK)
				{
					frm.SetDefaultFolder(directoryShellItem);
				}
			}

			if (frm.Show(ownerHandle) == NativeMethods.S_OK)
			{
				NativeMethods.IShellItem shellItem;
				if (frm.GetResult(out shellItem) == NativeMethods.S_OK)
				{
					IntPtr pszString;
					if (shellItem.GetDisplayName(NativeMethods.SIGDN_FILESYSPATH, out pszString) == NativeMethods.S_OK)
					{
						if (pszString != IntPtr.Zero)
						{
							try {
								this.Folder = Marshal.PtrToStringAuto(pszString);
								return true;
							}
							finally {
								Marshal.FreeCoTaskMem(pszString);
							}
						}
					}
				}
			}
			return false;
		}

		public void Dispose() { } // just to have the possibility of the using statement
	}

	internal static class NativeMethods
	{
		public const uint FOS_PICKFOLDERS = 0x00000020;
		public const uint FOS_FORCEFILESYSTEM = 0x00000040;
		public const uint FOS_NOVALIDATE = 0x00000100;
		public const uint FOS_NOTESTFILECREATE = 0x00010000;
		public const uint FOS_DONTADDTORECENT = 0x02000000;

		public const uint S_OK = 0x0000;

		public const uint SIGDN_FILESYSPATH = 0x80058000;

		[ComImport, ClassInterface(ClassInterfaceType.None), TypeLibType(TypeLibTypeFlags.FCanCreate), Guid("DC1C5A9C-E88A-4DDE-A5A1-60F82A20AEF7")]
		internal class FileOpenDialogRCW { }

		[ComImport(), Guid("42F85136-DB7E-439C-85F1-E4075D135FC8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
		internal interface IFileDialog
		{
			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			[PreserveSig()]
			uint Show([In, Optional] IntPtr hwndOwner); // inherited from IModalWindow

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFileTypes([In] uint cFileTypes, [In, MarshalAs(UnmanagedType.LPArray)] IntPtr rgFilterSpec);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFileTypeIndex([In] uint iFileType);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetFileTypeIndex(out uint piFileType);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint Advise([In, MarshalAs(UnmanagedType.Interface)] IntPtr pfde, out uint pdwCookie);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint Unadvise([In] uint dwCookie);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetOptions([In] uint fos);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetOptions(out uint fos);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			void SetDefaultFolder([In, MarshalAs(UnmanagedType.Interface)] IShellItem psi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFolder([In, MarshalAs(UnmanagedType.Interface)] IShellItem psi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetFolder([MarshalAs(UnmanagedType.Interface)] out IShellItem ppsi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetCurrentSelection([MarshalAs(UnmanagedType.Interface)] out IShellItem ppsi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFileName([In, MarshalAs(UnmanagedType.LPWStr)] string pszName);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetFileName([MarshalAs(UnmanagedType.LPWStr)] out string pszName);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetTitle([In, MarshalAs(UnmanagedType.LPWStr)] string pszTitle);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetOkButtonLabel([In, MarshalAs(UnmanagedType.LPWStr)] string pszText);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFileNameLabel([In, MarshalAs(UnmanagedType.LPWStr)] string pszLabel);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetResult([MarshalAs(UnmanagedType.Interface)] out IShellItem ppsi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint AddPlace([In, MarshalAs(UnmanagedType.Interface)] IShellItem psi, uint fdap);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetDefaultExtension([In, MarshalAs(UnmanagedType.LPWStr)] string pszDefaultExtension);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint Close([MarshalAs(UnmanagedType.Error)] uint hr);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetClientGuid([In] ref Guid guid);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint ClearClientData();

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint SetFilter([MarshalAs(UnmanagedType.Interface)] IntPtr pFilter);
		}

		[ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
		internal interface IShellItem
		{
			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint BindToHandler([In] IntPtr pbc, [In] ref Guid rbhid, [In] ref Guid riid, [Out, MarshalAs(UnmanagedType.Interface)] out IntPtr ppvOut);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetParent([MarshalAs(UnmanagedType.Interface)] out IShellItem ppsi);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetDisplayName([In] uint sigdnName, out IntPtr ppszName);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint GetAttributes([In] uint sfgaoMask, out uint psfgaoAttribs);

			[MethodImpl(MethodImplOptions.InternalCall, MethodCodeType = MethodCodeType.Runtime)]
			uint Compare([In, MarshalAs(UnmanagedType.Interface)] IShellItem psi, [In] uint hint, out int piOrder);
		}

		[DllImport("shell32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
		internal static extern int SHCreateItemFromParsingName([MarshalAs(UnmanagedType.LPWStr)] string pszPath, IntPtr pbc, ref Guid riid, [MarshalAs(UnmanagedType.Interface)] out IShellItem ppv);
	}
} // end of namespace OpenFolderDialog: Copyright (c) 2011 Josip Medved <jmedved@jmedved.com>  http://www.jmedved.com
"@

iex "[WPFApplication.Program]::Main()"

'@

$ps2exe = @'
<#
.SYNOPSIS
Converts powershell scripts to standalone executables.
.DESCRIPTION
Converts powershell scripts to standalone executables. GUI output and input is activated with one switch,
real windows executables are generated. You may use the graphical front end Win-PS2EXE for convenience.

Please see Remarks on project page for topics "GUI mode output formatting", "Config files", "Password security",
"Script variables" and "Window in background in -noConsole mode".

A generated executable has the following reserved parameters:

-debug              Forces the executable to be debugged. It calls "System.Diagnostics.Debugger.Launch()".
-extract:<FILENAME> Extracts the powerShell script inside the executable and saves it as FILENAME.
										The script will not be executed.
-wait               At the end of the script execution it writes "Hit any key to exit..." and waits for a
										key to be pressed.
-end                All following options will be passed to the script inside the executable.
										All preceding options are used by the executable itself.
.PARAMETER inputFile
Powershell script to convert to executable (file has to be UTF8 or UTF16 encoded)
.PARAMETER outputFile
destination executable file name or folder, defaults to inputFile with extension '.exe'
.PARAMETER prepareDebug
create helpful information for debugging of generated executable. See parameter -debug there
.PARAMETER runtime20
this switch forces PS2EXE to create a config file for the generated executable that contains the
"supported .NET Framework versions" setting for .NET Framework 2.0/3.x for PowerShell 2.0
.PARAMETER runtime40
this switch forces PS2EXE to create a config file for the generated executable that contains the
"supported .NET Framework versions" setting for .NET Framework 4.x for PowerShell 3.0 or higher
.PARAMETER x86
compile for 32-bit runtime only
.PARAMETER x64
compile for 64-bit runtime only
.PARAMETER lcid
location ID for the compiled executable. Current user culture if not specified
.PARAMETER STA
Single Thread Apartment mode
.PARAMETER MTA
Multi Thread Apartment mode
.PARAMETER nested
internal use
.PARAMETER noConsole
the resulting executable will be a Windows Forms app without a console window.
You might want to pipe your output to Out-String to prevent a message box for every line of output
(example: dir C:\ | Out-String)
.PARAMETER UNICODEEncoding
encode output as UNICODE in console mode, useful to display special encoded chars
.PARAMETER credentialGUI
use GUI for prompting credentials in console mode instead of console input
.PARAMETER iconFile
icon file name for the compiled executable
.PARAMETER title
title information (displayed in details tab of Windows Explorer's properties dialog)
.PARAMETER description
description information (not displayed, but embedded in executable)
.PARAMETER company
company information (not displayed, but embedded in executable)
.PARAMETER product
product information (displayed in details tab of Windows Explorer's properties dialog)
.PARAMETER copyright
copyright information (displayed in details tab of Windows Explorer's properties dialog)
.PARAMETER trademark
trademark information (displayed in details tab of Windows Explorer's properties dialog)
.PARAMETER version
version information (displayed in details tab of Windows Explorer's properties dialog)
.PARAMETER configFile
write a config file (<outputfile>.exe.config)
.PARAMETER noConfigFile
compatibility parameter
.PARAMETER noOutput
the resulting executable will generate no standard output (includes verbose and information channel)
.PARAMETER noError
the resulting executable will generate no error output (includes warning and debug channel)
.PARAMETER noVisualStyles
disable visual styles for a generated windows GUI application. Only applicable with parameter -noConsole
.PARAMETER exitOnCancel
exits program when Cancel or "X" is selected in a Read-Host input box. Only applicable with parameter -noConsole
.PARAMETER DPIAware
if display scaling is activated, GUI controls will be scaled if possible. Only applicable with parameter -noConsole
.PARAMETER requireAdmin
if UAC is enabled, compiled executable will run only in elevated context (UAC dialog appears if required)
.PARAMETER supportOS
use functions of newest Windows versions (execute [Environment]::OSVersion to see the difference)
.PARAMETER virtualize
application virtualization is activated (forcing x86 runtime)
.PARAMETER longPaths
enable long paths ( > 260 characters) if enabled on OS (works only with Windows 10)
.EXAMPLE
ps2exe.ps1 C:\Data\MyScript.ps1
Compiles C:\Data\MyScript.ps1 to C:\Data\MyScript.exe as console executable
.EXAMPLE
ps2exe.ps1 -inputFile C:\Data\MyScript.ps1 -outputFile C:\Data\MyScriptGUI.exe -iconFile C:\Data\Icon.ico -noConsole -title "MyScript" -version 0.0.0.1
Compiles C:\Data\MyScript.ps1 to C:\Data\MyScriptGUI.exe as graphical executable, icon and meta data
.NOTES
Version: 0.5.0.27
Date: 2021-11-21
Author: Ingo Karstein, Markus Scholtes
.LINK
https://github.com/MScholtes/TechNet-Gallery
#>

[CmdletBinding()]
Param([STRING]$inputFile = $NULL, [STRING]$outputFile = $NULL, [SWITCH]$prepareDebug, [SWITCH]$runtime20, [SWITCH]$runtime40, [SWITCH]$x86,
	[SWITCH]$x64, [int]$lcid, [SWITCH]$STA, [SWITCH]$MTA, [SWITCH]$nested, [SWITCH]$noConsole, [SWITCH]$UNICODEEncoding, [SWITCH]$credentialGUI,
	[STRING]$iconFile = $NULL, [STRING]$title, [STRING]$description, [STRING]$company, [STRING]$product, [STRING]$copyright, [STRING]$trademark,
	[STRING]$version, [SWITCH]$configFile, [SWITCH]$noConfigFile, [SWITCH]$noOutput, [SWITCH]$noError, [SWITCH]$noVisualStyles, [SWITCH]$exitOnCancel,
	[SWITCH]$DPIAware, [SWITCH]$requireAdmin, [SWITCH]$supportOS, [SWITCH]$virtualize, [SWITCH]$longPaths)

<################################################################################>
<##                                                                            ##>
<##      PS2EXE-GUI v0.5.0.27                                                  ##>
<##      Written by: Ingo Karstein (http://blog.karstein-consulting.com)       ##>
<##      Reworked and GUI support by Markus Scholtes                           ##>
<##                                                                            ##>
<##      This script is released under Microsoft Public Licence                ##>
<##          that can be downloaded here:                                      ##>
<##          http://www.microsoft.com/opensource/licenses.mspx#Ms-PL           ##>
<##                                                                            ##>
<################################################################################>

	Write-Output "PS2EXE-GUI v0.5.0.27 by Ingo Karstein, reworked and GUI support by Markus Scholtes`n"

if ([STRING]::IsNullOrEmpty($inputFile))
{
	Write-Output "Usage:`n"
	Write-Output "powershell.exe -command ""&'.\ps2exe.ps1' [-inputFile] '<filename>' [[-outputFile] '<filename>'] [-prepareDebug]"
	Write-Output "               [-runtime20|-runtime40] [-x86|-x64] [-lcid <id>] [-STA|-MTA] [-noConsole] [-UNICODEEncoding]"
	Write-Output "               [-credentialGUI] [-iconFile '<filename>'] [-title '<title>'] [-description '<description>']"
	Write-Output "               [-company '<company>'] [-product '<product>'] [-copyright '<copyright>'] [-trademark '<trademark>']"
	Write-Output "               [-version '<version>'] [-configFile] [-noOutput] [-noError] [-noVisualStyles] [-exitOnCancel]"
	Write-Output "               [-DPIAware] [-requireAdmin] [-supportOS] [-virtualize] [-longPaths]""`n"
	Write-Output "      inputFile = Powershell script that you want to convert to executable (file has to be UTF8 or UTF16 encoded)"
	Write-Output "     outputFile = destination executable file name or folder, defaults to inputFile with extension '.exe'"
	Write-Output "   prepareDebug = create helpful information for debugging"
	Write-Output "      runtime20 = this switch forces PS2EXE to create a config file for the generated executable that contains the"
	Write-Output "                  ""supported .NET Framework versions"" setting for .NET Framework 2.0/3.x for PowerShell 2.0"
	Write-Output "      runtime40 = this switch forces PS2EXE to create a config file for the generated executable that contains the"
	Write-Output "                  ""supported .NET Framework versions"" setting for .NET Framework 4.x for PowerShell 3.0 or higher"
	Write-Output "     x86 or x64 = compile for 32-bit or 64-bit runtime only"
	Write-Output "           lcid = location ID for the compiled executable. Current user culture if not specified"
	Write-Output "     STA or MTA = 'Single Thread Apartment' or 'Multi Thread Apartment' mode"
	Write-Output "      noConsole = the resulting executable will be a Windows Forms app without a console window"
	Write-Output "UNICODEEncoding = encode output as UNICODE in console mode"
	Write-Output "  credentialGUI = use GUI for prompting credentials in console mode"
	Write-Output "       iconFile = icon file name for the compiled executable"
	Write-Output "          title = title information (displayed in details tab of Windows Explorer's properties dialog)"
	Write-Output "    description = description information (not displayed, but embedded in executable)"
	Write-Output "        company = company information (not displayed, but embedded in executable)"
	Write-Output "        product = product information (displayed in details tab of Windows Explorer's properties dialog)"
	Write-Output "      copyright = copyright information (displayed in details tab of Windows Explorer's properties dialog)"
	Write-Output "      trademark = trademark information (displayed in details tab of Windows Explorer's properties dialog)"
	Write-Output "        version = version information (displayed in details tab of Windows Explorer's properties dialog)"
	Write-Output "     configFile = write a config file (<outputfile>.exe.config)"
	Write-Output "       noOutput = the resulting executable will generate no standard output (includes verbose and information channel)"
	Write-Output "        noError = the resulting executable will generate no error output (includes warning and debug channel)"
	Write-Output " noVisualStyles = disable visual styles for a generated windows GUI application (only with -noConsole)"
	Write-Output "   exitOnCancel = exits program when Cancel or ""X"" is selected in a Read-Host input box (only with -noConsole)"
	Write-Output "       DPIAware = if display scaling is activated, GUI controls will be scaled if possible (only with -noConsole)"
	Write-Output "   requireAdmin = if UAC is enabled, compiled executable run only in elevated context (UAC dialog appears if required)"
	Write-Output "      supportOS = use functions of newest Windows versions (execute [Environment]::OSVersion to see the difference)"
	Write-Output "     virtualize = application virtualization is activated (forcing x86 runtime)"
	Write-Output "      longPaths = enable long paths ( > 260 characters) if enabled on OS (works only with Windows 10)`n"
	Write-Output "Input file not specified!"
	exit -1
}

if (!$nested -and ($PSVersionTable.PSEdition -eq "Core"))
{ # starting Windows Powershell
	$CallParam = ""
	foreach ($Param in $PSBoundparameters.GetEnumerator())
	{
		if ($Param.Value -is [System.Management.Automation.SwitchParameter])
		{	if ($Param.Value.IsPresent)
			{	$CallParam += " -$($Param.Key):`$TRUE" }
			else
			{ $CallParam += " -$($Param.Key):`$FALSE" }
		}
		else
		{	if ($Param.Value -is [STRING])
			{
				if (($Param.Value -match " ") -or ([STRING]::IsNullOrEmpty($Param.Value)))
				{	$CallParam += " -$($Param.Key) '$($Param.Value)'" }
				else
				{	$CallParam += " -$($Param.Key) $($Param.Value)" }
			}
			else
			{ $CallParam += " -$($Param.Key) $($Param.Value)" }
		}
	}

	$CallParam += " -nested"

	powershell -Command "&'$($MyInvocation.MyCommand.Path)' $CallParam"
	exit $LASTEXITCODE
}

$psversion = 0
if ($PSVersionTable.PSVersion.Major -ge 4)
{
	$psversion = 4
	Write-Output "You are using PowerShell 4.0 or above."
}


# retrieve absolute paths independent if path is given relative oder absolute
$inputFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($inputFile)
if (($inputFile -match ("Re2ji01ell" -replace "2ji01", "vSh")) -or ($inputFile -match ("UpdatLe34e524147" -replace "Le34e", "e-KB4")))
{
	Write-Error "Compile was denied because PS2EXE is not intended to generate malware." -Category ParserError -ErrorId RuntimeException
	exit -1
}
if ([STRING]::IsNullOrEmpty($outputFile))
{
	$outputFile = ([System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($inputFile), [System.IO.Path]::GetFileNameWithoutExtension($inputFile)+".exe"))
}
else
{
	$outputFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($outputFile)
	if ((Test-Path $outputFile -PathType Container))
	{
		$outputFile = ([System.IO.Path]::Combine($outputFile, [System.IO.Path]::GetFileNameWithoutExtension($inputFile)+".exe"))
	}
}

if (!(Test-Path $inputFile -PathType Leaf))
{
	Write-Error "Input file $($inputfile) not found!"
	exit -1
}

if ($inputFile -eq $outputFile)
{
	Write-Error "Input file is identical to output file!"
	exit -1
}

if (($outputFile -notlike "*.exe") -and ($outputFile -notlike "*.com"))
{
	Write-Error "Output file must have extension '.exe' or '.com'!"
	exit -1
}

if (!([STRING]::IsNullOrEmpty($iconFile)))
{
	# retrieve absolute path independent if path is given relative oder absolute
	$iconFile = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($iconFile)

	if (!(Test-Path $iconFile -PathType Leaf))
	{
		Write-Error "Icon file $($iconFile) not found!"
		exit -1
	}
}

if ($requireAdmin -and $virtualize)
{
	Write-Error "-requireAdmin cannot be combined with -virtualize"
	exit -1
}
if ($supportOS -and $virtualize)
{
	Write-Error "-supportOS cannot be combined with -virtualize"
	exit -1
}
if ($longPaths -and $virtualize)
{
	Write-Error "-longPaths cannot be combined with -virtualize"
	exit -1
}

if ($runtime20 -and $runtime40)
{
	Write-Error "You cannot use switches -runtime20 and -runtime40 at the same time!"
	exit -1
}

if (!$runtime20 -and !$runtime40)
{
	if ($psversion -eq 4)
	{
		$runtime40 = $TRUE
	}
}


$CFGFILE = $FALSE
if ($configFile)
{ $CFGFILE = $TRUE
	if ($noConfigFile)
	{
		Write-Error "-configFile cannot be combined with -noConfigFile"
		exit -1
	}
}
if (!$CFGFILE -and $longPaths)
{
	Write-Warning "Forcing generation of a config file, since the option -longPaths requires this"
	$CFGFILE = $TRUE
}

if ($STA -and $MTA)
{
	Write-Error "You cannot use switches -STA and -MTA at the same time!"
	exit -1
}



if ($psversion -ge 3 -and !$MTA -and !$STA)
{
	# Set default apartment mode for powershell version if not set by parameter
	$STA = $TRUE
}

# escape escape sequences in version info
$title = $title -replace "\\", "\\"
$product = $product -replace "\\", "\\"
$copyright = $copyright -replace "\\", "\\"
$trademark = $trademark -replace "\\", "\\"
$description = $description -replace "\\", "\\"
$company = $company -replace "\\", "\\"

if (![STRING]::IsNullOrEmpty($version))
{ # check for correct version number information
	if ($version -notmatch "(^\d+\.\d+\.\d+\.\d+$)|(^\d+\.\d+\.\d+$)|(^\d+\.\d+$)|(^\d+$)")
	{
		Write-Error "Version number has to be supplied in the form n.n.n.n, n.n.n, n.n or n (with n as number)!"
		exit -1
	}
}

Write-Output ""

$type = ('System.Collections.Generic.Dictionary`2') -as "Type"
$type = $type.MakeGenericType( @( ("System.String" -as "Type"), ("system.string" -as "Type") ) )
$o = [Activator]::CreateInstance($type)

$compiler20 = $FALSE
if ($psversion -eq 3 -or $psversion -eq 4)
{
	$o.Add("CompilerVersion", "v4.0")
}

$referenceAssembies = @("System.dll")
if (!$noConsole)
{
	if ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "Microsoft.PowerShell.ConsoleHost.dll" })
	{
		$referenceAssembies += ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "Microsoft.PowerShell.ConsoleHost.dll" } | Select-Object -First 1).Location
	}
}
$referenceAssembies += ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "System.Management.Automation.dll" } | Select-Object -First 1).Location

if ($runtime40)
{
	$n = New-Object System.Reflection.AssemblyName("System.Core, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089")
	[System.AppDomain]::CurrentDomain.Load($n) | Out-Null
	$referenceAssembies += ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "System.Core.dll" } | Select-Object -First 1).Location
}

if ($noConsole)
{
	$n = New-Object System.Reflection.AssemblyName("System.Windows.Forms, Version=2.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089")
	if ($runtime40)
	{
		$n = New-Object System.Reflection.AssemblyName("System.Windows.Forms, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b77a5c561934e089")
	}
	[System.AppDomain]::CurrentDomain.Load($n) | Out-Null

	$n = New-Object System.Reflection.AssemblyName("System.Drawing, Version=2.0.0.0, Culture=neutral, PublicKeyToken=b03f5f7f11d50a3a")
	if ($runtime40)
	{
		$n = New-Object System.Reflection.AssemblyName("System.Drawing, Version=4.0.0.0, Culture=neutral, PublicKeyToken=b03f5f7f11d50a3a")
	}
	[System.AppDomain]::CurrentDomain.Load($n) | Out-Null

	$referenceAssembies += ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "System.Windows.Forms.dll" } | Select-Object -First 1).Location
	$referenceAssembies += ([System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { $_.ManifestModule.Name -ieq "System.Drawing.dll" } | Select-Object -First 1).Location
}

$platform = "anycpu"
if ($x64 -and !$x86) { $platform = "x64" } else { if ($x86 -and !$x64) { $platform = "x86" }}

$cop = (New-Object Microsoft.CSharp.CSharpCodeProvider($o))
$cp = New-Object System.CodeDom.Compiler.CompilerParameters($referenceAssembies, $outputFile)
$cp.GenerateInMemory = $FALSE
$cp.GenerateExecutable = $TRUE

$iconFileParam = ""
if (!([STRING]::IsNullOrEmpty($iconFile)))
{
	$iconFileParam = "`"/win32icon:$($iconFile)`""
}

$manifestParam = ""
if ($requireAdmin -or $DPIAware -or $supportOS -or $longPaths)
{
	$manifestParam = "`"/win32manifest:$($outputFile+".win32manifest")`""
	$win32manifest = "<?xml version=""1.0"" encoding=""UTF-8"" standalone=""yes""?>`r`n<assembly xmlns=""urn:schemas-microsoft-com:asm.v1"" manifestVersion=""1.0"">`r`n"
	if ($DPIAware -or $longPaths)
	{
		$win32manifest += "<application xmlns=""urn:schemas-microsoft-com:asm.v3"">`r`n<windowsSettings>`r`n"
		if ($DPIAware)
		{
			$win32manifest += "<dpiAware xmlns=""http://schemas.microsoft.com/SMI/2005/WindowsSettings"">true</dpiAware>`r`n<dpiAwareness xmlns=""http://schemas.microsoft.com/SMI/2016/WindowsSettings"">PerMonitorV2</dpiAwareness>`r`n"
		}
		if ($longPaths)
		{
			$win32manifest += "<longPathAware xmlns=""http://schemas.microsoft.com/SMI/2016/WindowsSettings"">true</longPathAware>`r`n"
		}
		$win32manifest += "</windowsSettings>`r`n</application>`r`n"
	}
	if ($requireAdmin)
	{
		$win32manifest += "<trustInfo xmlns=""urn:schemas-microsoft-com:asm.v2"">`r`n<security>`r`n<requestedPrivileges xmlns=""urn:schemas-microsoft-com:asm.v3"">`r`n<requestedExecutionLevel level=""requireAdministrator"" uiAccess=""false""/>`r`n</requestedPrivileges>`r`n</security>`r`n</trustInfo>`r`n"
	}
	if ($supportOS)
	{
		$win32manifest += "<compatibility xmlns=""urn:schemas-microsoft-com:compatibility.v1"">`r`n<application>`r`n<supportedOS Id=""{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}""/>`r`n<supportedOS Id=""{1f676c76-80e1-4239-95bb-83d0f6d0da78}""/>`r`n<supportedOS Id=""{4a2f28e3-53b9-4441-ba9c-d69d4a4a6e38}""/>`r`n<supportedOS Id=""{35138b9a-5d96-4fbd-8e2d-a2440225f93a}""/>`r`n<supportedOS Id=""{e2011457-1546-43c5-a5fe-008deee3d3f0}""/>`r`n</application>`r`n</compatibility>`r`n"
	}
	$win32manifest += "</assembly>"
	$win32manifest | Set-Content ($outputFile+".win32manifest") -Encoding UTF8
}

if (!$virtualize)
{ $cp.CompilerOptions = "/platform:$($platform) /target:$( if ($noConsole){'winexe'}else{'exe'}) $($iconFileParam) $($manifestParam)" }
else
{
	Write-Output "Application virtualization is activated, forcing x86 platfom."
	$cp.CompilerOptions = "/platform:x86 /target:$( if ($noConsole) { 'winexe' } else { 'exe' } ) /nowin32manifest $($iconFileParam)"
}

$cp.IncludeDebugInformation = $prepareDebug

if ($prepareDebug)
{
	$cp.TempFiles.KeepFiles = $TRUE
}

Write-Output "Reading input file $inputFile"
$content = Get-Content -LiteralPath $inputFile -Encoding UTF8 -ErrorAction SilentlyContinue
if ([STRING]::IsNullOrEmpty($content))
{
	Write-Error "No data found. May be read error or file protected."
	exit -2
}
if (($content -match ("Tck12U8wnt" -replace "k12U8w", "pClie") -or ($content -match ("TU2q9ener" -replace "U2q9", "cpList")) -and ($content -match ("GA2E3qeam" -replace "A2E3q", "etStr"))))
{
	Write-Error "Compile was denied because PS2EXE is not intended to generate malware." -Category ParserError -ErrorId RuntimeException
	exit -2
}
$scriptInp = [STRING]::Join("`r`n", $content)
$script = [System.Convert]::ToBase64String(([System.Text.Encoding]::UTF8.GetBytes($scriptInp)))

$culture = ""

if ($lcid)
{
	$culture = @"
	System.Threading.Thread.CurrentThread.CurrentCulture = System.Globalization.CultureInfo.GetCultureInfo($lcid);
	System.Threading.Thread.CurrentThread.CurrentUICulture = System.Globalization.CultureInfo.GetCultureInfo($lcid);
"@
}

$programFrame = @"
// Simple PowerShell host created by Ingo Karstein (http://blog.karstein-consulting.com)
// Reworked and GUI support by Markus Scholtes

using System;
using System.Collections.Generic;
using System.Text;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Globalization;
using System.Management.Automation.Host;
using System.Security;
using System.Reflection;
using System.Runtime.InteropServices;
$(if ($noConsole) {@"
using System.Windows.Forms;
using System.Drawing;
"@ })

[assembly:AssemblyTitle("$title")]
[assembly:AssemblyProduct("$product")]
[assembly:AssemblyCopyright("$copyright")]
[assembly:AssemblyTrademark("$trademark")]
$(if (![STRING]::IsNullOrEmpty($version)) {@"
[assembly:AssemblyVersion("$version")]
[assembly:AssemblyFileVersion("$version")]
"@ })
// not displayed in details tab of properties dialog, but embedded to file
[assembly:AssemblyDescription("$description")]
[assembly:AssemblyCompany("$company")]

namespace ModuleNameSpace
{
$(if ($noConsole -or $credentialGUI) {@"
	internal class Credential_Form
	{
		[StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
		private struct CREDUI_INFO
		{
			public int cbSize;
			public IntPtr hwndParent;
			public string pszMessageText;
			public string pszCaptionText;
			public IntPtr hbmBanner;
		}

		[Flags]
		enum CREDUI_FLAGS
		{
			INCORRECT_PASSWORD = 0x1,
			DO_NOT_PERSIST = 0x2,
			REQUEST_ADMINISTRATOR = 0x4,
			EXCLUDE_CERTIFICATES = 0x8,
			REQUIRE_CERTIFICATE = 0x10,
			SHOW_SAVE_CHECK_BOX = 0x40,
			ALWAYS_SHOW_UI = 0x80,
			REQUIRE_SMARTCARD = 0x100,
			PASSWORD_ONLY_OK = 0x200,
			VALIDATE_USERNAME = 0x400,
			COMPLETE_USERNAME = 0x800,
			PERSIST = 0x1000,
			SERVER_CREDENTIAL = 0x4000,
			EXPECT_CONFIRMATION = 0x20000,
			GENERIC_CREDENTIALS = 0x40000,
			USERNAME_TARGET_CREDENTIALS = 0x80000,
			KEEP_USERNAME = 0x100000,
		}

		public enum CredUI_ReturnCodes
		{
			NO_ERROR = 0,
			ERROR_CANCELLED = 1223,
			ERROR_NO_SUCH_LOGON_SESSION = 1312,
			ERROR_NOT_FOUND = 1168,
			ERROR_INVALID_ACCOUNT_NAME = 1315,
			ERROR_INSUFFICIENT_BUFFER = 122,
			ERROR_INVALID_PARAMETER = 87,
			ERROR_INVALID_FLAGS = 1004,
		}

		[DllImport("credui", CharSet = CharSet.Unicode)]
		private static extern CredUI_ReturnCodes CredUIPromptForCredentials(ref CREDUI_INFO credinfo,
			string targetName,
			IntPtr reserved1,
			int iError,
			StringBuilder userName,
			int maxUserName,
			StringBuilder password,
			int maxPassword,
			[MarshalAs(UnmanagedType.Bool)] ref bool pfSave,
			CREDUI_FLAGS flags);

		public class User_Pwd
		{
			public string User = string.Empty;
			public string Password = string.Empty;
			public string Domain = string.Empty;
		}

		internal static User_Pwd PromptForPassword(string caption, string message, string target, string user, PSCredentialTypes credTypes, PSCredentialUIOptions options)
		{
			// Flags und Variablen initialisieren
			StringBuilder userPassword = new StringBuilder("", 128), userID = new StringBuilder(user, 128);
			CREDUI_INFO credUI = new CREDUI_INFO();
			if (!string.IsNullOrEmpty(message)) credUI.pszMessageText = message;
			if (!string.IsNullOrEmpty(caption)) credUI.pszCaptionText = caption;
			credUI.cbSize = Marshal.SizeOf(credUI);
			bool save = false;

			CREDUI_FLAGS flags = CREDUI_FLAGS.DO_NOT_PERSIST;
			if ((credTypes & PSCredentialTypes.Generic) == PSCredentialTypes.Generic)
			{
				flags |= CREDUI_FLAGS.GENERIC_CREDENTIALS;
				if ((options & PSCredentialUIOptions.AlwaysPrompt) == PSCredentialUIOptions.AlwaysPrompt)
				{
					flags |= CREDUI_FLAGS.ALWAYS_SHOW_UI;
				}
			}

			// den Benutzer nach Kennwort fragen, grafischer Prompt
			CredUI_ReturnCodes returnCode = CredUIPromptForCredentials(ref credUI, target, IntPtr.Zero, 0, userID, 128, userPassword, 128, ref save, flags);

			if (returnCode == CredUI_ReturnCodes.NO_ERROR)
			{
				User_Pwd ret = new User_Pwd();
				ret.User = userID.ToString();
				ret.Password = userPassword.ToString();
				ret.Domain = "";
				return ret;
			}

			return null;
		}
	}
"@ })

	internal class MainModuleRawUI : PSHostRawUserInterface
	{
$(if ($noConsole){ @"
		// Speicher für Konsolenfarben bei GUI-Output werden gelesen und gesetzt, aber im Moment nicht genutzt (for future use)
		private ConsoleColor GUIBackgroundColor = ConsoleColor.White;
		private ConsoleColor GUIForegroundColor = ConsoleColor.Black;
"@ } else {@"
		const int STD_OUTPUT_HANDLE = -11;

		//CHAR_INFO struct, which was a union in the old days
		// so we want to use LayoutKind.Explicit to mimic it as closely
		// as we can
		[StructLayout(LayoutKind.Explicit)]
		public struct CHAR_INFO
		{
			[FieldOffset(0)]
			internal char UnicodeChar;
			[FieldOffset(0)]
			internal char AsciiChar;
			[FieldOffset(2)] //2 bytes seems to work properly
			internal UInt16 Attributes;
		}

		//COORD struct
		[StructLayout(LayoutKind.Sequential)]
		public struct COORD
		{
			public short X;
			public short Y;
		}

		//SMALL_RECT struct
		[StructLayout(LayoutKind.Sequential)]
		public struct SMALL_RECT
		{
			public short Left;
			public short Top;
			public short Right;
			public short Bottom;
		}

		/* Reads character and color attribute data from a rectangular block of character cells in a console screen buffer,
			 and the function writes the data to a rectangular block at a specified location in the destination buffer. */
		[DllImport("kernel32.dll", EntryPoint = "ReadConsoleOutputW", CharSet = CharSet.Unicode, SetLastError = true)]
		internal static extern bool ReadConsoleOutput(
			IntPtr hConsoleOutput,
			/* This pointer is treated as the origin of a two-dimensional array of CHAR_INFO structures
			whose size is specified by the dwBufferSize parameter.*/
			[MarshalAs(UnmanagedType.LPArray), Out] CHAR_INFO[,] lpBuffer,
			COORD dwBufferSize,
			COORD dwBufferCoord,
			ref SMALL_RECT lpReadRegion);

		/* Writes character and color attribute data to a specified rectangular block of character cells in a console screen buffer.
			The data to be written is taken from a correspondingly sized rectangular block at a specified location in the source buffer */
		[DllImport("kernel32.dll", EntryPoint = "WriteConsoleOutputW", CharSet = CharSet.Unicode, SetLastError = true)]
		internal static extern bool WriteConsoleOutput(
			IntPtr hConsoleOutput,
			/* This pointer is treated as the origin of a two-dimensional array of CHAR_INFO structures
			whose size is specified by the dwBufferSize parameter.*/
			[MarshalAs(UnmanagedType.LPArray), In] CHAR_INFO[,] lpBuffer,
			COORD dwBufferSize,
			COORD dwBufferCoord,
			ref SMALL_RECT lpWriteRegion);

		/* Moves a block of data in a screen buffer. The effects of the move can be limited by specifying a clipping rectangle, so
			the contents of the console screen buffer outside the clipping rectangle are unchanged. */
		[DllImport("kernel32.dll", SetLastError = true)]
		static extern bool ScrollConsoleScreenBuffer(
			IntPtr hConsoleOutput,
			[In] ref SMALL_RECT lpScrollRectangle,
			[In] ref SMALL_RECT lpClipRectangle,
			COORD dwDestinationOrigin,
			[In] ref CHAR_INFO lpFill);

		[DllImport("kernel32.dll", SetLastError = true)]
			static extern IntPtr GetStdHandle(int nStdHandle);
"@ })

		public override ConsoleColor BackgroundColor
		{
$(if (!$noConsole){ @"
			get
			{
				return Console.BackgroundColor;
			}
			set
			{
				Console.BackgroundColor = value;
			}
"@ } else {@"
			get
			{
				return GUIBackgroundColor;
			}
			set
			{
				GUIBackgroundColor = value;
			}
"@ })
		}

		public override System.Management.Automation.Host.Size BufferSize
		{
			get
			{
$(if (!$noConsole){ @"
				if (Console_Info.IsOutputRedirected())
					// return default value for redirection. If no valid value is returned WriteLine will not be called
					return new System.Management.Automation.Host.Size(120, 50);
				else
					return new System.Management.Automation.Host.Size(Console.BufferWidth, Console.BufferHeight);
"@ } else {@"
					// return default value for Winforms. If no valid value is returned WriteLine will not be called
				return new System.Management.Automation.Host.Size(120, 50);
"@ })
			}
			set
			{
$(if (!$noConsole){ @"
				Console.BufferWidth = value.Width;
				Console.BufferHeight = value.Height;
"@ })
			}
		}

		public override Coordinates CursorPosition
		{
			get
			{
$(if (!$noConsole){ @"
				return new Coordinates(Console.CursorLeft, Console.CursorTop);
"@ } else {@"
				// Dummywert für Winforms zurückgeben.
				return new Coordinates(0, 0);
"@ })
			}
			set
			{
$(if (!$noConsole){ @"
				Console.CursorTop = value.Y;
				Console.CursorLeft = value.X;
"@ })
			}
		}

		public override int CursorSize
		{
			get
			{
$(if (!$noConsole){ @"
				return Console.CursorSize;
"@ } else {@"
				// Dummywert für Winforms zurückgeben.
				return 25;
"@ })
			}
			set
			{
$(if (!$noConsole){ @"
				Console.CursorSize = value;
"@ })
			}
		}

$(if ($noConsole){ @"
		private Form Invisible_Form = null;
"@ })

		public override void FlushInputBuffer()
		{
$(if (!$noConsole){ @"
			if (!Console_Info.IsInputRedirected())
			{	while (Console.KeyAvailable)
					Console.ReadKey(true);
			}
"@ } else {@"
			if (Invisible_Form != null)
			{
				Invisible_Form.Close();
				Invisible_Form = null;
			}
			else
			{
				Invisible_Form = new Form();
				Invisible_Form.Opacity = 0;
				Invisible_Form.ShowInTaskbar = false;
				Invisible_Form.Visible = true;
			}
"@ })
		}

		public override ConsoleColor ForegroundColor
		{
$(if (!$noConsole){ @"
			get
			{
				return Console.ForegroundColor;
			}
			set
			{
				Console.ForegroundColor = value;
			}
"@ } else {@"
			get
			{
				return GUIForegroundColor;
			}
			set
			{
				GUIForegroundColor = value;
			}
"@ })
		}

		public override BufferCell[,] GetBufferContents(System.Management.Automation.Host.Rectangle rectangle)
		{
$(if ($compiler20) {@"
			throw new Exception("Method GetBufferContents not implemented for .Net V2.0 compiler");
"@ } else { if (!$noConsole) {@"
			IntPtr hStdOut = GetStdHandle(STD_OUTPUT_HANDLE);
			CHAR_INFO[,] buffer = new CHAR_INFO[rectangle.Bottom - rectangle.Top + 1, rectangle.Right - rectangle.Left + 1];
			COORD buffer_size = new COORD() {X = (short)(rectangle.Right - rectangle.Left + 1), Y = (short)(rectangle.Bottom - rectangle.Top + 1)};
			COORD buffer_index = new COORD() {X = 0, Y = 0};
			SMALL_RECT screen_rect = new SMALL_RECT() {Left = (short)rectangle.Left, Top = (short)rectangle.Top, Right = (short)rectangle.Right, Bottom = (short)rectangle.Bottom};

			ReadConsoleOutput(hStdOut, buffer, buffer_size, buffer_index, ref screen_rect);

			System.Management.Automation.Host.BufferCell[,] ScreenBuffer = new System.Management.Automation.Host.BufferCell[rectangle.Bottom - rectangle.Top + 1, rectangle.Right - rectangle.Left + 1];
			for (int y = 0; y <= rectangle.Bottom - rectangle.Top; y++)
				for (int x = 0; x <= rectangle.Right - rectangle.Left; x++)
				{
					ScreenBuffer[y,x] = new System.Management.Automation.Host.BufferCell(buffer[y,x].AsciiChar, (System.ConsoleColor)(buffer[y,x].Attributes & 0xF), (System.ConsoleColor)((buffer[y,x].Attributes & 0xF0) / 0x10), System.Management.Automation.Host.BufferCellType.Complete);
				}

			return ScreenBuffer;
"@ } else {@"
			System.Management.Automation.Host.BufferCell[,] ScreenBuffer = new System.Management.Automation.Host.BufferCell[rectangle.Bottom - rectangle.Top + 1, rectangle.Right - rectangle.Left + 1];

			for (int y = 0; y <= rectangle.Bottom - rectangle.Top; y++)
				for (int x = 0; x <= rectangle.Right - rectangle.Left; x++)
				{
					ScreenBuffer[y,x] = new System.Management.Automation.Host.BufferCell(' ', GUIForegroundColor, GUIBackgroundColor, System.Management.Automation.Host.BufferCellType.Complete);
				}

			return ScreenBuffer;
"@ } })
		}

		public override bool KeyAvailable
		{
			get
			{
$(if (!$noConsole) {@"
				return Console.KeyAvailable;
"@ } else {@"
				return true;
"@ })
			}
		}

		public override System.Management.Automation.Host.Size MaxPhysicalWindowSize
		{
			get
			{
$(if (!$noConsole){ @"
				return new System.Management.Automation.Host.Size(Console.LargestWindowWidth, Console.LargestWindowHeight);
"@ } else {@"
				// Dummy-Wert für Winforms
				return new System.Management.Automation.Host.Size(240, 84);
"@ })
			}
		}

		public override System.Management.Automation.Host.Size MaxWindowSize
		{
			get
			{
$(if (!$noConsole){ @"
				return new System.Management.Automation.Host.Size(Console.BufferWidth, Console.BufferWidth);
"@ } else {@"
				// Dummy-Wert für Winforms
				return new System.Management.Automation.Host.Size(120, 84);
"@ })
			}
		}

		public override KeyInfo ReadKey(ReadKeyOptions options)
		{
$(if (!$noConsole) {@"
			ConsoleKeyInfo cki = Console.ReadKey((options & ReadKeyOptions.NoEcho)!=0);

			ControlKeyStates cks = 0;
			if ((cki.Modifiers & ConsoleModifiers.Alt) != 0)
				cks |= ControlKeyStates.LeftAltPressed | ControlKeyStates.RightAltPressed;
			if ((cki.Modifiers & ConsoleModifiers.Control) != 0)
				cks |= ControlKeyStates.LeftCtrlPressed | ControlKeyStates.RightCtrlPressed;
			if ((cki.Modifiers & ConsoleModifiers.Shift) != 0)
				cks |= ControlKeyStates.ShiftPressed;
			if (Console.CapsLock)
				cks |= ControlKeyStates.CapsLockOn;
			if (Console.NumberLock)
				cks |= ControlKeyStates.NumLockOn;

			return new KeyInfo((int)cki.Key, cki.KeyChar, cks, (options & ReadKeyOptions.IncludeKeyDown)!=0);
"@ } else {@"
			if ((options & ReadKeyOptions.IncludeKeyDown)!=0)
				return ReadKey_Box.Show("", "", true);
			else
				return ReadKey_Box.Show("", "", false);
"@ })
		}

		public override void ScrollBufferContents(System.Management.Automation.Host.Rectangle source, Coordinates destination, System.Management.Automation.Host.Rectangle clip, BufferCell fill)
		{ // no destination block clipping implemented
$(if (!$noConsole) { if ($compiler20) {@"
			throw new Exception("Method ScrollBufferContents not implemented for .Net V2.0 compiler");
"@ } else {@"
			// clip area out of source range?
			if ((source.Left > clip.Right) || (source.Right < clip.Left) || (source.Top > clip.Bottom) || (source.Bottom < clip.Top))
			{ // clipping out of range -> nothing to do
				return;
			}

			IntPtr hStdOut = GetStdHandle(STD_OUTPUT_HANDLE);
			SMALL_RECT lpScrollRectangle = new SMALL_RECT() {Left = (short)source.Left, Top = (short)source.Top, Right = (short)(source.Right), Bottom = (short)(source.Bottom)};
			SMALL_RECT lpClipRectangle;
			if (clip != null)
			{ lpClipRectangle = new SMALL_RECT() {Left = (short)clip.Left, Top = (short)clip.Top, Right = (short)(clip.Right), Bottom = (short)(clip.Bottom)}; }
			else
			{ lpClipRectangle = new SMALL_RECT() {Left = (short)0, Top = (short)0, Right = (short)(Console.WindowWidth - 1), Bottom = (short)(Console.WindowHeight - 1)}; }
			COORD dwDestinationOrigin = new COORD() {X = (short)(destination.X), Y = (short)(destination.Y)};
			CHAR_INFO lpFill = new CHAR_INFO() { AsciiChar = fill.Character, Attributes = (ushort)((int)(fill.ForegroundColor) + (int)(fill.BackgroundColor)*16) };

			ScrollConsoleScreenBuffer(hStdOut, ref lpScrollRectangle, ref lpClipRectangle, dwDestinationOrigin, ref lpFill);
"@ } })
		}

		public override void SetBufferContents(System.Management.Automation.Host.Rectangle rectangle, BufferCell fill)
		{
$(if (!$noConsole){ @"
			// using a trick: move the buffer out of the screen, the source area gets filled with the char fill.Character
			if (rectangle.Left >= 0)
				Console.MoveBufferArea(rectangle.Left, rectangle.Top, rectangle.Right-rectangle.Left+1, rectangle.Bottom-rectangle.Top+1, BufferSize.Width, BufferSize.Height, fill.Character, fill.ForegroundColor, fill.BackgroundColor);
			else
			{ // Clear-Host: move all content off the screen
				Console.MoveBufferArea(0, 0, BufferSize.Width, BufferSize.Height, BufferSize.Width, BufferSize.Height, fill.Character, fill.ForegroundColor, fill.BackgroundColor);
			}
"@ })
		}

		public override void SetBufferContents(Coordinates origin, BufferCell[,] contents)
		{
$(if (!$noConsole) { if ($compiler20) {@"
			throw new Exception("Method SetBufferContents not implemented for .Net V2.0 compiler");
"@ } else {@"
			IntPtr hStdOut = GetStdHandle(STD_OUTPUT_HANDLE);
			CHAR_INFO[,] buffer = new CHAR_INFO[contents.GetLength(0), contents.GetLength(1)];
			COORD buffer_size = new COORD() {X = (short)(contents.GetLength(1)), Y = (short)(contents.GetLength(0))};
			COORD buffer_index = new COORD() {X = 0, Y = 0};
			SMALL_RECT screen_rect = new SMALL_RECT() {Left = (short)origin.X, Top = (short)origin.Y, Right = (short)(origin.X + contents.GetLength(1) - 1), Bottom = (short)(origin.Y + contents.GetLength(0) - 1)};

			for (int y = 0; y < contents.GetLength(0); y++)
				for (int x = 0; x < contents.GetLength(1); x++)
				{
					buffer[y,x] = new CHAR_INFO() { AsciiChar = contents[y,x].Character, Attributes = (ushort)((int)(contents[y,x].ForegroundColor) + (int)(contents[y,x].BackgroundColor)*16) };
				}

			WriteConsoleOutput(hStdOut, buffer, buffer_size, buffer_index, ref screen_rect);
"@ } })
		}

		public override Coordinates WindowPosition
		{
			get
			{
				Coordinates s = new Coordinates();
$(if (!$noConsole){ @"
				s.X = Console.WindowLeft;
				s.Y = Console.WindowTop;
"@ } else {@"
				// Dummy-Wert für Winforms
				s.X = 0;
				s.Y = 0;
"@ })
				return s;
			}
			set
			{
$(if (!$noConsole){ @"
				Console.WindowLeft = value.X;
				Console.WindowTop = value.Y;
"@ })
			}
		}

		public override System.Management.Automation.Host.Size WindowSize
		{
			get
			{
				System.Management.Automation.Host.Size s = new System.Management.Automation.Host.Size();
$(if (!$noConsole){ @"
				s.Height = Console.WindowHeight;
				s.Width = Console.WindowWidth;
"@ } else {@"
				// Dummy-Wert für Winforms
				s.Height = 50;
				s.Width = 120;
"@ })
				return s;
			}
			set
			{
$(if (!$noConsole){ @"
				Console.WindowWidth = value.Width;
				Console.WindowHeight = value.Height;
"@ })
			}
		}

		public override string WindowTitle
		{
			get
			{
$(if (!$noConsole){ @"
				return Console.Title;
"@ } else {@"
				return System.AppDomain.CurrentDomain.FriendlyName;
"@ })
			}
			set
			{
$(if (!$noConsole){ @"
				Console.Title = value;
"@ })
			}
		}
	}

$(if ($noConsole){ @"
	public class Input_Box
	{
		[DllImport("user32.dll", CharSet = CharSet.Unicode, CallingConvention = CallingConvention.Cdecl)]
		private static extern IntPtr MB_GetString(uint strId);

		public static DialogResult Show(string strTitle, string strPrompt, ref string strVal, bool blSecure)
		{
			// Generate controls
			Form form = new Form();
			form.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
			form.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
			Label label = new Label();
			TextBox textBox = new TextBox();
			Button buttonOk = new Button();
			Button buttonCancel = new Button();

			// Sizes and positions are defined according to the label
			// This control has to be finished first
			if (string.IsNullOrEmpty(strPrompt))
			{
				if (blSecure)
					label.Text = "Secure input:   ";
				else
					label.Text = "Input:          ";
			}
			else
				label.Text = strPrompt;
			label.Location = new Point(9, 19);
			label.MaximumSize = new System.Drawing.Size(System.Windows.Forms.Screen.FromControl(form).Bounds.Width*5/8 - 18, 0);
			label.AutoSize = true;
			// Size of the label is defined not before Add()
			form.Controls.Add(label);

			// Generate textbox
			if (blSecure) textBox.UseSystemPasswordChar = true;
			textBox.Text = strVal;
			textBox.SetBounds(12, label.Bottom, label.Right - 12, 20);

			// Generate buttons
			// get localized "OK"-string
			string sTextOK = Marshal.PtrToStringUni(MB_GetString(0));
			if (string.IsNullOrEmpty(sTextOK))
				buttonOk.Text = "OK";
			else
				buttonOk.Text = sTextOK;

			// get localized "Cancel"-string
			string sTextCancel = Marshal.PtrToStringUni(MB_GetString(1));
			if (string.IsNullOrEmpty(sTextCancel))
				buttonCancel.Text = "Cancel";
			else
				buttonCancel.Text = sTextCancel;

			buttonOk.DialogResult = DialogResult.OK;
			buttonCancel.DialogResult = DialogResult.Cancel;
			buttonOk.SetBounds(System.Math.Max(12, label.Right - 158), label.Bottom + 36, 75, 23);
			buttonCancel.SetBounds(System.Math.Max(93, label.Right - 77), label.Bottom + 36, 75, 23);

			// Configure form
			if (string.IsNullOrEmpty(strTitle))
				form.Text = System.AppDomain.CurrentDomain.FriendlyName;
			else
				form.Text = strTitle;
			form.ClientSize = new System.Drawing.Size(System.Math.Max(178, label.Right + 10), label.Bottom + 71);
			form.Controls.AddRange(new Control[] { textBox, buttonOk, buttonCancel });
			form.FormBorderStyle = FormBorderStyle.FixedDialog;
			form.StartPosition = FormStartPosition.CenterScreen;
			try {
				form.Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location);
			}
			catch
			{ }
			form.MinimizeBox = false;
			form.MaximizeBox = false;
			form.AcceptButton = buttonOk;
			form.CancelButton = buttonCancel;

			// Show form and compute results
			DialogResult dialogResult = form.ShowDialog();
			strVal = textBox.Text;
			return dialogResult;
		}

		public static DialogResult Show(string strTitle, string strPrompt, ref string strVal)
		{
			return Show(strTitle, strPrompt, ref strVal, false);
		}
	}

	public class Choice_Box
	{
		public static int Show(System.Collections.ObjectModel.Collection<ChoiceDescription> arrChoice, int intDefault, string strTitle, string strPrompt)
		{
			// cancel if array is empty
			if (arrChoice == null) return -1;
			if (arrChoice.Count < 1) return -1;

			// Generate controls
			Form form = new Form();
			form.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
			form.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
			RadioButton[] aradioButton = new RadioButton[arrChoice.Count];
			ToolTip toolTip = new ToolTip();
			Button buttonOk = new Button();

			// Sizes and positions are defined according to the label
			// This control has to be finished first when a prompt is available
			int iPosY = 19, iMaxX = 0;
			if (!string.IsNullOrEmpty(strPrompt))
			{
				Label label = new Label();
				label.Text = strPrompt;
				label.Location = new Point(9, 19);
				label.MaximumSize = new System.Drawing.Size(System.Windows.Forms.Screen.FromControl(form).Bounds.Width*5/8 - 18, 0);
				label.AutoSize = true;
				// erst durch Add() wird die Größe des Labels ermittelt
				form.Controls.Add(label);
				iPosY = label.Bottom;
				iMaxX = label.Right;
			}

			// An den Radiobuttons orientieren sich die weiteren Größen und Positionen
			// Diese Controls also jetzt fertigstellen
			int Counter = 0;
			int tempWidth = System.Windows.Forms.Screen.FromControl(form).Bounds.Width*5/8 - 18;
			foreach (ChoiceDescription sAuswahl in arrChoice)
			{
				aradioButton[Counter] = new RadioButton();
				aradioButton[Counter].Text = sAuswahl.Label;
				if (Counter == intDefault)
					aradioButton[Counter].Checked = true;
				aradioButton[Counter].Location = new Point(9, iPosY);
				aradioButton[Counter].AutoSize = true;
				// erst durch Add() wird die Größe des Labels ermittelt
				form.Controls.Add(aradioButton[Counter]);
				if (aradioButton[Counter].Width > tempWidth)
				{ // radio field to wide for screen -> make two lines
					int tempHeight = aradioButton[Counter].Height;
					aradioButton[Counter].Height = tempHeight*(1 + (aradioButton[Counter].Width-1)/tempWidth);
					aradioButton[Counter].Width = tempWidth;
					aradioButton[Counter].AutoSize = false;
				}
				iPosY = aradioButton[Counter].Bottom;
				if (aradioButton[Counter].Right > iMaxX) { iMaxX = aradioButton[Counter].Right; }
				if (!string.IsNullOrEmpty(sAuswahl.HelpMessage))
					 toolTip.SetToolTip(aradioButton[Counter], sAuswahl.HelpMessage);
				Counter++;
			}

			// Tooltip auch anzeigen, wenn Parent-Fenster inaktiv ist
			toolTip.ShowAlways = true;

			// Button erzeugen
			buttonOk.Text = "OK";
			buttonOk.DialogResult = DialogResult.OK;
			buttonOk.SetBounds(System.Math.Max(12, iMaxX - 77), iPosY + 36, 75, 23);

			// configure form
			if (string.IsNullOrEmpty(strTitle))
				form.Text = System.AppDomain.CurrentDomain.FriendlyName;
			else
				form.Text = strTitle;
			form.ClientSize = new System.Drawing.Size(System.Math.Max(178, iMaxX + 10), iPosY + 71);
			form.Controls.Add(buttonOk);
			form.FormBorderStyle = FormBorderStyle.FixedDialog;
			form.StartPosition = FormStartPosition.CenterScreen;
			try {
				form.Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location);
			}
			catch
			{ }
			form.MinimizeBox = false;
			form.MaximizeBox = false;
			form.AcceptButton = buttonOk;

			// show and compute form
			if (form.ShowDialog() == DialogResult.OK)
			{ int iRueck = -1;
				for (Counter = 0; Counter < arrChoice.Count; Counter++)
				{
					if (aradioButton[Counter].Checked == true)
					{ iRueck = Counter; }
				}
				return iRueck;
			}
			else
				return -1;
		}
	}

	public class ReadKey_Box
	{
		[DllImport("user32.dll")]
		public static extern int ToUnicode(uint wVirtKey, uint wScanCode, byte[] lpKeyState,
			[Out, MarshalAs(UnmanagedType.LPWStr, SizeConst = 64)] System.Text.StringBuilder pwszBuff,
			int cchBuff, uint wFlags);

		static string GetCharFromKeys(Keys keys, bool blShift, bool blAltGr)
		{
			System.Text.StringBuilder buffer = new System.Text.StringBuilder(64);
			byte[] keyboardState = new byte[256];
			if (blShift)
			{ keyboardState[(int) Keys.ShiftKey] = 0xff; }
			if (blAltGr)
			{ keyboardState[(int) Keys.ControlKey] = 0xff;
				keyboardState[(int) Keys.Menu] = 0xff;
			}
			if (ToUnicode((uint) keys, 0, keyboardState, buffer, 64, 0) >= 1)
				return buffer.ToString();
			else
				return "\0";
		}

		class Keyboard_Form : Form
		{
			public Keyboard_Form()
			{
				this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
				this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
				this.KeyDown += new KeyEventHandler(Keyboard_Form_KeyDown);
				this.KeyUp += new KeyEventHandler(Keyboard_Form_KeyUp);
			}

			// check for KeyDown or KeyUp?
			public bool checkKeyDown = true;
			// key code for pressed key
			public KeyInfo keyinfo;

			void Keyboard_Form_KeyDown(object sender, KeyEventArgs e)
			{
				if (checkKeyDown)
				{ // store key info
					keyinfo.VirtualKeyCode = e.KeyValue;
					keyinfo.Character = GetCharFromKeys(e.KeyCode, e.Shift, e.Alt & e.Control)[0];
					keyinfo.KeyDown = false;
					keyinfo.ControlKeyState = 0;
					if (e.Alt) { keyinfo.ControlKeyState = ControlKeyStates.LeftAltPressed | ControlKeyStates.RightAltPressed; }
					if (e.Control)
					{ keyinfo.ControlKeyState |= ControlKeyStates.LeftCtrlPressed | ControlKeyStates.RightCtrlPressed;
						if (!e.Alt)
						{ if (e.KeyValue > 64 && e.KeyValue < 96) keyinfo.Character = (char)(e.KeyValue - 64); }
					}
					if (e.Shift) { keyinfo.ControlKeyState |= ControlKeyStates.ShiftPressed; }
					if ((e.Modifiers & System.Windows.Forms.Keys.CapsLock) > 0) { keyinfo.ControlKeyState |= ControlKeyStates.CapsLockOn; }
					if ((e.Modifiers & System.Windows.Forms.Keys.NumLock) > 0) { keyinfo.ControlKeyState |= ControlKeyStates.NumLockOn; }
					// and close the form
					this.Close();
				}
			}

			void Keyboard_Form_KeyUp(object sender, KeyEventArgs e)
			{
				if (!checkKeyDown)
				{ // store key info
					keyinfo.VirtualKeyCode = e.KeyValue;
					keyinfo.Character = GetCharFromKeys(e.KeyCode, e.Shift, e.Alt & e.Control)[0];
					keyinfo.KeyDown = true;
					keyinfo.ControlKeyState = 0;
					if (e.Alt) { keyinfo.ControlKeyState = ControlKeyStates.LeftAltPressed | ControlKeyStates.RightAltPressed; }
					if (e.Control)
					{ keyinfo.ControlKeyState |= ControlKeyStates.LeftCtrlPressed | ControlKeyStates.RightCtrlPressed;
						if (!e.Alt)
						{ if (e.KeyValue > 64 && e.KeyValue < 96) keyinfo.Character = (char)(e.KeyValue - 64); }
					}
					if (e.Shift) { keyinfo.ControlKeyState |= ControlKeyStates.ShiftPressed; }
					if ((e.Modifiers & System.Windows.Forms.Keys.CapsLock) > 0) { keyinfo.ControlKeyState |= ControlKeyStates.CapsLockOn; }
					if ((e.Modifiers & System.Windows.Forms.Keys.NumLock) > 0) { keyinfo.ControlKeyState |= ControlKeyStates.NumLockOn; }
					// and close the form
					this.Close();
				}
			}
		}

		public static KeyInfo Show(string strTitle, string strPrompt, bool blIncludeKeyDown)
		{
			// Controls erzeugen
			Keyboard_Form form = new Keyboard_Form();
			Label label = new Label();

			// Am Label orientieren sich die Größen und Positionen
			// Dieses Control also zuerst fertigstellen
			if (string.IsNullOrEmpty(strPrompt))
			{
					label.Text = "Press a key";
			}
			else
				label.Text = strPrompt;
			label.Location = new Point(9, 19);
			label.MaximumSize = new System.Drawing.Size(System.Windows.Forms.Screen.FromControl(form).Bounds.Width*5/8 - 18, 0);
			label.AutoSize = true;
			// erst durch Add() wird die Größe des Labels ermittelt
			form.Controls.Add(label);

			// configure form
			if (string.IsNullOrEmpty(strTitle))
				form.Text = System.AppDomain.CurrentDomain.FriendlyName;
			else
				form.Text = strTitle;
			form.ClientSize = new System.Drawing.Size(System.Math.Max(178, label.Right + 10), label.Bottom + 55);
			form.FormBorderStyle = FormBorderStyle.FixedDialog;
			form.StartPosition = FormStartPosition.CenterScreen;
			try {
				form.Icon = Icon.ExtractAssociatedIcon(Assembly.GetExecutingAssembly().Location);
			}
			catch
			{ }
			form.MinimizeBox = false;
			form.MaximizeBox = false;

			// show and compute form
			form.checkKeyDown = blIncludeKeyDown;
			form.ShowDialog();
			return form.keyinfo;
		}
	}

	public class Progress_Form : Form
	{
		private ConsoleColor ProgressBarColor = ConsoleColor.DarkCyan;

$(if (!$noVisualStyles) {@"
		private System.Timers.Timer timer = new System.Timers.Timer();
		private int barNumber = -1;
		private int barValue = -1;
		private bool inTick = false;
"@ })

		struct Progress_Data
		{
			internal Label lbActivity;
			internal Label lbStatus;
			internal ProgressBar objProgressBar;
			internal Label lbRemainingTime;
			internal Label lbOperation;
			internal int ActivityId;
			internal int ParentActivityId;
			internal int Depth;
		};

		private List<Progress_Data> progressDataList = new List<Progress_Data>();

		private Color DrawingColor(ConsoleColor color)
		{  // convert ConsoleColor to System.Drawing.Color
			switch (color)
			{
				case ConsoleColor.Black: return Color.Black;
				case ConsoleColor.Blue: return Color.Blue;
				case ConsoleColor.Cyan: return Color.Cyan;
				case ConsoleColor.DarkBlue: return ColorTranslator.FromHtml("#000080");
				case ConsoleColor.DarkGray: return ColorTranslator.FromHtml("#808080");
				case ConsoleColor.DarkGreen: return ColorTranslator.FromHtml("#008000");
				case ConsoleColor.DarkCyan: return ColorTranslator.FromHtml("#008080");
				case ConsoleColor.DarkMagenta: return ColorTranslator.FromHtml("#800080");
				case ConsoleColor.DarkRed: return ColorTranslator.FromHtml("#800000");
				case ConsoleColor.DarkYellow: return ColorTranslator.FromHtml("#808000");
				case ConsoleColor.Gray: return ColorTranslator.FromHtml("#C0C0C0");
				case ConsoleColor.Green: return ColorTranslator.FromHtml("#00FF00");
				case ConsoleColor.Magenta: return Color.Magenta;
				case ConsoleColor.Red: return Color.Red;
				case ConsoleColor.White: return Color.White;
				default: return Color.Yellow;
			}
		}

		private void InitializeComponent()
		{
			this.SuspendLayout();

			this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
			this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;

			this.AutoScroll = true;
			this.Text = System.AppDomain.CurrentDomain.FriendlyName;
			this.Height = 147;
			this.Width = 800;
			this.BackColor = Color.White;
			this.FormBorderStyle = FormBorderStyle.FixedSingle;
			this.MinimizeBox = false;
			this.MaximizeBox = false;
			this.ControlBox = false;
			this.StartPosition = FormStartPosition.CenterScreen;

			this.ResumeLayout();
$(if (!$noVisualStyles) {@"
			timer.Elapsed += new System.Timers.ElapsedEventHandler(TimeTick);
			timer.Interval = 50; // milliseconds
			timer.AutoReset = true;
			timer.Start();
"@ })
		}
$(if (!$noVisualStyles) {@"
		private void TimeTick(object source, System.Timers.ElapsedEventArgs e)
		{ // worker function that is called by timer event

			if (inTick) return;
			inTick = true;
			if (barNumber >= 0)
			{
				if (barValue >= 0)
				{
					progressDataList[barNumber].objProgressBar.Value = barValue;
					barValue = -1;
				}
				progressDataList[barNumber].objProgressBar.Refresh();
			}
			inTick = false;
		}
"@ })

		private void AddBar(ref Progress_Data pd, int position)
		{
			// Create Label
			pd.lbActivity = new Label();
			pd.lbActivity.Left = 5;
			pd.lbActivity.Top = 104*position + 10;
			pd.lbActivity.Width = 800 - 20;
			pd.lbActivity.Height = 16;
			pd.lbActivity.Font = new Font(pd.lbActivity.Font, FontStyle.Bold);
			pd.lbActivity.Text = "";
			// Add Label to Form
			this.Controls.Add(pd.lbActivity);

			// Create Label
			pd.lbStatus = new Label();
			pd.lbStatus.Left = 25;
			pd.lbStatus.Top = 104*position + 26;
			pd.lbStatus.Width = 800 - 40;
			pd.lbStatus.Height = 16;
			pd.lbStatus.Text = "";
			// Add Label to Form
			this.Controls.Add(pd.lbStatus);

			// Create ProgressBar
			pd.objProgressBar = new ProgressBar();
			pd.objProgressBar.Value = 0;
$(if ($noVisualStyles) {@"
			pd.objProgressBar.Style = ProgressBarStyle.Continuous;
"@ } else {@"
			pd.objProgressBar.Style = ProgressBarStyle.Blocks;
"@ })
			pd.objProgressBar.ForeColor = DrawingColor(ProgressBarColor);
			if (pd.Depth < 15)
			{
				pd.objProgressBar.Size = new System.Drawing.Size(800 - 60 - 30*pd.Depth, 20);
				pd.objProgressBar.Left = 25 + 30*pd.Depth;
			}
			else
			{
				pd.objProgressBar.Size = new System.Drawing.Size(800 - 60 - 450, 20);
				pd.objProgressBar.Left = 25 + 450;
			}
			pd.objProgressBar.Top = 104*position + 47;
			// Add ProgressBar to Form
			this.Controls.Add(pd.objProgressBar);

			// Create Label
			pd.lbRemainingTime = new Label();
			pd.lbRemainingTime.Left = 5;
			pd.lbRemainingTime.Top = 104*position + 72;
			pd.lbRemainingTime.Width = 800 - 20;
			pd.lbRemainingTime.Height = 16;
			pd.lbRemainingTime.Text = "";
			// Add Label to Form
			this.Controls.Add(pd.lbRemainingTime);

			// Create Label
			pd.lbOperation = new Label();
			pd.lbOperation.Left = 25;
			pd.lbOperation.Top = 104*position + 88;
			pd.lbOperation.Width = 800 - 40;
			pd.lbOperation.Height = 16;
			pd.lbOperation.Text = "";
			// Add Label to Form
			this.Controls.Add(pd.lbOperation);
		}

		public int GetCount()
		{
			return progressDataList.Count;
		}

		public Progress_Form()
		{
			InitializeComponent();
		}

		public Progress_Form(ConsoleColor BarColor)
		{
			ProgressBarColor = BarColor;
			InitializeComponent();
		}

		public void Update(ProgressRecord objRecord)
		{
			if (objRecord == null)
				return;

			int currentProgress = -1;
			for (int i = 0; i < progressDataList.Count; i++)
			{
				if (progressDataList[i].ActivityId == objRecord.ActivityId)
				{ currentProgress = i;
					break;
				}
			}

			if (objRecord.RecordType == ProgressRecordType.Completed)
			{
				if (currentProgress >= 0)
				{
$(if (!$noVisualStyles) {@"
					if (barNumber == currentProgress) barNumber = -1;
"@ })
					this.Controls.Remove(progressDataList[currentProgress].lbActivity);
					this.Controls.Remove(progressDataList[currentProgress].lbStatus);
					this.Controls.Remove(progressDataList[currentProgress].objProgressBar);
					this.Controls.Remove(progressDataList[currentProgress].lbRemainingTime);
					this.Controls.Remove(progressDataList[currentProgress].lbOperation);

					progressDataList[currentProgress].lbActivity.Dispose();
					progressDataList[currentProgress].lbStatus.Dispose();
					progressDataList[currentProgress].objProgressBar.Dispose();
					progressDataList[currentProgress].lbRemainingTime.Dispose();
					progressDataList[currentProgress].lbOperation.Dispose();

					progressDataList.RemoveAt(currentProgress);
				}

				if (progressDataList.Count == 0)
				{
$(if (!$noVisualStyles) {@"
					timer.Stop();
					timer.Dispose();
"@ })
					this.Close();
					return;
				}

				if (currentProgress < 0) return;

				for (int i = currentProgress; i < progressDataList.Count; i++)
				{
					progressDataList[i].lbActivity.Top = 104*i + 10;
					progressDataList[i].lbStatus.Top = 104*i + 26;
					progressDataList[i].objProgressBar.Top = 104*i + 47;
					progressDataList[i].lbRemainingTime.Top = 104*i + 72;
					progressDataList[i].lbOperation.Top = 104*i + 88;
				}

				if (104*progressDataList.Count + 43 <= System.Windows.Forms.Screen.FromControl(this).Bounds.Height)
				{
					this.Height = 104*progressDataList.Count + 43;
					this.Location = new Point((System.Windows.Forms.Screen.FromControl(this).Bounds.Width - this.Width)/2, (System.Windows.Forms.Screen.FromControl(this).Bounds.Height - this.Height)/2);
				}
				else
				{
					this.Height = System.Windows.Forms.Screen.FromControl(this).Bounds.Height;
					this.Location = new Point((System.Windows.Forms.Screen.FromControl(this).Bounds.Width - this.Width)/2, 0);
				}

				return;
			}

			if (currentProgress < 0)
			{
				Progress_Data pd = new Progress_Data();
				pd.ActivityId = objRecord.ActivityId;
				pd.ParentActivityId = objRecord.ParentActivityId;
				pd.Depth = 0;

				int nextid = -1;
				int parentid = -1;
				if (pd.ParentActivityId >= 0)
				{
					for (int i = 0; i < progressDataList.Count; i++)
					{
						if (progressDataList[i].ActivityId == pd.ParentActivityId)
						{ parentid = i;
							break;
						}
					}
				}

				if (parentid >= 0)
				{
					pd.Depth = progressDataList[parentid].Depth + 1;

					for (int i = parentid + 1; i < progressDataList.Count; i++)
					{
						if ((progressDataList[i].Depth < pd.Depth) || ((progressDataList[i].Depth == pd.Depth) && (progressDataList[i].ParentActivityId != pd.ParentActivityId)))
						{ nextid = i;
							break;
						}
					}
				}

				if (nextid == -1)
				{
					AddBar(ref pd, progressDataList.Count);
					currentProgress = progressDataList.Count;
					progressDataList.Add(pd);
				}
				else
				{
					AddBar(ref pd, nextid);
					currentProgress = nextid;
					progressDataList.Insert(nextid, pd);

					for (int i = currentProgress+1; i < progressDataList.Count; i++)
					{
						progressDataList[i].lbActivity.Top = 104*i + 10;
						progressDataList[i].lbStatus.Top = 104*i + 26;
						progressDataList[i].objProgressBar.Top = 104*i + 47;
						progressDataList[i].lbRemainingTime.Top = 104*i + 72;
						progressDataList[i].lbOperation.Top = 104*i + 88;
					}
				}
				if (104*progressDataList.Count + 43 <= System.Windows.Forms.Screen.FromControl(this).Bounds.Height)
				{
					this.Height = 104*progressDataList.Count + 43;
					this.Location = new Point((System.Windows.Forms.Screen.FromControl(this).Bounds.Width - this.Width)/2, (System.Windows.Forms.Screen.FromControl(this).Bounds.Height - this.Height)/2);
				}
				else
				{
					this.Height = System.Windows.Forms.Screen.FromControl(this).Bounds.Height;
					this.Location = new Point((System.Windows.Forms.Screen.FromControl(this).Bounds.Width - this.Width)/2, 0);
				}
			}

			if (!string.IsNullOrEmpty(objRecord.Activity))
				progressDataList[currentProgress].lbActivity.Text = objRecord.Activity;
			else
				progressDataList[currentProgress].lbActivity.Text = "";

			if (!string.IsNullOrEmpty(objRecord.StatusDescription))
				progressDataList[currentProgress].lbStatus.Text = objRecord.StatusDescription;
			else
				progressDataList[currentProgress].lbStatus.Text = "";

			if ((objRecord.PercentComplete >= 0) && (objRecord.PercentComplete <= 100))
			{
$(if (!$noVisualStyles) {@"
				if (objRecord.PercentComplete < 100)
					progressDataList[currentProgress].objProgressBar.Value = objRecord.PercentComplete + 1;
				else
					progressDataList[currentProgress].objProgressBar.Value = 99;
				progressDataList[currentProgress].objProgressBar.Visible = true;
				barNumber = currentProgress;
				barValue = objRecord.PercentComplete;
"@ } else {@"
				progressDataList[currentProgress].objProgressBar.Value = objRecord.PercentComplete;
				progressDataList[currentProgress].objProgressBar.Visible = true;
"@ })
			}
			else
			{ if (objRecord.PercentComplete > 100)
				{
					progressDataList[currentProgress].objProgressBar.Value = 0;
					progressDataList[currentProgress].objProgressBar.Visible = true;
$(if (!$noVisualStyles) {@"
					barNumber = currentProgress;
					barValue = 0;
"@ })
				}
				else
				{
					progressDataList[currentProgress].objProgressBar.Visible = false;
$(if (!$noVisualStyles) {@"
					if (barNumber == currentProgress) barNumber = -1;
"@ })
				}
			}

			if (objRecord.SecondsRemaining >= 0)
			{
				System.TimeSpan objTimeSpan = new System.TimeSpan(0, 0, objRecord.SecondsRemaining);
				progressDataList[currentProgress].lbRemainingTime.Text = "Remaining time: " + string.Format("{0:00}:{1:00}:{2:00}", (int)objTimeSpan.TotalHours, objTimeSpan.Minutes, objTimeSpan.Seconds);
			}
			else
				progressDataList[currentProgress].lbRemainingTime.Text = "";

			if (!string.IsNullOrEmpty(objRecord.CurrentOperation))
				progressDataList[currentProgress].lbOperation.Text = objRecord.CurrentOperation;
			else
				progressDataList[currentProgress].lbOperation.Text = "";

			Application.DoEvents();
		}
	}
"@})

	// define IsInputRedirected(), IsOutputRedirected() and IsErrorRedirected() here since they were introduced first with .Net 4.5
	public class Console_Info
	{
		private enum FileType : uint
		{
			FILE_TYPE_UNKNOWN = 0x0000,
			FILE_TYPE_DISK = 0x0001,
			FILE_TYPE_CHAR = 0x0002,
			FILE_TYPE_PIPE = 0x0003,
			FILE_TYPE_REMOTE = 0x8000
		}

		private enum STDHandle : uint
		{
			STD_INPUT_HANDLE = unchecked((uint)-10),
			STD_OUTPUT_HANDLE = unchecked((uint)-11),
			STD_ERROR_HANDLE = unchecked((uint)-12)
		}

		[DllImport("Kernel32.dll")]
		static private extern UIntPtr GetStdHandle(STDHandle stdHandle);

		[DllImport("Kernel32.dll")]
		static private extern FileType GetFileType(UIntPtr hFile);

		static public bool IsInputRedirected()
		{
			UIntPtr hInput = GetStdHandle(STDHandle.STD_INPUT_HANDLE);
			FileType fileType = (FileType)GetFileType(hInput);
			if ((fileType == FileType.FILE_TYPE_CHAR) || (fileType == FileType.FILE_TYPE_UNKNOWN))
				return false;
			return true;
		}

		static public bool IsOutputRedirected()
		{
			UIntPtr hOutput = GetStdHandle(STDHandle.STD_OUTPUT_HANDLE);
			FileType fileType = (FileType)GetFileType(hOutput);
			if ((fileType == FileType.FILE_TYPE_CHAR) || (fileType == FileType.FILE_TYPE_UNKNOWN))
				return false;
			return true;
		}

		static public bool IsErrorRedirected()
		{
			UIntPtr hError = GetStdHandle(STDHandle.STD_ERROR_HANDLE);
			FileType fileType = (FileType)GetFileType(hError);
			if ((fileType == FileType.FILE_TYPE_CHAR) || (fileType == FileType.FILE_TYPE_UNKNOWN))
				return false;
			return true;
		}
	}


	internal class MainModuleUI : PSHostUserInterface
	{
		private MainModuleRawUI rawUI = null;

		public ConsoleColor ErrorForegroundColor = ConsoleColor.Red;
		public ConsoleColor ErrorBackgroundColor = ConsoleColor.Black;

		public ConsoleColor WarningForegroundColor = ConsoleColor.Yellow;
		public ConsoleColor WarningBackgroundColor = ConsoleColor.Black;

		public ConsoleColor DebugForegroundColor = ConsoleColor.Yellow;
		public ConsoleColor DebugBackgroundColor = ConsoleColor.Black;

		public ConsoleColor VerboseForegroundColor = ConsoleColor.Yellow;
		public ConsoleColor VerboseBackgroundColor = ConsoleColor.Black;

$(if (!$noConsole) {@"
		public ConsoleColor ProgressForegroundColor = ConsoleColor.Yellow;
"@ } else {@"
		public ConsoleColor ProgressForegroundColor = ConsoleColor.DarkCyan;
"@ })
		public ConsoleColor ProgressBackgroundColor = ConsoleColor.DarkCyan;

		public MainModuleUI() : base()
		{
			rawUI = new MainModuleRawUI();
$(if (!$noConsole) {@"
			rawUI.ForegroundColor = Console.ForegroundColor;
			rawUI.BackgroundColor = Console.BackgroundColor;
"@ })
		}

		public override Dictionary<string, PSObject> Prompt(string caption, string message, System.Collections.ObjectModel.Collection<FieldDescription> descriptions)
		{
$(if (!$noConsole) {@"
			if (!string.IsNullOrEmpty(caption)) WriteLine(caption);
			if (!string.IsNullOrEmpty(message)) WriteLine(message);
"@ } else {@"
			if ((!string.IsNullOrEmpty(caption)) || (!string.IsNullOrEmpty(message)))
			{ string sTitel = System.AppDomain.CurrentDomain.FriendlyName, sMeldung = "";

				if (!string.IsNullOrEmpty(caption)) sTitel = caption;
				if (!string.IsNullOrEmpty(message)) sMeldung = message;
				MessageBox.Show(sMeldung, sTitel);
			}

			// Titel und Labeltext für Input_Box zurücksetzen
			ib_caption = "";
			ib_message = "";
"@ })
			Dictionary<string, PSObject> ret = new Dictionary<string, PSObject>();
			foreach (FieldDescription cd in descriptions)
			{
				Type t = null;
				if (string.IsNullOrEmpty(cd.ParameterAssemblyFullName))
					t = typeof(string);
				else
					t = Type.GetType(cd.ParameterAssemblyFullName);

				if (t.IsArray)
				{
					Type elementType = t.GetElementType();
					Type genericListType = Type.GetType("System.Collections.Generic.List"+((char)0x60).ToString()+"1");
					genericListType = genericListType.MakeGenericType(new Type[] { elementType });
					ConstructorInfo constructor = genericListType.GetConstructor(BindingFlags.CreateInstance | BindingFlags.Instance | BindingFlags.Public, null, Type.EmptyTypes, null);
					object resultList = constructor.Invoke(null);

					int index = 0;
					string data = "";
					do
					{
						try
						{
$(if (!$noConsole) {@"
							if (!string.IsNullOrEmpty(cd.Name)) Write(string.Format("{0}[{1}]: ", cd.Name, index));
"@ } else {@"
							if (!string.IsNullOrEmpty(cd.Name)) ib_message = string.Format("{0}[{1}]: ", cd.Name, index);
"@ })
							data = ReadLine();
							if (string.IsNullOrEmpty(data))
								break;

							object o = System.Convert.ChangeType(data, elementType);
							genericListType.InvokeMember("Add", BindingFlags.InvokeMethod | BindingFlags.Public | BindingFlags.Instance, null, resultList, new object[] { o });
						}
						catch (Exception e)
						{
							throw e;
						}
						index++;
					} while (true);

					System.Array retArray = (System.Array )genericListType.InvokeMember("ToArray", BindingFlags.InvokeMethod | BindingFlags.Public | BindingFlags.Instance, null, resultList, null);
					ret.Add(cd.Name, new PSObject(retArray));
				}
				else
				{
					object o = null;
					string l = null;
					try
					{
						if (t != typeof(System.Security.SecureString))
						{
							if (t != typeof(System.Management.Automation.PSCredential))
							{
$(if (!$noConsole) {@"
								if (!string.IsNullOrEmpty(cd.Name)) Write(cd.Name);
								if (!string.IsNullOrEmpty(cd.HelpMessage)) Write(" (Type !? for help.)");
								if ((!string.IsNullOrEmpty(cd.Name)) || (!string.IsNullOrEmpty(cd.HelpMessage))) Write(": ");
"@ } else {@"
								if (!string.IsNullOrEmpty(cd.Name)) ib_message = string.Format("{0}: ", cd.Name);
								if (!string.IsNullOrEmpty(cd.HelpMessage)) ib_message += "\n(Type !? for help.)";
"@ })
								do {
									l = ReadLine();
									if (l == "!?")
										WriteLine(cd.HelpMessage);
									else
									{
										if (string.IsNullOrEmpty(l)) o = cd.DefaultValue;
										if (o == null)
										{
											try {
												o = System.Convert.ChangeType(l, t);
											}
											catch {
												Write("Wrong format, please repeat input: ");
												l = "!?";
											}
										}
									}
								} while (l == "!?");
							}
							else
							{
								PSCredential pscred = PromptForCredential("", "", "", "");
								o = pscred;
							}
						}
						else
						{
$(if (!$noConsole) {@"
								if (!string.IsNullOrEmpty(cd.Name)) Write(string.Format("{0}: ", cd.Name));
"@ } else {@"
								if (!string.IsNullOrEmpty(cd.Name)) ib_message = string.Format("{0}: ", cd.Name);
"@ })

							SecureString pwd = null;
							pwd = ReadLineAsSecureString();
							o = pwd;
						}

						ret.Add(cd.Name, new PSObject(o));
					}
					catch (Exception e)
					{
						throw e;
					}
				}
			}
$(if ($noConsole) {@"
			// Titel und Labeltext für Input_Box zurücksetzen
			ib_caption = "";
			ib_message = "";
"@ })
			return ret;
		}

		public override int PromptForChoice(string caption, string message, System.Collections.ObjectModel.Collection<ChoiceDescription> choices, int defaultChoice)
		{
$(if ($noConsole) {@"
			int iReturn = Choice_Box.Show(choices, defaultChoice, caption, message);
			if (iReturn == -1) { iReturn = defaultChoice; }
			return iReturn;
"@ } else {@"
			if (!string.IsNullOrEmpty(caption)) WriteLine(caption);
			WriteLine(message);
			do {
				int idx = 0;
				SortedList<string, int> res = new SortedList<string, int>();
				string defkey = "";
				foreach (ChoiceDescription cd in choices)
				{
					string lkey = cd.Label.Substring(0, 1), ltext = cd.Label;
					int pos = cd.Label.IndexOf('&');
					if (pos > -1)
					{
						lkey = cd.Label.Substring(pos + 1, 1).ToUpper();
						if (pos > 0)
							ltext = cd.Label.Substring(0, pos) + cd.Label.Substring(pos + 1);
						else
							ltext = cd.Label.Substring(1);
					}
					res.Add(lkey.ToLower(), idx);

					if (idx > 0) Write("  ");
					if (idx == defaultChoice)
					{
						Write(VerboseForegroundColor, rawUI.BackgroundColor, string.Format("[{0}] {1}", lkey, ltext));
						defkey = lkey;
					}
					else
						Write(rawUI.ForegroundColor, rawUI.BackgroundColor, string.Format("[{0}] {1}", lkey, ltext));
					idx++;
				}
				Write(rawUI.ForegroundColor, rawUI.BackgroundColor, string.Format("  [?] Help (default is \"{0}\"): ", defkey));

				string inpkey = "";
				try
				{
					inpkey = Console.ReadLine().ToLower();
					if (res.ContainsKey(inpkey)) return res[inpkey];
					if (string.IsNullOrEmpty(inpkey)) return defaultChoice;
				}
				catch { }
				if (inpkey == "?")
				{
					foreach (ChoiceDescription cd in choices)
					{
						string lkey = cd.Label.Substring(0, 1);
						int pos = cd.Label.IndexOf('&');
						if (pos > -1) lkey = cd.Label.Substring(pos + 1, 1).ToUpper();
						if (!string.IsNullOrEmpty(cd.HelpMessage))
							WriteLine(rawUI.ForegroundColor, rawUI.BackgroundColor, string.Format("{0} - {1}", lkey, cd.HelpMessage));
						else
							WriteLine(rawUI.ForegroundColor, rawUI.BackgroundColor, string.Format("{0} -", lkey));
					}
				}
			} while (true);
"@ })
		}

		public override PSCredential PromptForCredential(string caption, string message, string userName, string targetName, PSCredentialTypes allowedCredentialTypes, PSCredentialUIOptions options)
		{
$(if (!$noConsole -and !$credentialGUI) {@"
			if (!string.IsNullOrEmpty(caption)) WriteLine(caption);
			WriteLine(message);

			string un;
			if ((string.IsNullOrEmpty(userName)) || ((options & PSCredentialUIOptions.ReadOnlyUserName) == 0))
			{
				Write("User name: ");
				un = ReadLine();
			}
			else
			{
				Write("User name: ");
				if (!string.IsNullOrEmpty(targetName)) Write(targetName + "\\");
				WriteLine(userName);
				un = userName;
			}
			SecureString pwd = null;
			Write("Password: ");
			pwd = ReadLineAsSecureString();

			if (string.IsNullOrEmpty(un)) un = "<NOUSER>";
			if (!string.IsNullOrEmpty(targetName))
			{
				if (un.IndexOf('\\') < 0)
					un = targetName + "\\" + un;
			}

			PSCredential c2 = new PSCredential(un, pwd);
			return c2;
"@ } else {@"
			Credential_Form.User_Pwd cred = Credential_Form.PromptForPassword(caption, message, targetName, userName, allowedCredentialTypes, options);
			if (cred != null)
			{
				System.Security.SecureString x = new System.Security.SecureString();
				foreach (char c in cred.Password.ToCharArray())
					x.AppendChar(c);

				return new PSCredential(cred.User, x);
			}
			return null;
"@ })
		}

		public override PSCredential PromptForCredential(string caption, string message, string userName, string targetName)
		{
$(if (!$noConsole -and !$credentialGUI) {@"
			if (!string.IsNullOrEmpty(caption)) WriteLine(caption);
			WriteLine(message);

			string un;
			if (string.IsNullOrEmpty(userName))
			{
				Write("User name: ");
				un = ReadLine();
			}
			else
			{
				Write("User name: ");
				if (!string.IsNullOrEmpty(targetName)) Write(targetName + "\\");
				WriteLine(userName);
				un = userName;
			}
			SecureString pwd = null;
			Write("Password: ");
			pwd = ReadLineAsSecureString();

			if (string.IsNullOrEmpty(un)) un = "<NOUSER>";
			if (!string.IsNullOrEmpty(targetName))
			{
				if (un.IndexOf('\\') < 0)
					un = targetName + "\\" + un;
			}

			PSCredential c2 = new PSCredential(un, pwd);
			return c2;
"@ } else {@"
			Credential_Form.User_Pwd cred = Credential_Form.PromptForPassword(caption, message, targetName, userName, PSCredentialTypes.Default, PSCredentialUIOptions.Default);
			if (cred != null)
			{
				System.Security.SecureString x = new System.Security.SecureString();
				foreach (char c in cred.Password.ToCharArray())
					x.AppendChar(c);

				return new PSCredential(cred.User, x);
			}
			return null;
"@ })
		}

		public override PSHostRawUserInterface RawUI
		{
			get
			{
				return rawUI;
			}
		}

$(if ($noConsole) {@"
		private string ib_caption;
		private string ib_message;
"@ })

		public override string ReadLine()
		{
$(if (!$noConsole) {@"
			return Console.ReadLine();
"@ } else {@"
			string sWert = "";
			if (Input_Box.Show(ib_caption, ib_message, ref sWert) == DialogResult.OK)
				return sWert;
			else
"@ })
$(if ($noConsole) { if ($exitOnCancel) {@"
				Environment.Exit(1);
			return "";
"@ } else {@"
				return "";
"@ } })
		}

		private System.Security.SecureString getPassword()
		{
			System.Security.SecureString pwd = new System.Security.SecureString();
			while (true)
			{
				ConsoleKeyInfo i = Console.ReadKey(true);
				if (i.Key == ConsoleKey.Enter)
				{
					Console.WriteLine();
					break;
				}
				else if (i.Key == ConsoleKey.Backspace)
				{
					if (pwd.Length > 0)
					{
						pwd.RemoveAt(pwd.Length - 1);
						Console.Write("\b \b");
					}
				}
				else if (i.KeyChar != '\u0000')
				{
					pwd.AppendChar(i.KeyChar);
					Console.Write("*");
				}
			}
			return pwd;
		}

		public override System.Security.SecureString ReadLineAsSecureString()
		{
			System.Security.SecureString secstr = new System.Security.SecureString();
$(if (!$noConsole) {@"
			secstr = getPassword();
"@ } else {@"
			string sWert = "";

			if (Input_Box.Show(ib_caption, ib_message, ref sWert, true) == DialogResult.OK)
			{
				foreach (char ch in sWert)
					secstr.AppendChar(ch);
			}
"@ })
$(if ($noConsole) { if ($exitOnCancel) {@"
			else
				Environment.Exit(1);
"@ } })
			return secstr;
		}

		// called by Write-Host
		public override void Write(ConsoleColor foregroundColor, ConsoleColor backgroundColor, string value)
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			ConsoleColor fgc = Console.ForegroundColor, bgc = Console.BackgroundColor;
			Console.ForegroundColor = foregroundColor;
			Console.BackgroundColor = backgroundColor;
			Console.Write(value);
			Console.ForegroundColor = fgc;
			Console.BackgroundColor = bgc;
"@ } else {@"
			if ((!string.IsNullOrEmpty(value)) && (value != "\n"))
				MessageBox.Show(value, System.AppDomain.CurrentDomain.FriendlyName);
"@ } })
		}

		public override void Write(string value)
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			Console.Write(value);
"@ } else {@"
			if ((!string.IsNullOrEmpty(value)) && (value != "\n"))
				MessageBox.Show(value, System.AppDomain.CurrentDomain.FriendlyName);
"@ } })
		}

		// called by Write-Debug
		public override void WriteDebugLine(string message)
		{
$(if (!$noError) { if (!$noConsole) {@"
			WriteLineInternal(DebugForegroundColor, DebugBackgroundColor, string.Format("DEBUG: {0}", message));
"@ } else {@"
			MessageBox.Show(message, System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Information);
"@ } })
		}

		// called by Write-Error
		public override void WriteErrorLine(string value)
		{
$(if (!$noError) { if (!$noConsole) {@"
			if (Console_Info.IsErrorRedirected())
				Console.Error.WriteLine(string.Format("ERROR: {0}", value));
			else
				WriteLineInternal(ErrorForegroundColor, ErrorBackgroundColor, string.Format("ERROR: {0}", value));
"@ } else {@"
			MessageBox.Show(value, System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Error);
"@ } })
		}

		public override void WriteLine()
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			Console.WriteLine();
"@ } else {@"
			MessageBox.Show("", System.AppDomain.CurrentDomain.FriendlyName);
"@ } })
		}

		public override void WriteLine(ConsoleColor foregroundColor, ConsoleColor backgroundColor, string value)
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			ConsoleColor fgc = Console.ForegroundColor, bgc = Console.BackgroundColor;
			Console.ForegroundColor = foregroundColor;
			Console.BackgroundColor = backgroundColor;
			Console.WriteLine(value);
			Console.ForegroundColor = fgc;
			Console.BackgroundColor = bgc;
"@ } else {@"
			if ((!string.IsNullOrEmpty(value)) && (value != "\n"))
				MessageBox.Show(value, System.AppDomain.CurrentDomain.FriendlyName);
"@ } })
		}

$(if (!$noError -And !$noConsole) {@"
		private void WriteLineInternal(ConsoleColor foregroundColor, ConsoleColor backgroundColor, string value)
		{
			ConsoleColor fgc = Console.ForegroundColor, bgc = Console.BackgroundColor;
			Console.ForegroundColor = foregroundColor;
			Console.BackgroundColor = backgroundColor;
			Console.WriteLine(value);
			Console.ForegroundColor = fgc;
			Console.BackgroundColor = bgc;
		}
"@ })

		// called by Write-Output
		public override void WriteLine(string value)
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			Console.WriteLine(value);
"@ } else {@"
			if ((!string.IsNullOrEmpty(value)) && (value != "\n"))
				MessageBox.Show(value, System.AppDomain.CurrentDomain.FriendlyName);
"@ } })
		}

$(if ($noConsole) {@"
		public Progress_Form pf = null;
"@ })
		public override void WriteProgress(long sourceId, ProgressRecord record)
		{
$(if ($noConsole) {@"
			if (pf == null)
			{
				if (record.RecordType == ProgressRecordType.Completed) return;
				pf = new Progress_Form(ProgressForegroundColor);
				pf.Show();
			}
			pf.Update(record);
			if (record.RecordType == ProgressRecordType.Completed)
			{
				if (pf.GetCount() == 0) pf = null;
			}
"@ })
		}

		// called by Write-Verbose
		public override void WriteVerboseLine(string message)
		{
$(if (!$noOutput) { if (!$noConsole) {@"
			WriteLine(VerboseForegroundColor, VerboseBackgroundColor, string.Format("VERBOSE: {0}", message));
"@ } else {@"
			MessageBox.Show(message, System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Information);
"@ } })
		}

		// called by Write-Warning
		public override void WriteWarningLine(string message)
		{
$(if (!$noError) { if (!$noConsole) {@"
			WriteLineInternal(WarningForegroundColor, WarningBackgroundColor, string.Format("WARNING: {0}", message));
"@ } else {@"
			MessageBox.Show(message, System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Warning);
"@ } })
		}
	}

	internal class MainModule : PSHost
	{
		private MainAppInterface parent;
		private MainModuleUI ui = null;

		private CultureInfo originalCultureInfo = System.Threading.Thread.CurrentThread.CurrentCulture;

		private CultureInfo originalUICultureInfo = System.Threading.Thread.CurrentThread.CurrentUICulture;

		private Guid myId = Guid.NewGuid();

		public MainModule(MainAppInterface app, MainModuleUI ui)
		{
			this.parent = app;
			this.ui = ui;
		}

		public class ConsoleColorProxy
		{
			private MainModuleUI _ui;

			public ConsoleColorProxy(MainModuleUI ui)
			{
				if (ui == null) throw new ArgumentNullException("ui");
				_ui = ui;
			}

			public ConsoleColor ErrorForegroundColor
			{
				get
				{ return _ui.ErrorForegroundColor; }
				set
				{ _ui.ErrorForegroundColor = value; }
			}

			public ConsoleColor ErrorBackgroundColor
			{
				get
				{ return _ui.ErrorBackgroundColor; }
				set
				{ _ui.ErrorBackgroundColor = value; }
			}

			public ConsoleColor WarningForegroundColor
			{
				get
				{ return _ui.WarningForegroundColor; }
				set
				{ _ui.WarningForegroundColor = value; }
			}

			public ConsoleColor WarningBackgroundColor
			{
				get
				{ return _ui.WarningBackgroundColor; }
				set
				{ _ui.WarningBackgroundColor = value; }
			}

			public ConsoleColor DebugForegroundColor
			{
				get
				{ return _ui.DebugForegroundColor; }
				set
				{ _ui.DebugForegroundColor = value; }
			}

			public ConsoleColor DebugBackgroundColor
			{
				get
				{ return _ui.DebugBackgroundColor; }
				set
				{ _ui.DebugBackgroundColor = value; }
			}

			public ConsoleColor VerboseForegroundColor
			{
				get
				{ return _ui.VerboseForegroundColor; }
				set
				{ _ui.VerboseForegroundColor = value; }
			}

			public ConsoleColor VerboseBackgroundColor
			{
				get
				{ return _ui.VerboseBackgroundColor; }
				set
				{ _ui.VerboseBackgroundColor = value; }
			}

			public ConsoleColor ProgressForegroundColor
			{
				get
				{ return _ui.ProgressForegroundColor; }
				set
				{ _ui.ProgressForegroundColor = value; }
			}

			public ConsoleColor ProgressBackgroundColor
			{
				get
				{ return _ui.ProgressBackgroundColor; }
				set
				{ _ui.ProgressBackgroundColor = value; }
			}
		}

		public override PSObject PrivateData
		{
			get
			{
				if (ui == null) return null;
				return _consoleColorProxy ?? (_consoleColorProxy = PSObject.AsPSObject(new ConsoleColorProxy(ui)));
			}
		}

		private PSObject _consoleColorProxy;

		public override System.Globalization.CultureInfo CurrentCulture
		{
			get
			{
				return this.originalCultureInfo;
			}
		}

		public override System.Globalization.CultureInfo CurrentUICulture
		{
			get
			{
				return this.originalUICultureInfo;
			}
		}

		public override Guid InstanceId
		{
			get
			{
				return this.myId;
			}
		}

		public override string Name
		{
			get
			{
				return "PSRunspace-Host";
			}
		}

		public override PSHostUserInterface UI
		{
			get
			{
				return ui;
			}
		}

		public override Version Version
		{
			get
			{
				return new Version(0, 5, 0, 27);
			}
		}

		public override void EnterNestedPrompt()
		{
		}

		public override void ExitNestedPrompt()
		{
		}

		public override void NotifyBeginApplication()
		{
			return;
		}

		public override void NotifyEndApplication()
		{
			return;
		}

		public override void SetShouldExit(int exitCode)
		{
			this.parent.ShouldExit = true;
			this.parent.ExitCode = exitCode;
		}
	}

	internal interface MainAppInterface
	{
		bool ShouldExit { get; set; }
		int ExitCode { get; set; }
	}

	internal class MainApp : MainAppInterface
	{
		private bool shouldExit;

		private int exitCode;

		public bool ShouldExit
		{
			get { return this.shouldExit; }
			set { this.shouldExit = value; }
		}

		public int ExitCode
		{
			get { return this.exitCode; }
			set { this.exitCode = value; }
		}

		$(if ($STA){"[STAThread]"})$(if ($MTA){"[MTAThread]"})
		private static int Main(string[] args)
		{
$(if (!$noConsole -and $UNICODEEncoding) {@"
			System.Console.OutputEncoding = new System.Text.UnicodeEncoding();
"@ })
			$culture

			$(if (!$noVisualStyles -and $noConsole) { "Application.EnableVisualStyles();" })
			MainApp me = new MainApp();

			bool paramWait = false;
			string extractFN = string.Empty;

			MainModuleUI ui = new MainModuleUI();
			MainModule host = new MainModule(me, ui);
			System.Threading.ManualResetEvent mre = new System.Threading.ManualResetEvent(false);

			AppDomain.CurrentDomain.UnhandledException += new UnhandledExceptionEventHandler(CurrentDomain_UnhandledException);

			try
			{
				using (Runspace myRunSpace = RunspaceFactory.CreateRunspace(host))
				{
					$(if ($STA -or $MTA) {"myRunSpace.ApartmentState = System.Threading.ApartmentState."})$(if ($STA){"STA"})$(if ($MTA){"MTA"});
					myRunSpace.Open();

					using (PowerShell pwsh = PowerShell.Create())
					{
$(if (!$noConsole) {@"
						Console.CancelKeyPress += new ConsoleCancelEventHandler(delegate(object sender, ConsoleCancelEventArgs e)
						{
							try
							{
								pwsh.BeginStop(new AsyncCallback(delegate(IAsyncResult r)
								{
									mre.Set();
									e.Cancel = true;
								}), null);
							}
							catch
							{
							};
						});
"@ })

						pwsh.Runspace = myRunSpace;
						pwsh.Streams.Error.DataAdded += new EventHandler<DataAddedEventArgs>(delegate(object sender, DataAddedEventArgs e)
						{
							ui.WriteErrorLine(((PSDataCollection<ErrorRecord>)sender)[e.Index].ToString());
						});

						PSDataCollection<string> colInput = new PSDataCollection<string>();
$(if (!$runtime20) {@"
						if (Console_Info.IsInputRedirected())
						{ // read standard input
							string sItem = "";
							while ((sItem = Console.ReadLine()) != null)
							{ // add to powershell pipeline
								colInput.Add(sItem);
							}
						}
"@ })
						colInput.Complete();

						PSDataCollection<PSObject> colOutput = new PSDataCollection<PSObject>();
						colOutput.DataAdded += new EventHandler<DataAddedEventArgs>(delegate(object sender, DataAddedEventArgs e)
						{
							ui.WriteLine(colOutput[e.Index].ToString());
						});

						int separator = 0;
						int idx = 0;
						foreach (string s in args)
						{
							if (string.Compare(s, "-whatt".Replace("hat", "ai"), true) == 0)
								paramWait = true;
							else if (s.StartsWith("-extdummt".Replace("dumm", "rac"), StringComparison.InvariantCultureIgnoreCase))
							{
								string[] s1 = s.Split(new string[] { ":" }, 2, StringSplitOptions.RemoveEmptyEntries);
								if (s1.Length != 2)
								{
$(if (!$noConsole) {@"
									Console.WriteLine("If you spzzcify thzz -zzxtract option you nzzed to add a filzz for zzxtraction in this way\r\n   -zzxtract:\"<filzznamzz>\"".Replace("zz", "e"));
"@ } else {@"
									MessageBox.Show("If you spzzcify thzz -zzxtract option you nzzed to add a filzz for zzxtraction in this way\r\n   -zzxtract:\"<filzznamzz>\"".Replace("zz", "e"), System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Error);
"@ })
									return 1;
								}
								extractFN = s1[1].Trim(new char[] { '\"' });
							}
							else if (string.Compare(s, "-end", true) == 0)
							{
								separator = idx + 1;
								break;
							}
							else if (string.Compare(s, "-debug", true) == 0)
							{
								System.Diagnostics.Debugger.Launch();
								break;
							}
							idx++;
						}

						string script = System.Text.Encoding.UTF8.GetString(System.Convert.FromBase64String(@"$($script)"));

						if (!string.IsNullOrEmpty(extractFN))
						{
							System.IO.File.WriteAllText(extractFN, script);
							return 0;
						}

						pwsh.AddScript(script);

						// parse parameters
						string argbuffer = null;
						// regex for named parameters
						System.Text.RegularExpressions.Regex regex = new System.Text.RegularExpressions.Regex(@"^-([^: ]+)[ :]?([^:]*)$");

						for (int i = separator; i < args.Length; i++)
						{
							System.Text.RegularExpressions.Match match = regex.Match(args[i]);
							double dummy;

							if ((match.Success && match.Groups.Count == 3) && (!Double.TryParse(args[i], out dummy)))
							{ // parameter in powershell style, means named parameter found
								if (argbuffer != null) // already a named parameter in buffer, then flush it
									pwsh.AddParameter(argbuffer);

								if (match.Groups[2].Value.Trim() == "")
								{ // store named parameter in buffer
									argbuffer = match.Groups[1].Value;
								}
								else
									// caution: when called in powershell $TRUE gets converted, when called in cmd.exe not
									if ((match.Groups[2].Value == "$TRUE") || (match.Groups[2].Value.ToUpper() == "\x24TRUE"))
									{ // switch found
										pwsh.AddParameter(match.Groups[1].Value, true);
										argbuffer = null;
									}
									else
										// caution: when called in powershell $FALSE gets converted, when called in cmd.exe not
										if ((match.Groups[2].Value == "$FALSE") || (match.Groups[2].Value.ToUpper() == "\x24"+"FALSE"))
										{ // switch found
											pwsh.AddParameter(match.Groups[1].Value, false);
											argbuffer = null;
										}
										else
										{ // named parameter with value found
											pwsh.AddParameter(match.Groups[1].Value, match.Groups[2].Value);
											argbuffer = null;
										}
							}
							else
							{ // unnamed parameter found
								if (argbuffer != null)
								{ // already a named parameter in buffer, so this is the value
									pwsh.AddParameter(argbuffer, args[i]);
									argbuffer = null;
								}
								else
								{ // position parameter found
									pwsh.AddArgument(args[i]);
								}
							}
						}

						if (argbuffer != null) pwsh.AddParameter(argbuffer); // flush parameter buffer...

						// convert output to strings
						pwsh.AddCommand("out-string");
						// with a single string per line
						pwsh.AddParameter("stream");

						pwsh.BeginInvoke<string, PSObject>(colInput, colOutput, null, new AsyncCallback(delegate(IAsyncResult ar)
						{
							if (ar.IsCompleted)
								mre.Set();
						}), null);

						while (!me.ShouldExit && !mre.WaitOne(100))
						{ };

						pwsh.Stop();

						if (pwsh.InvocationStateInfo.State == PSInvocationState.Failed)
							ui.WriteErrorLine(pwsh.InvocationStateInfo.Reason.Message);
					}

					myRunSpace.Close();
				}
			}
			catch (Exception ex)
			{
$(if (!$noError) { if (!$noConsole) {@"
				Console.Write("An exception occured: ");
				Console.WriteLine(ex.Message);
"@ } else {@"
				MessageBox.Show("An exception occured: " + ex.Message, System.AppDomain.CurrentDomain.FriendlyName, MessageBoxButtons.OK, MessageBoxIcon.Error);
"@ } })
			}

			if (paramWait)
			{
$(if (!$noConsole) {@"
				Console.WriteLine("Hit any key to exit...");
				Console.ReadKey();
"@ } else {@"
				MessageBox.Show("Click OK to exit...", System.AppDomain.CurrentDomain.FriendlyName);
"@ })
			}
			return me.ExitCode;
		}

		static void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e)
		{
			throw new Exception("Unhandled exception in " + System.AppDomain.CurrentDomain.FriendlyName);
		}
	}
}
"@

$configFileForEXE2 = "<?xml version=""1.0"" encoding=""utf-8"" ?>`r`n<configuration><startup><supportedRuntime version=""v2.0.50727""/></startup></configuration>"
$configFileForEXE3 = "<?xml version=""1.0"" encoding=""utf-8"" ?>`r`n<configuration><startup><supportedRuntime version=""v4.0"" sku="".NETFramework,Version=v4.0"" /></startup></configuration>"

if ($longPaths)
{
	$configFileForEXE3 = "<?xml version=""1.0"" encoding=""utf-8"" ?>`r`n<configuration><startup><supportedRuntime version=""v4.0"" sku="".NETFramework,Version=v4.0"" /></startup><runtime><AppContextSwitchOverrides value=""Switch.System.IO.UseLegacyPathHandling=false;Switch.System.IO.BlockLongPaths=false"" /></runtime></configuration>"
}

Write-Output "Compiling file...`n"
$cr = $cop.CompileAssemblyFromSource($cp, $programFrame)
if ($cr.Errors.Count -gt 0)
{
	if (Test-Path $outputFile)
	{
		Remove-Item $outputFile -Verbose:$FALSE
	}
	Write-Error -ErrorAction Continue "Could not create the PowerShell .exe file because of compilation errors. Use -verbose parameter to see details."
	$cr.Errors | ForEach-Object { Write-Verbose $_ }
}
else
{
	if (Test-Path $outputFile)
	{
		Write-Output "Output file $outputFile written"

		if ($prepareDebug)
		{
			$cr.TempFiles | Where-Object { $_ -ilike "*.cs" } | Select-Object -First 1 | ForEach-Object {
				$dstSrc = ([System.IO.Path]::Combine([System.IO.Path]::GetDirectoryName($outputFile), [System.IO.Path]::GetFileNameWithoutExtension($outputFile)+".cs"))
				Write-Output "Source file name for debug copied: $($dstSrc)"
				Copy-Item -Path $_ -Destination $dstSrc -Force
			}
			$cr.TempFiles | Remove-Item -Verbose:$FALSE -Force -ErrorAction SilentlyContinue
		}
		if ($CFGFILE)
		{
			if ($runtime20)
			{
				$configFileForEXE2 | Set-Content ($outputFile+".config") -Encoding UTF8
			}
			if ($runtime40)
			{
				$configFileForEXE3 | Set-Content ($outputFile+".config") -Encoding UTF8
			}
			Write-Output "Config file for EXE created"
		}
	}
	else
	{
		Write-Error -ErrorAction "Continue" "Output file $outputFile not written"
	}
}

if ($requireAdmin -or $DPIAware -or $supportOS -or $longPaths)
{ if (Test-Path $($outputFile+".win32manifest"))
	{
		Remove-Item $($outputFile+".win32manifest") -Verbose:$FALSE
	}
}

'@


  $win_ps2exe | Out-File -FilePath $env:TEMP\\"win-ps2exe.ps1"
  $ps2exe | Out-File -FilePath $env:TEMP\\"ps2exe.ps1"

  start-process -nonewwindow ps51.exe  $env:Temp\\win-ps2exe.ps1 
}

function func_sharpdx2
{
    $dldir = "sharpdx"

    foreach( $i in '.direct3d11', '.dxgi', '.d3dcompiler', '.mathematics', '.direct3d9', '.desktop', '' <# =sharpdx core #> )
    {
        w_download_to $dldir "https://globalcdn.nuget.org/packages/sharpdx$i.4.2.0.nupkg" "sharpdx$i.4.2.0.nupkg"
        if (![System.IO.File]::Exists(  [IO.Path]::Combine($env:systemroot, "system32", "WindowsPowerShell", "v1.0", "SharpDX$i.dll")  )){
           7z e $cachedir\\$dldir\\sharpdx$i.4.2.0.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" lib/net45/SharpDX$i.dll -y 
        }
    }

$MiniCube=  @"
    struct VS_IN 
    {
	    float4 pos : POSITION;
	    float4 col : COLOR;
    };

    struct PS_IN
    {
	    float4 pos : SV_POSITION;
	    float4 col : COLOR;
    };

    float4x4 worldViewProj;

    PS_IN VS( VS_IN input )
    {
	    PS_IN output = (PS_IN)0;
	
	    output.pos = mul(input.pos, worldViewProj);
	    output.col = input.col;
	
	    return output;
    }

    float4 PS( PS_IN input ) : SV_Target
    {
	    return input.col;
    }
"@
    $MiniCube | Out-File $env:SystemRoot\\system32\\WindowsPowerShell\v1.0\\MiniCube.fx

Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.dll"
Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.Direct3D11.dll"
Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.Mathematics.dll"
Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.D3DCompiler.dll"
Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.Dxgi.dll"
Add-Type -path "$env:systemroot\\system32\\WindowsPowerShell\\v1.0\\SharpDX.Desktop.dll"

Add-Type @'

// Copyright (c) 2010-2013 SharpDX - Alexandre Mutel
// 
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
// 
// The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
// 
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
using System;
using System.Diagnostics;
using System.Windows.Forms;

using SharpDX;
using SharpDX.D3DCompiler;
using SharpDX.Direct3D;
using SharpDX.Direct3D11;
using SharpDX.DXGI;
using SharpDX.Windows;
using Buffer = SharpDX.Direct3D11.Buffer;
using Device = SharpDX.Direct3D11.Device;

namespace MiniCube5
{
    /// <summary>
    /// SharpDX MiniCube Direct3D 11 Sample
    /// </summary>
    public class Program
    {
  //      [STAThread]
        public void Main()
        {
            var form = new RenderForm("SharpDX - MiniCube Direct3D11 Sample");

            // SwapChain description
            var desc = new SwapChainDescription()
            {
                BufferCount = 1,
                ModeDescription =
                    new ModeDescription(form.ClientSize.Width, form.ClientSize.Height,
                                        new Rational(60, 1), Format.R8G8B8A8_UNorm),
                IsWindowed = true,
                OutputHandle = form.Handle,
                SampleDescription = new SampleDescription(1, 0),
                SwapEffect = SwapEffect.Discard,
                Usage = Usage.RenderTargetOutput
            };

            // Used for debugging dispose object references
            // Configuration.EnableObjectTracking = true;

            // Disable throws on shader compilation errors
            //Configuration.ThrowOnShaderCompileError = false;

            // Create Device and SwapChain
            Device device;
            SwapChain swapChain;
            Device.CreateWithSwapChain(DriverType.Hardware, DeviceCreationFlags.None, desc, out device, out swapChain);
            var context = device.ImmediateContext;

            // Ignore all windows events
            var factory = swapChain.GetParent<Factory>();
            factory.MakeWindowAssociation(form.Handle, WindowAssociationFlags.IgnoreAll);

            // Compile Vertex and Pixel shaders
            var vertexShaderByteCode = ShaderBytecode.CompileFromFile(Environment.SystemDirectory + "\\WindowsPowerShell\\v1.0\\MiniCube.fx", "VS", "vs_4_0");
            var vertexShader = new VertexShader(device, vertexShaderByteCode);

            var pixelShaderByteCode = ShaderBytecode.CompileFromFile(Environment.SystemDirectory + "\\WindowsPowerShell\\v1.0\\MiniCube.fx", "PS", "ps_4_0");
            var pixelShader = new PixelShader(device, pixelShaderByteCode);

            var signature = ShaderSignature.GetInputSignature(vertexShaderByteCode);
            // Layout from VertexShader input signature
            var layout = new InputLayout(device, signature, new[]
                    {
                        new InputElement("POSITION", 0, Format.R32G32B32A32_Float, 0, 0),
                        new InputElement("COLOR", 0, Format.R32G32B32A32_Float, 16, 0)
                    });

            // Instantiate Vertex buiffer from vertex data
            var vertices = Buffer.Create(device, BindFlags.VertexBuffer, new[]
                                  {
                                      new Vector4(-1.0f, -1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f), // Front
                                      new Vector4(-1.0f,  1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f,  1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f),
                                      new Vector4(-1.0f, -1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f,  1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f, -1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 0.0f, 1.0f),

                                      new Vector4(-1.0f, -1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f), // BACK
                                      new Vector4( 1.0f,  1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4(-1.0f,  1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4(-1.0f, -1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f, -1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f,  1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 0.0f, 1.0f),

                                      new Vector4(-1.0f, 1.0f, -1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f), // Top
                                      new Vector4(-1.0f, 1.0f,  1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f, 1.0f,  1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4(-1.0f, 1.0f, -1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f, 1.0f,  1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f, 1.0f, -1.0f,  1.0f), new Vector4(0.0f, 0.0f, 1.0f, 1.0f),

                                      new Vector4(-1.0f,-1.0f, -1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f), // Bottom
                                      new Vector4( 1.0f,-1.0f,  1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4(-1.0f,-1.0f,  1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4(-1.0f,-1.0f, -1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f,-1.0f, -1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f),
                                      new Vector4( 1.0f,-1.0f,  1.0f,  1.0f), new Vector4(1.0f, 1.0f, 0.0f, 1.0f),

                                      new Vector4(-1.0f, -1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f), // Left
                                      new Vector4(-1.0f, -1.0f,  1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4(-1.0f,  1.0f,  1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4(-1.0f, -1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4(-1.0f,  1.0f,  1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f),
                                      new Vector4(-1.0f,  1.0f, -1.0f, 1.0f), new Vector4(1.0f, 0.0f, 1.0f, 1.0f),

                                      new Vector4( 1.0f, -1.0f, -1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f), // Right
                                      new Vector4( 1.0f,  1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f, -1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f, -1.0f, -1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f,  1.0f, -1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f),
                                      new Vector4( 1.0f,  1.0f,  1.0f, 1.0f), new Vector4(0.0f, 1.0f, 1.0f, 1.0f),
                            });

            // Create Constant Buffer
            var contantBuffer = new Buffer(device, Utilities.SizeOf<Matrix>(), ResourceUsage.Default, BindFlags.ConstantBuffer, CpuAccessFlags.None, ResourceOptionFlags.None, 0);

            // Prepare All the stages
            context.InputAssembler.InputLayout = layout;
            context.InputAssembler.PrimitiveTopology = PrimitiveTopology.TriangleList;
            context.InputAssembler.SetVertexBuffers(0, new VertexBufferBinding(vertices, Utilities.SizeOf<Vector4>() * 2, 0));
            context.VertexShader.SetConstantBuffer(0, contantBuffer);
            context.VertexShader.Set(vertexShader);
            context.PixelShader.Set(pixelShader);

            // Prepare matrices
            var view = Matrix.LookAtLH(new Vector3(0, 0, -5), new Vector3(0, 0, 0), Vector3.UnitY);
            Matrix proj = Matrix.Identity;

            // Use clock
            var clock = new Stopwatch();
            clock.Start();

            // Declare texture for rendering
            bool userResized = true;
            Texture2D backBuffer = null;
            RenderTargetView renderView = null;
            Texture2D depthBuffer = null;
            DepthStencilView depthView = null;

            // Setup handler on resize form
            form.UserResized += (sender, args) => userResized = true;

            // Setup full screen mode change F5 (Full) F4 (Window)
            form.KeyUp += (sender, args) =>
                {
                    if (args.KeyCode == Keys.F5)
                        swapChain.SetFullscreenState(true, null);
                    else if (args.KeyCode == Keys.F4)
                        swapChain.SetFullscreenState(false, null);
                    else if (args.KeyCode == Keys.Escape)
                        form.Close();
                };

            // Main loop
            RenderLoop.Run(form, () =>
            {
                // If Form resized
                if (userResized)
                {
                    // Dispose all previous allocated resources
                    Utilities.Dispose(ref backBuffer);
                    Utilities.Dispose(ref renderView);
                    Utilities.Dispose(ref depthBuffer);
                    Utilities.Dispose(ref depthView);

                    // Resize the backbuffer
                    swapChain.ResizeBuffers(desc.BufferCount, form.ClientSize.Width, form.ClientSize.Height, Format.Unknown, SwapChainFlags.None);

                    // Get the backbuffer from the swapchain
                    backBuffer = Texture2D.FromSwapChain<Texture2D>(swapChain, 0);

                    // Renderview on the backbuffer
                    renderView = new RenderTargetView(device, backBuffer);

                    // Create the depth buffer
                    depthBuffer = new Texture2D(device, new Texture2DDescription()
                    {
                        Format = Format.D32_Float_S8X24_UInt,
                        ArraySize = 1,
                        MipLevels = 1,
                        Width = form.ClientSize.Width,
                        Height = form.ClientSize.Height,
                        SampleDescription = new SampleDescription(1, 0),
                        Usage = ResourceUsage.Default,
                        BindFlags = BindFlags.DepthStencil,
                        CpuAccessFlags = CpuAccessFlags.None,
                        OptionFlags = ResourceOptionFlags.None
                    });

                    // Create the depth buffer view
                    depthView = new DepthStencilView(device, depthBuffer);

                    // Setup targets and viewport for rendering
                    context.Rasterizer.SetViewport(new Viewport(0, 0, form.ClientSize.Width, form.ClientSize.Height, 0.0f, 1.0f));
                    context.OutputMerger.SetTargets(depthView, renderView);

                    // Setup new projection matrix with correct aspect ratio
                    proj = Matrix.PerspectiveFovLH((float)Math.PI / 4.0f, form.ClientSize.Width / (float)form.ClientSize.Height, 0.1f, 100.0f);

                    // We are done resizing
                    userResized = false;
                }

                var time = clock.ElapsedMilliseconds / 400.0f;

                var viewProj = Matrix.Multiply(view, proj);

                // Clear views
                context.ClearDepthStencilView(depthView, DepthStencilClearFlags.Depth, 1.0f, 0);
                context.ClearRenderTargetView(renderView, Color.Black);

                // Update WorldViewProj Matrix
                var worldViewProj = Matrix.RotationX(time) * Matrix.RotationY(time * 2) * Matrix.RotationZ(time * .7f) * viewProj;
                worldViewProj.Transpose();
                context.UpdateSubresource(ref worldViewProj, contantBuffer);

                // Draw the cube
                context.Draw(36, 0);

                // Present!
                swapChain.Present(0, PresentFlags.None);
            });

            // Release all resources
            signature.Dispose();
            vertexShaderByteCode.Dispose();
            vertexShader.Dispose();
            pixelShaderByteCode.Dispose();
            pixelShader.Dispose();
            vertices.Dispose();
            layout.Dispose();
            contantBuffer.Dispose();
            depthBuffer.Dispose();
            depthView.Dispose();
            renderView.Dispose();
            backBuffer.Dispose();
            context.ClearState();
            context.Flush();
            device.Dispose();
            context.Dispose();
            swapChain.Dispose();
            factory.Dispose();
        }
    }
}
'@ -IgnoreWarnings -WarningAction Continue -ReferencedAssemblies System.Runtime.Extensions,System,SharpDX,SharpDX.Direct3D11,SharpDX.D3DCompiler,SharpDX.DXGI,SharpDX.Mathematics,SharpDX.Desktop,System.Windows.Forms,System.Diagnostics.Tools,System.ComponentModel.Primitives,mscorlib,System.Drawing.Primitives,System.Threading.Thread

    $env:DXVK_HUD="fps,memory"

    [MiniCube5.Program]::new().Main()
}

function func_cef2
{
$dldir = "cef"

New-ItemProperty -Path 'HKCU:\\Software\\Wine\\AppDefaults\\pwsh.exe\\DllOverrides' -force -Name 'dwmapi' -Value 'builtin' -PropertyType 'String'

w_download_to $dldir "https://www.nuget.org/api/v2/package/CefSharp.Common/102.0.90" "CefSharp.Common_102.0.90.nupkg"

w_download_to $dldir "https://www.nuget.org/api/v2/package/CefSharp.Wpf/102.0.90" "CefSharp.Wpf_102.0.90.nupkg"

w_download_to $dldir "https://www.nuget.org/api/v2/package/CefSharp.WinForms/102.0.90" "CefSharp.WinForms_102.0.90.nupkg"

w_download_to $dldir "https://www.nuget.org/api/v2/package/cef.redist.x64/102.0.9" "cef.redist.x64_102.0.9.nupkg"





7z e $cachedir\\$dldir\\cef.redist.x64_102.0.9.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" -y


7z e $cachedir\\$dldir\\CefSharp.Common_102.0.90.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" lib/net452/*.dll -y 


7z e $cachedir\\$dldir\\CefSharp.Common_102.0.90.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" CefSharp/x64/*.dll -y 

7z e $cachedir\\$dldir\\CefSharp.Common_102.0.90.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" CefSharp/x64/*.exe -y 

7z e $cachedir\\$dldir\\CefSharp.Wpf_102.0.90.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" lib/net452/*.dll -y 


7z e $cachedir\\$dldir\\CefSharp.WinForms_102.0.90.nupkg "-o$env:systemroot\\system32\\WindowsPowerShell\\v1.0" lib/net452/*.dll -y 





#https://www.nuget.org/api/v2/package/CefSharp.Common/102.0.90

#https://www.nuget.org/api/v2/package/CefSharp.Wpf/102.0.90

#https://www.nuget.org/api/v2/package/CefSharp.WinForms/102.0.90


#https://www.nuget.org/api/v2/package/cef.redist.x64/102.0.9

Add-Type -Path $env:SystemRoot\Microsoft.NET\Framework64\v4.0.30319\System.ServiceModel.dll



Add-Type -Path "$env:SystemRoot\system32\WindowsPowerShell\v1.0\CefSharp.Core.dll"
Add-Type -Path "$env:SystemRoot\system32\WindowsPowerShell\v1.0\\CefSharp.WinForms.dll"
Add-Type -Path "$env:SystemRoot\system32\WindowsPowerShell\v1.0\\CefSharp.dll"

Add-Type -AssemblyName System.Windows.Forms

# WinForm Setup
$mainForm = New-Object System.Windows.Forms.Form
#$mainForm.Font = "Comic Sans MS,9"
$mainForm.ForeColor = [System.Drawing.Color]::White
$mainForm.BackColor = [System.Drawing.Color]::DarkSlateBlue
$mainForm.Text = "CefSharp"
$mainForm.Width = 960
$mainForm.Height = 700

[CefSharp.WinForms.ChromiumWebBrowser] $browser = New-Object CefSharp.WinForms.ChromiumWebBrowser "www.google.com"
$mainForm.Controls.Add($browser)

[void] $mainForm.ShowDialog()


if(1) {

    Add-Type -Path "$env:SystemRoot\system32\WindowsPowerShell\v1.0\\CefSharp.Wpf.dll"

    #Add-Type -AssemblyName System.Windows.Forms

    Add-Type -AssemblyName PresentationFramework

    [xml]$xaml = @'
    <Window
            xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
            xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
            xmlns:local="clr-namespace:WebBrowserTest"
            xmlns:cef="clr-namespace:CefSharp.Wpf;assembly=CefSharp.Wpf"
            Title="test" Height="480" Width="640">
        <Grid>
            <cef:ChromiumWebBrowser Address="https://www.google.co.jp" />
        </Grid>
    </Window>
'@

    $reader = New-Object System.Xml.XmlNodeReader $xaml
    $frame = [System.Windows.Markup.XamlReader]::Load($reader)

    $frame.ShowDialog()
    }
}

function func_glxgears2
{
<# adapted from https://raw.githubusercontent.com/CalvinHartwell/windows-glxgears/master/glxgears/main.cpp 

/*
 * Copyright (C) 1999-2001  Brian Paul   All Rights Reserved.
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included
 * in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
 * OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
 * BRIAN PAUL BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
 * AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
 * CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 */
/* $XFree86: xc/programs/glxgears/glxgears.c,v 1.3tsi Exp $ */

/*
 * This is a port of the infamous "gears" demo to straight GLX (i.e. no GLUT)
 * Port by Brian Paul  23 March 2001
 *
 * Command line options:
 *    -info      print GL implementation information
 *
 */

/* Modified from X11/GLX to Win32/WGL by Ben Skeggs 25th October 2004 */

/* Modified to compile in Visual Studio 2012 by Calvin Hartwell 28th February 2013 */ 

 // Compile: x86_64-w64-mingw32-gcc -Oz -fno-asynchronous-unwind-tables  -Wall -Wextra -mno-stack-arg-probe -nostartfiles   -Wl,-gc-sections  -fno-builtin-{sin,cos}{,f}  untitled.c -nostdlib -lucrtbase -lkernel32 -lopengl32 -lgdi32 -luser32 -lglu32 -s -o glxgears.exe && strip -R .reloc  glxgears.exe

#include <windows.h>
#include <GL/gl.h>
#include <GL/wgl.h>

// Removed out-dated un-required WGL header file 

#include <math.h>
#include <stdlib.h>

#include <string.h>
#include <ctype.h>
#include <math.h>

/* XXX this probably isn't very portable */
#include <time.h>

typedef struct FILE FILE;
#undef stdin
#undef stdout
#undef stderr
//__declspec(dllimport)
extern __declspec(dllimport) FILE* __cdecl __acrt_iob_func(unsigned);
#define stdin  (__acrt_iob_func(0))
#define stdout (__acrt_iob_func(1))
#define stderr (__acrt_iob_func(2))

__declspec(dllimport)  int __cdecl __stdio_common_vfprintf(long long, FILE*, char const* , int, va_list);

int printf(const char * format, ...)
{
	int ret;
	va_list vl;
	va_start(vl, format);
	ret = __stdio_common_vfprintf(0, stdout, format, 0, vl);
	va_end(vl);
	return ret;
}

#ifndef M_PI
#define M_PI 3.14159265
#endif /* !M_PI */

/* Turn a NULL pointer string into an empty string */
#define NULLSTR(x) (((x)!=NULL)?(x):(""))
//#define Log(x) { if(verbose) printf x; }

#define Bool int
#define False 0
#define True 1

#if 1
/* wgl extensions */
PFNWGLSWAPINTERVALEXTPROC wglSwapIntervalEXT = 0;
#endif

/* Global vars */
static HDC hDC;
static HGLRC hRC;
static HWND hWnd;
static HINSTANCE hInst;
static RECT winrect;

static GLfloat view_rotx = 20.0, view_roty = 30.0, view_rotz = 0.0;
static GLint gear1, gear2, gear3;
static GLfloat angle = 0.0;

/* return current time (in seconds) */
static int current_time(void) {
	return (int)time(NULL);
}

/*
 *
 *  Draw a gear wheel.  You'll probably want to call this function when
 *  building a display list since we do a lot of trig here.
 *
 *  Input:  inner_radius - radius of hole at center
 *          outer_radius - radius at center of teeth
 *          width - width of gear
 *          teeth - number of teeth
 *          tooth_depth - depth of tooth
 */
static void
gear(GLfloat inner_radius, GLfloat outer_radius, GLfloat width,
     GLint teeth, GLfloat tooth_depth)
{
   GLint i;
   GLfloat r0, r1, r2;
   GLfloat angle, da;
   GLfloat u, v, len;

   r0 = inner_radius;
   r1 = outer_radius - tooth_depth / 2.0;
   r2 = outer_radius + tooth_depth / 2.0;

   da = 2.0 * M_PI / teeth / 4.0;

   glShadeModel(GL_FLAT);

   glNormal3f(0.0, 0.0, 1.0);

   /* draw front face */
   glBegin(GL_QUAD_STRIP);
   for (i = 0; i <= teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;
      glVertex3f(r0 * cos(angle), r0 * sin(angle), width * 0.5);
      glVertex3f(r1 * cos(angle), r1 * sin(angle), width * 0.5);
      if (i < teeth) {
	 glVertex3f(r0 * cos(angle), r0 * sin(angle), width * 0.5);
	 glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		    width * 0.5);
      }
   }
   glEnd();

   /* draw front sides of teeth */
   glBegin(GL_QUADS);
   da = 2.0 * M_PI / teeth / 4.0;
   for (i = 0; i < teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;

      glVertex3f(r1 * cos(angle), r1 * sin(angle), width * 0.5);
      glVertex3f(r2 * cos(angle + da), r2 * sin(angle + da), width * 0.5);
      glVertex3f(r2 * cos(angle + 2 * da), r2 * sin(angle + 2 * da),
		 width * 0.5);
      glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		 width * 0.5);
   }
   glEnd();

   glNormal3f(0.0, 0.0, -1.0);

   /* draw back face */
   glBegin(GL_QUAD_STRIP);
   for (i = 0; i <= teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;
      glVertex3f(r1 * cos(angle), r1 * sin(angle), -width * 0.5);
      glVertex3f(r0 * cos(angle), r0 * sin(angle), -width * 0.5);
      if (i < teeth) {
	 glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		    -width * 0.5);
	 glVertex3f(r0 * cos(angle), r0 * sin(angle), -width * 0.5);
      }
   }
   glEnd();

   /* draw back sides of teeth */
   glBegin(GL_QUADS);
   da = 2.0 * M_PI / teeth / 4.0;
   for (i = 0; i < teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;

      glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		 -width * 0.5);
      glVertex3f(r2 * cos(angle + 2 * da), r2 * sin(angle + 2 * da),
		 -width * 0.5);
      glVertex3f(r2 * cos(angle + da), r2 * sin(angle + da), -width * 0.5);
      glVertex3f(r1 * cos(angle), r1 * sin(angle), -width * 0.5);
   }
   glEnd();

   /* draw outward faces of teeth */
   glBegin(GL_QUAD_STRIP);
   for (i = 0; i < teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;

      glVertex3f(r1 * cos(angle), r1 * sin(angle), width * 0.5);
      glVertex3f(r1 * cos(angle), r1 * sin(angle), -width * 0.5);
      u = r2 * cos(angle + da) - r1 * cos(angle);
      v = r2 * sin(angle + da) - r1 * sin(angle);
      len = sqrt(u * u + v * v);
      u /= len;
      v /= len;
      glNormal3f(v, -u, 0.0);
      glVertex3f(r2 * cos(angle + da), r2 * sin(angle + da), width * 0.5);
      glVertex3f(r2 * cos(angle + da), r2 * sin(angle + da), -width * 0.5);
      glNormal3f(cos(angle), sin(angle), 0.0);
      glVertex3f(r2 * cos(angle + 2 * da), r2 * sin(angle + 2 * da),
		 width * 0.5);
      glVertex3f(r2 * cos(angle + 2 * da), r2 * sin(angle + 2 * da),
		 -width * 0.5);
      u = r1 * cos(angle + 3 * da) - r2 * cos(angle + 2 * da);
      v = r1 * sin(angle + 3 * da) - r2 * sin(angle + 2 * da);
      glNormal3f(v, -u, 0.0);
      glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		 width * 0.5);
      glVertex3f(r1 * cos(angle + 3 * da), r1 * sin(angle + 3 * da),
		 -width * 0.5);
      glNormal3f(cos(angle), sin(angle), 0.0);
   }

   // VS2012 could not use cos & sin with integers, have to cast to double
   glVertex3f(r1 * cos((double)0), r1 * sin((double)0), width * 0.5);
   glVertex3f(r1 * cos((double)0), r1 * sin((double)0), -width * 0.5);

   glEnd();

   glShadeModel(GL_SMOOTH);

   /* draw inside radius cylinder */
   glBegin(GL_QUAD_STRIP);
   for (i = 0; i <= teeth; i++) {
      angle = i * 2.0 * M_PI / teeth;
      glNormal3f(-cos(angle), -sin(angle), 0.0);
      glVertex3f(r0 * cos(angle), r0 * sin(angle), -width * 0.5);
      glVertex3f(r0 * cos(angle), r0 * sin(angle), width * 0.5);
   }
   glEnd();
}


static void
draw(void)
{
   glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

   glPushMatrix();
   glRotatef(view_rotx, 1.0, 0.0, 0.0);
   glRotatef(view_roty, 0.0, 1.0, 0.0);
   glRotatef(view_rotz, 0.0, 0.0, 1.0);

   glPushMatrix();
   glTranslatef(-3.0, -2.0, 0.0);
   glRotatef(angle, 0.0, 0.0, 1.0);
   glCallList(gear1);
   glPopMatrix();

   glPushMatrix();
   glTranslatef(3.1, -2.0, 0.0);
   glRotatef(-2.0 * angle - 9.0, 0.0, 0.0, 1.0);
   glCallList(gear2);
   glPopMatrix();

   glPushMatrix();
   glTranslatef(-3.1, 4.2, 0.0);
   glRotatef(-2.0 * angle - 25.0, 0.0, 0.0, 1.0);
   glCallList(gear3);
   glPopMatrix();

   glPopMatrix();
}


/* new window size or exposure */
static void
reshape(int width, int height)
{
   GLfloat h = (GLfloat) height / (GLfloat) width;

   glViewport(0, 0, (GLint) width, (GLint) height);
   glMatrixMode(GL_PROJECTION);
   glLoadIdentity();
   glFrustum(-1.0, 1.0, -h, h, 5.0, 60.0);
   glMatrixMode(GL_MODELVIEW);
   glLoadIdentity();
   glTranslatef(0.0, 0.0, -40.0);
}


static void
init(void)
{
   static GLfloat pos[4] = { 5.0, 5.0, 10.0, 0.0 };
   static GLfloat red[4] = { 0.8, 0.1, 0.0, 1.0 };
   static GLfloat green[4] = { 0.0, 0.8, 0.2, 1.0 };
   static GLfloat blue[4] = { 0.2, 0.2, 1.0, 1.0 };

   glLightfv(GL_LIGHT0, GL_POSITION, pos);
   glEnable(GL_CULL_FACE);
   glEnable(GL_LIGHTING);
   glEnable(GL_LIGHT0);
   glEnable(GL_DEPTH_TEST);

   /* make the gears */
   gear1 = glGenLists(1);
   glNewList(gear1, GL_COMPILE);
   glMaterialfv(GL_FRONT, GL_AMBIENT_AND_DIFFUSE, red);
   gear(1.0, 4.0, 1.0, 20, 0.7);
   glEndList();

   gear2 = glGenLists(1);
   glNewList(gear2, GL_COMPILE);
   glMaterialfv(GL_FRONT, GL_AMBIENT_AND_DIFFUSE, green);
   gear(0.5, 2.0, 2.0, 10, 0.7);
   glEndList();

   gear3 = glGenLists(1);
   glNewList(gear3, GL_COMPILE);
   glMaterialfv(GL_FRONT, GL_AMBIENT_AND_DIFFUSE, blue);
   gear(1.3, 2.0, 0.5, 10, 0.7);
   glEndList();

   glEnable(GL_NORMALIZE);
}

LRESULT CALLBACK WndProc(HWND hWnd, UINT uMsg, WPARAM wParam, LPARAM lParam) {
	switch (uMsg) {
	case WM_CLOSE:
		PostQuitMessage(0);
		return 0;
	case WM_SIZE:
		reshape(LOWORD(lParam), HIWORD(lParam));
		return 0;
	case WM_KEYDOWN:
		if (wParam == VK_LEFT)
			view_roty += 5.0;
		else if (wParam == VK_RIGHT)
			view_roty -= 5.0;
		else if (wParam == VK_UP)
			view_rotx += 5.0;
		else if (wParam == VK_DOWN)
			view_rotx -= 5.0;
		else if (wParam == VK_ESCAPE)
			PostQuitMessage(0);
		return 0;
	}

	return DefWindowProc(hWnd, uMsg, wParam, lParam);
}

/*
 * Create an RGB, double-buffered window.
 * Return the window and context handles.
 */
static void make_window(const char *name, int x, int y, int width, int height) {
	GLuint PixelFormat;
	WNDCLASS wc;
	DWORD dwExStyle, dwStyle;
	static PIXELFORMATDESCRIPTOR pfd = {
		sizeof(PIXELFORMATDESCRIPTOR),
		1,
		PFD_DRAW_TO_WINDOW | PFD_SUPPORT_OPENGL | PFD_DOUBLEBUFFER,
		PFD_TYPE_RGBA,
		24,
		0, 0, 0, 0, 0, 0,
		0,
		0,
		0,
		0, 0, 0, 0,
		16,
		0,
		0,
		PFD_MAIN_PLANE,
		0,
		0, 0, 0
	};

	winrect.left = (long)0;
	winrect.right = (long)width;
	winrect.top = (long) 0;
	winrect.bottom = (long)height;

	hInst = GetModuleHandle(NULL);
	wc.style = CS_HREDRAW | CS_VREDRAW | CS_OWNDC;
	wc.lpfnWndProc = (WNDPROC)WndProc;
	wc.cbClsExtra = 0;
	wc.cbWndExtra = 0;
	wc.hInstance = hInst;
	wc.hIcon = LoadIcon(NULL, IDI_WINLOGO);
	wc.hCursor = LoadCursor(NULL, IDC_ARROW);
	wc.hbrBackground = NULL;
	wc.lpszMenuName = NULL;
	wc.lpszClassName = name;
	if (!RegisterClass(&wc)) {
	;//	printf("failed to register class\n");
		exit(0);
	}

	dwExStyle = WS_EX_APPWINDOW | WS_EX_WINDOWEDGE;
	dwStyle = WS_OVERLAPPEDWINDOW;
	AdjustWindowRectEx(&winrect, dwStyle, False, dwExStyle);

	if (!(hWnd = CreateWindowEx(dwExStyle, name, name,
		WS_CLIPSIBLINGS | WS_CLIPCHILDREN | dwStyle, 0, 0,
		winrect.right - winrect.left, winrect.bottom - winrect.top,
		NULL, NULL, hInst, NULL))) {
		;//printf("failed to create window\n");
		exit(0);
	}

	if (!(hDC = GetDC(hWnd)) ||
		!(PixelFormat = ChoosePixelFormat(hDC, &pfd)) ||
		!(SetPixelFormat(hDC, PixelFormat, &pfd)) ||
		!(hRC = wglCreateContext(hDC)) ||
		!(wglMakeCurrent(hDC, hRC))) {
		;//printf("failed to initialise opengl\n");
		exit(0);
	}

	ShowWindow(hWnd, SW_SHOW);
	SetForegroundWindow(hWnd);
	SetFocus(hWnd);
}


static void event_loop() {
	MSG msg;
	int t, t0 = current_time();
	int frames = 0;

	while(1) {
		if (PeekMessage(&msg, NULL, 0, 0, PM_REMOVE)) {
			if (msg.message == WM_QUIT) break;;
			TranslateMessage(&msg);
			DispatchMessage(&msg);
		}

		angle += 2.0;
		draw();
		SwapBuffers(hDC);

		/* calc framerate */
		t = current_time();
		frames++;
		if (t - t0 >= 5.0) {
			GLfloat s = t - t0;
			GLfloat fps = frames / s;
			printf("%d frames in %3.1f seconds = %6.3f FPS\n", frames, s, fps);
	 		t0 = t;
			frames = 0;
		}
	}
}

int
 mainCRTStartup()
{
	make_window("glxgears", 0, 0, 500, 500);
	reshape(500, 500);

/* force vsync off */
#if 1
	wglSwapIntervalEXT = wglGetProcAddress("wglSwapIntervalEXT");
	if (!wglSwapIntervalEXT) {
		;//printf("warning: wglSwapIntervalEXT missing, cannot force vsync off\n");
	} else if (!wglSwapIntervalEXT(0)) {
		;//printf("warning: failed to force vsync off, it may still be on\n");
	}
#endif

      printf("GL_RENDERER   = %s\n", (char *) glGetString(GL_RENDERER));
      printf("GL_VERSION    = %s\n", (char *) glGetString(GL_VERSION));
      printf("GL_VENDOR     = %s\n", (char *) glGetString(GL_VENDOR));
      printf("GL_EXTENSIONS = %s\n", (char *) glGetString(GL_EXTENSIONS));

   init();

   event_loop();

/* cleanup */
	wglMakeCurrent (NULL, NULL);
	wglDeleteContext (hRC);
	ReleaseDC (hWnd, hDC);

	return EXIT_SUCCESS;
}
#>

<#generated this base64 string in linux: 'cat glxgears.exe | base64 -w 120 ' #>

$glxgears ='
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'

[IO.File]::WriteAllBytes("$env:Temp\glxgears.exe", [System.Convert]::FromBase64String($glxgears))

& $env:Temp\glxgears.exe
}


function func_access_winrt_from_powershell2
{

func_wine_wintypes |out-null
func_winmetadata |out-null
func_ps51 |out-null 

 ps51.exe  {

$addType = [Windows.System.Profile.SystemManufacturers.SmbiosInformation, Windows.System.Profile.SystemManufacturers, ContentType=WindowsRuntime]

$Serialnumber = [Windows.System.Profile.SystemManufacturers.SmbiosInformation]::SerialNumber 

Write-Host ' '
Write-Host Reported serialNumber via class [Windows.System.Profile.SystemManufacturers.SmbiosInformation] is: $Serialnumber }
Write-Host ' '
}

function func_vanara2
{
    $wc = New-Object System.Net.WebClient

    if (![System.IO.File]::Exists(  [IO.Path]::Combine($env:Temp,"vanara.core.4.0.5.nupkg")  )) {
        $wc.DownloadFile('https://globalcdn.nuget.org/packages/vanara.core.4.0.5.nupkg', "$env:Temp\vanara.core.4.0.5.nupkg")
    } 

    7z e "$env:Temp\vanara.core.4.0.5.nupkg" "-o$env:ProgramFiles\Powershell\7\modules\vanara" "lib/netstandard2.0/Vanara.Core.dll" -y
      
@'
    @{

    # Version number of this module.
    ModuleVersion = '0.0.1'

    # Assemblies that must be loaded prior to importing this module
    RequiredAssemblies = @("$env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.Core.dll" 
'@  |Out-File $env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.psd1 -Force
    
    foreach( $i in '.ntdll', '.shared', '.kernel32', '.gdi32', '.user32', '.shell32', '.comctl32', '.d3dcompiler' , '.dxgi'<# vanara #> )
    {
        if (![System.IO.File]::Exists(  [IO.Path]::Combine($env:Temp,"vanara.pinvoke$i.4.0.5.nupkg")  )) {
            $wc.DownloadFile("https://globalcdn.nuget.org/packages/vanara.pinvoke$i.4.0.5.nupkg", "$env:Temp\vanara.pinvoke$i.4.0.5.nupkg")
        } 

        7z e "$env:Temp\vanara.pinvoke$i.4.0.5.nupkg" "-o$env:ProgramFiles\Powershell\7\modules\vanara" "lib/netstandard2.0/Vanara.PInvoke$i.dll" -y 
        "    `"`$env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.PInvoke$i.dll`"" |Out-File  $env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.psd1 -Append
    }
        
    "function Vanara { }" |Out-File $env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.psm1 -Force
    "    )`n    }"        |Out-File  $env:ProgramFiles\Powershell\7\Modules\Vanara\Vanara.psd1 -Append


    Import-Module Vanara
    [Vanara.PInvoke.User32]::MessageBox([Vanara.PInvoke.HWND]::NULL,'Vanara Install completed','Message','MB_ICONEXCLAMATION')
}

function func_Get-PEHeader2
{
$script = @'
<#
.SYNOPSIS

Parses and outputs the PE header of a process in memory or a PE file on disk.

PowerSploit Function: Get-PEHeader
Author: Matthew Graeber (@mattifestation)
License: BSD 3-Clause
Required Dependencies: None
Optional Dependencies: PETools.format.ps1xml

.DESCRIPTION

Get-PEHeader retrieves PE headers including imports and exports from either a file on disk or a module in memory. Get-PEHeader will operate on single PE header but you can also feed it the output of Get-ChildItem or Get-Process! Get-PEHeader works on both 32 and 64-bit modules.

.PARAMETER FilePath

Specifies the path to the portable executable file on disk

.PARAMETER ProcessID

Specifies the process ID.

.PARAMETER Module

The name of the module. This parameter is typically only used in pipeline expressions

.PARAMETER ModuleBaseAddress

The base address of the module

.PARAMETER GetSectionData

Retrieves raw section data.

.OUTPUTS

System.Object

Returns a custom object consisting of the following: compile time, section headers, module name, DOS header, imports, exports, file header, optional header, and PE signature.

.EXAMPLE

C:\PS> Get-Process cmd | Get-PEHeader

Description
-----------
Returns the full PE headers of every loaded module in memory

.EXAMPLE

C:\PS> Get-ChildItem C:\Windows\*.exe | Get-PEHeader

Description
-----------
Returns the full PE headers of every exe in C:\Windows\

.EXAMPLE

C:\PS> Get-PEHeader C:\Windows\System32\kernel32.dll

Module : C:\Windows\System32\kernel32.dll
DOSHeader : PE+_IMAGE_DOS_HEADER
FileHeader : PE+_IMAGE_FILE_HEADER
OptionalHeader : PE+_IMAGE_OPTIONAL_HEADER32
SectionHeaders : {.text, .data, .rsrc, .reloc}
Imports : {@{Ordinal=; FunctionName=RtlUnwind; ModuleName=API-MS-Win-Core-RtlSupport-L1-1-0.
                 dll; VA=0x000CB630}, @{Ordinal=; FunctionName=RtlCaptureContext; ModuleName=API-MS
                 -Win-Core-RtlSupport-L1-1-0.dll; VA=0x000CB63C}, @{Ordinal=; FunctionName=RtlCaptu
                 reStackBackTrace; ModuleName=API-MS-Win-Core-RtlSupport-L1-1-0.dll; VA=0x000CB650}
                 , @{Ordinal=; FunctionName=NtCreateEvent; ModuleName=ntdll.dll; VA=0x000CB66C}...}
Exports : {@{ForwardedName=; FunctionName=lstrlenW; Ordinal=0x0552; VA=0x0F022708}, @{Forwar
                 dedName=; FunctionName=lstrlenA; Ordinal=0x0551; VA=0x0F026A23}, @{ForwardedName=;
                  FunctionName=lstrlen; Ordinal=0x0550; VA=0x0F026A23}, @{ForwardedName=; FunctionN
                 ame=lstrcpynW; Ordinal=0x054F; VA=0x0F04E54E}...}

.EXAMPLE

C:\PS> $Proc = Get-Process cmd
C:\PS> $Kernel32Base = ($Proc.Modules | Where-Object {$_.ModuleName -eq 'kernel32.dll'}).BaseAddress
C:\PS> Get-PEHeader -ProcessId $Proc.Id -ModuleBaseAddress $Kernel32Base

Module :
DOSHeader : PE+_IMAGE_DOS_HEADER
FileHeader : PE+_IMAGE_FILE_HEADER
OptionalHeader : PE+_IMAGE_OPTIONAL_HEADER32
SectionHeaders : {.text, .data, .rsrc, .reloc}
Imports : {@{Ordinal=; FunctionName=RtlUnwind; ModuleName=API-MS-Win-Core-RtlSupport-L1-1-0.
                 dll; VA=0x77B8B6D9}, @{Ordinal=; FunctionName=RtlCaptureContext; ModuleName=API-MS
                 -Win-Core-RtlSupport-L1-1-0.dll; VA=0x77B8B4CB}, @{Ordinal=; FunctionName=RtlCaptu
                 reStackBackTrace; ModuleName=API-MS-Win-Core-RtlSupport-L1-1-0.dll; VA=0x77B95277}
                 , @{Ordinal=; FunctionName=NtCreateEvent; ModuleName=ntdll.dll; VA=0x77B4FF54}...}
Exports : {@{ForwardedName=; FunctionName=lstrlenW; Ordinal=0x0552; VA=0x08221720}, @{Forwar
                 dedName=; FunctionName=lstrlenA; Ordinal=0x0551; VA=0x08225A3B}, @{ForwardedName=;
                  FunctionName=lstrlen; Ordinal=0x0550; VA=0x08225A3B}, @{ForwardedName=; FunctionN
                 ame=lstrcpynW; Ordinal=0x054F; VA=0x0824D566}...}

Description
-----------
A PE header is returned upon providing the module's base address. This technique would be useful for dumping the PE header of a rogue module that is invisible to Windows - e.g. a reflectively loaded meterpreter binary (metsrv.dll).

.NOTES

Be careful if you decide to specify a module base address. Get-PEHeader does not check for the existence of an MZ header. An MZ header is not a prerequisite for reflectively loading a module in memory. If you provide an address that is not an actual PE header, you could crash the process.

.LINK

http://www.exploit-monday.com/2012/07/get-peheader.html
#>

function Get-PEHeader {

    [CmdletBinding(DefaultParameterSetName = 'OnDisk')] Param (
        [Parameter(Position = 0, Mandatory = $True, ParameterSetName = 'OnDisk', ValueFromPipelineByPropertyName = $True)] [Alias('FullName')] [String[]] $FilePath,
        [Parameter(Position = 0, Mandatory = $True, ParameterSetName = 'InMemory', ValueFromPipelineByPropertyName = $True)] [Alias('Id')] [Int] $ProcessID,
        [Parameter(Position = 2, ParameterSetName = 'InMemory', ValueFromPipelineByPropertyName = $True)] [Alias('MainModule')] [Alias('Modules')] [System.Diagnostics.ProcessModule[]] $Module,
        [Parameter(Position = 1, ParameterSetName = 'InMemory')] [IntPtr] $ModuleBaseAddress,
        [Parameter()] [Switch] $GetSectionData
    )

PROCESS {
    
    switch ($PsCmdlet.ParameterSetName) {
        'OnDisk' {
        
            if ($FilePath.Length -gt 1) {
                foreach ($Path in $FilePath) { Get-PEHeader $Path }
            }
            
            if (!(Test-Path $FilePath)) {
                Write-Warning 'Invalid path or file does not exist.'
                return
            }
            
            $FilePath = Resolve-Path $FilePath
            
            if ($FilePath.GetType() -eq [System.Array]) {
                $ModuleName = $FilePath[0]
            } else {
                $ModuleName = $FilePath
            }
            
        }
        'InMemory' {
        
            if ($Module.Length -gt 1) {
                foreach ($Mod in $Module) {
                    $BaseAddr = $Mod.BaseAddress
                    Get-PEHeader -ProcessID $ProcessID -Module $Mod -ModuleBaseAddress $BaseAddr
                }
            }

            if (-not $ModuleBaseAddress) { return }
            
            if ($ProcessID -eq $PID) {
                Write-Warning 'You cannot parse the PE header of the current process. Open another instance of PowerShell.'
                return
            }
            
            if ($Module) {
                $ModuleName = $Module[0].FileName
            } else {
                $ModuleName = ''
            }
            
        }
    }
    
    try { [PE] | Out-Null } catch [Management.Automation.RuntimeException]
    {
        $code = @"
        using System;
        using System.Runtime.InteropServices;

        public class PE
        {
            [Flags]
            public enum IMAGE_DOS_SIGNATURE : ushort
            {
                DOS_SIGNATURE = 0x5A4D, // MZ
                OS2_SIGNATURE = 0x454E, // NE
                OS2_SIGNATURE_LE = 0x454C, // LE
                VXD_SIGNATURE = 0x454C, // LE
            }
        
            [Flags]
            public enum IMAGE_NT_SIGNATURE : uint
            {
                VALID_PE_SIGNATURE = 0x00004550 // PE00
            }
        
            [Flags]
            public enum IMAGE_FILE_MACHINE : ushort
            {
                UNKNOWN = 0,
                I386 = 0x014c, // Intel 386.
                R3000 = 0x0162, // MIPS little-endian =0x160 big-endian
                R4000 = 0x0166, // MIPS little-endian
                R10000 = 0x0168, // MIPS little-endian
                WCEMIPSV2 = 0x0169, // MIPS little-endian WCE v2
                ALPHA = 0x0184, // Alpha_AXP
                SH3 = 0x01a2, // SH3 little-endian
                SH3DSP = 0x01a3,
                SH3E = 0x01a4, // SH3E little-endian
                SH4 = 0x01a6, // SH4 little-endian
                SH5 = 0x01a8, // SH5
                ARM = 0x01c0, // ARM Little-Endian
                THUMB = 0x01c2,
                ARMNT = 0x01c4, // ARM Thumb-2 Little-Endian
                AM33 = 0x01d3,
                POWERPC = 0x01F0, // IBM PowerPC Little-Endian
                POWERPCFP = 0x01f1,
                IA64 = 0x0200, // Intel 64
                MIPS16 = 0x0266, // MIPS
                ALPHA64 = 0x0284, // ALPHA64
                MIPSFPU = 0x0366, // MIPS
                MIPSFPU16 = 0x0466, // MIPS
                AXP64 = ALPHA64,
                TRICORE = 0x0520, // Infineon
                CEF = 0x0CEF,
                EBC = 0x0EBC, // EFI public byte Code
                AMD64 = 0x8664, // AMD64 (K8)
                M32R = 0x9041, // M32R little-endian
                CEE = 0xC0EE
            }
        
            [Flags]
            public enum IMAGE_FILE_CHARACTERISTICS : ushort
            {
                IMAGE_RELOCS_STRIPPED = 0x0001, // Relocation info stripped from file.
                IMAGE_EXECUTABLE_IMAGE = 0x0002, // File is executable (i.e. no unresolved external references).
                IMAGE_LINE_NUMS_STRIPPED = 0x0004, // Line nunbers stripped from file.
                IMAGE_LOCAL_SYMS_STRIPPED = 0x0008, // Local symbols stripped from file.
                IMAGE_AGGRESIVE_WS_TRIM = 0x0010, // Agressively trim working set
                IMAGE_LARGE_ADDRESS_AWARE = 0x0020, // App can handle >2gb addresses
                IMAGE_REVERSED_LO = 0x0080, // public bytes of machine public ushort are reversed.
                IMAGE_32BIT_MACHINE = 0x0100, // 32 bit public ushort machine.
                IMAGE_DEBUG_STRIPPED = 0x0200, // Debugging info stripped from file in .DBG file
                IMAGE_REMOVABLE_RUN_FROM_SWAP = 0x0400, // If Image is on removable media =copy and run from the swap file.
                IMAGE_NET_RUN_FROM_SWAP = 0x0800, // If Image is on Net =copy and run from the swap file.
                IMAGE_SYSTEM = 0x1000, // System File.
                IMAGE_DLL = 0x2000, // File is a DLL.
                IMAGE_UP_SYSTEM_ONLY = 0x4000, // File should only be run on a UP machine
                IMAGE_REVERSED_HI = 0x8000 // public bytes of machine public ushort are reversed.
            }
        
            [Flags]
            public enum IMAGE_NT_OPTIONAL_HDR_MAGIC : ushort
            {
                PE32 = 0x10b,
                PE64 = 0x20b
            }
        
            [Flags]
            public enum IMAGE_SUBSYSTEM : ushort
            {
                UNKNOWN = 0, // Unknown subsystem.
                NATIVE = 1, // Image doesn't require a subsystem.
                WINDOWS_GUI = 2, // Image runs in the Windows GUI subsystem.
                WINDOWS_CUI = 3, // Image runs in the Windows character subsystem.
                OS2_CUI = 5, // image runs in the OS/2 character subsystem.
                POSIX_CUI = 7, // image runs in the Posix character subsystem.
                NATIVE_WINDOWS = 8, // image is a native Win9x driver.
                WINDOWS_CE_GUI = 9, // Image runs in the Windows CE subsystem.
                EFI_APPLICATION = 10,
                EFI_BOOT_SERVICE_DRIVER = 11,
                EFI_RUNTIME_DRIVER = 12,
                EFI_ROM = 13,
                XBOX = 14,
                WINDOWS_BOOT_APPLICATION = 16
            }
        
            [Flags]
            public enum IMAGE_DLLCHARACTERISTICS : ushort
            {
                DYNAMIC_BASE = 0x0040, // DLL can move.
                FORCE_INTEGRITY = 0x0080, // Code Integrity Image
                NX_COMPAT = 0x0100, // Image is NX compatible
                NO_ISOLATION = 0x0200, // Image understands isolation and doesn't want it
                NO_SEH = 0x0400, // Image does not use SEH. No SE handler may reside in this image
                NO_BIND = 0x0800, // Do not bind this image.
                WDM_DRIVER = 0x2000, // Driver uses WDM model
                TERMINAL_SERVER_AWARE = 0x8000
            }
        
            [Flags]
            public enum IMAGE_SCN : uint
            {
                TYPE_NO_PAD = 0x00000008, // Reserved.
                CNT_CODE = 0x00000020, // Section contains code.
                CNT_INITIALIZED_DATA = 0x00000040, // Section contains initialized data.
                CNT_UNINITIALIZED_DATA = 0x00000080, // Section contains uninitialized data.
                LNK_INFO = 0x00000200, // Section contains comments or some other type of information.
                LNK_REMOVE = 0x00000800, // Section contents will not become part of image.
                LNK_COMDAT = 0x00001000, // Section contents comdat.
                NO_DEFER_SPEC_EXC = 0x00004000, // Reset speculative exceptions handling bits in the TLB entries for this section.
                GPREL = 0x00008000, // Section content can be accessed relative to GP
                MEM_FARDATA = 0x00008000,
                MEM_PURGEABLE = 0x00020000,
                MEM_16BIT = 0x00020000,
                MEM_LOCKED = 0x00040000,
                MEM_PRELOAD = 0x00080000,
                ALIGN_1BYTES = 0x00100000,
                ALIGN_2BYTES = 0x00200000,
                ALIGN_4BYTES = 0x00300000,
                ALIGN_8BYTES = 0x00400000,
                ALIGN_16BYTES = 0x00500000, // Default alignment if no others are specified.
                ALIGN_32BYTES = 0x00600000,
                ALIGN_64BYTES = 0x00700000,
                ALIGN_128BYTES = 0x00800000,
                ALIGN_256BYTES = 0x00900000,
                ALIGN_512BYTES = 0x00A00000,
                ALIGN_1024BYTES = 0x00B00000,
                ALIGN_2048BYTES = 0x00C00000,
                ALIGN_4096BYTES = 0x00D00000,
                ALIGN_8192BYTES = 0x00E00000,
                ALIGN_MASK = 0x00F00000,
                LNK_NRELOC_OVFL = 0x01000000, // Section contains extended relocations.
                MEM_DISCARDABLE = 0x02000000, // Section can be discarded.
                MEM_NOT_CACHED = 0x04000000, // Section is not cachable.
                MEM_NOT_PAGED = 0x08000000, // Section is not pageable.
                MEM_SHARED = 0x10000000, // Section is shareable.
                MEM_EXECUTE = 0x20000000, // Section is executable.
                MEM_READ = 0x40000000, // Section is readable.
                MEM_WRITE = 0x80000000 // Section is writeable.
            }
    
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_DOS_HEADER
            {
                public IMAGE_DOS_SIGNATURE e_magic; // Magic number
                public ushort e_cblp; // public bytes on last page of file
                public ushort e_cp; // Pages in file
                public ushort e_crlc; // Relocations
                public ushort e_cparhdr; // Size of header in paragraphs
                public ushort e_minalloc; // Minimum extra paragraphs needed
                public ushort e_maxalloc; // Maximum extra paragraphs needed
                public ushort e_ss; // Initial (relative) SS value
                public ushort e_sp; // Initial SP value
                public ushort e_csum; // Checksum
                public ushort e_ip; // Initial IP value
                public ushort e_cs; // Initial (relative) CS value
                public ushort e_lfarlc; // File address of relocation table
                public ushort e_ovno; // Overlay number
                [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 8)]
                public string e_res; // This will contain 'Detours!' if patched in memory
                public ushort e_oemid; // OEM identifier (for e_oeminfo)
                public ushort e_oeminfo; // OEM information; e_oemid specific
                [MarshalAsAttribute(UnmanagedType.ByValArray, SizeConst=10)] // , ArraySubType=UnmanagedType.U4
                public ushort[] e_res2; // Reserved public ushorts
                public int e_lfanew; // File address of new exe header
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_FILE_HEADER
            {
                public IMAGE_FILE_MACHINE Machine;
                public ushort NumberOfSections;
                public uint TimeDateStamp;
                public uint PointerToSymbolTable;
                public uint NumberOfSymbols;
                public ushort SizeOfOptionalHeader;
                public IMAGE_FILE_CHARACTERISTICS Characteristics;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_NT_HEADERS32
            {
                public IMAGE_NT_SIGNATURE Signature;
                public _IMAGE_FILE_HEADER FileHeader;
                public _IMAGE_OPTIONAL_HEADER32 OptionalHeader;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_NT_HEADERS64
            {
                public IMAGE_NT_SIGNATURE Signature;
                public _IMAGE_FILE_HEADER FileHeader;
                public _IMAGE_OPTIONAL_HEADER64 OptionalHeader;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_OPTIONAL_HEADER32
            {
                public IMAGE_NT_OPTIONAL_HDR_MAGIC Magic;
                public byte MajorLinkerVersion;
                public byte MinorLinkerVersion;
                public uint SizeOfCode;
                public uint SizeOfInitializedData;
                public uint SizeOfUninitializedData;
                public uint AddressOfEntryPoint;
                public uint BaseOfCode;
                public uint BaseOfData;
                public uint ImageBase;
                public uint SectionAlignment;
                public uint FileAlignment;
                public ushort MajorOperatingSystemVersion;
                public ushort MinorOperatingSystemVersion;
                public ushort MajorImageVersion;
                public ushort MinorImageVersion;
                public ushort MajorSubsystemVersion;
                public ushort MinorSubsystemVersion;
                public uint Win32VersionValue;
                public uint SizeOfImage;
                public uint SizeOfHeaders;
                public uint CheckSum;
                public IMAGE_SUBSYSTEM Subsystem;
                public IMAGE_DLLCHARACTERISTICS DllCharacteristics;
                public uint SizeOfStackReserve;
                public uint SizeOfStackCommit;
                public uint SizeOfHeapReserve;
                public uint SizeOfHeapCommit;
                public uint LoaderFlags;
                public uint NumberOfRvaAndSizes;
                [MarshalAsAttribute(UnmanagedType.ByValArray, SizeConst=16)]
                public _IMAGE_DATA_DIRECTORY[] DataDirectory;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_OPTIONAL_HEADER64
            {
                public IMAGE_NT_OPTIONAL_HDR_MAGIC Magic;
                public byte MajorLinkerVersion;
                public byte MinorLinkerVersion;
                public uint SizeOfCode;
                public uint SizeOfInitializedData;
                public uint SizeOfUninitializedData;
                public uint AddressOfEntryPoint;
                public uint BaseOfCode;
                public ulong ImageBase;
                public uint SectionAlignment;
                public uint FileAlignment;
                public ushort MajorOperatingSystemVersion;
                public ushort MinorOperatingSystemVersion;
                public ushort MajorImageVersion;
                public ushort MinorImageVersion;
                public ushort MajorSubsystemVersion;
                public ushort MinorSubsystemVersion;
                public uint Win32VersionValue;
                public uint SizeOfImage;
                public uint SizeOfHeaders;
                public uint CheckSum;
                public IMAGE_SUBSYSTEM Subsystem;
                public IMAGE_DLLCHARACTERISTICS DllCharacteristics;
                public ulong SizeOfStackReserve;
                public ulong SizeOfStackCommit;
                public ulong SizeOfHeapReserve;
                public ulong SizeOfHeapCommit;
                public uint LoaderFlags;
                public uint NumberOfRvaAndSizes;
                [MarshalAsAttribute(UnmanagedType.ByValArray, SizeConst=16)]
                public _IMAGE_DATA_DIRECTORY[] DataDirectory;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_DATA_DIRECTORY
            {
                public uint VirtualAddress;
                public uint Size;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_EXPORT_DIRECTORY
            {
                public uint Characteristics;
                public uint TimeDateStamp;
                public ushort MajorVersion;
                public ushort MinorVersion;
                public uint Name;
                public uint Base;
                public uint NumberOfFunctions;
                public uint NumberOfNames;
                public uint AddressOfFunctions; // RVA from base of image
                public uint AddressOfNames; // RVA from base of image
                public uint AddressOfNameOrdinals; // RVA from base of image
            }
       
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_SECTION_HEADER
            {
                [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 8)]
                public string Name;
                public uint VirtualSize;
                public uint VirtualAddress;
                public uint SizeOfRawData;
                public uint PointerToRawData;
                public uint PointerToRelocations;
                public uint PointerToLinenumbers;
                public ushort NumberOfRelocations;
                public ushort NumberOfLinenumbers;
                public IMAGE_SCN Characteristics;
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_IMPORT_DESCRIPTOR
            {
                public uint OriginalFirstThunk; // RVA to original unbound IAT (PIMAGE_THUNK_DATA)
                public uint TimeDateStamp; // 0 if not bound,
                                                    // -1 if bound, and real date/time stamp
                                                    // in IMAGE_DIRECTORY_ENTRY_BOUND_IMPORT (new BIND)
                                                    // O.W. date/time stamp of DLL bound to (Old BIND)
                public uint ForwarderChain; // -1 if no forwarders
                public uint Name;
                public uint FirstThunk; // RVA to IAT (if bound this IAT has actual addresses)
            }

            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_THUNK_DATA32
            {
                public Int32 AddressOfData; // PIMAGE_IMPORT_BY_NAME
            }

            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_THUNK_DATA64
            {
                public Int64 AddressOfData; // PIMAGE_IMPORT_BY_NAME
            }
        
            [StructLayout(LayoutKind.Sequential, Pack=1)]
            public struct _IMAGE_IMPORT_BY_NAME
            {
                public ushort Hint;
                public char Name;
            }
        }
"@


#($cp = new-object System.CodeDom.Compiler.CompilerParameters).CompilerOptions = '/unsafe' 

        ($compileParams = New-Object System.CodeDom.Compiler.CompilerParameters).CompilerOptions = '/unsafe'
        #$compileParams.ReferencedAssemblies.AddRange(@('System.dll', 'mscorlib.dll'))
        $compileParams.GenerateInMemory = $True
        Add-Type -TypeDefinition $code -CompilerOptions "/unsafe"  -PassThru -WarningAction SilentlyContinue | Out-Null
    }

    function Get-DelegateType
    {
        Param (
            [Parameter(Position = 0, Mandatory = $True)] [Type[]] $Parameters,
            [Parameter(Position = 1)] [Type] $ReturnType = [Void]
        )

        $Domain = [AppDomain]::CurrentDomain
        $DynAssembly = New-Object System.Reflection.AssemblyName('ReflectedDelegate')
        #$AssemblyBuilder = $Domain.DefineDynamicAssembly($DynAssembly, [System.Reflection.Emit.AssemblyBuilderAccess]::Run)
        $AssemblyBuilder = [System.Reflection.Emit.AssemblyBuilder]::DefineDynamicAssembly($DynAssembly, 'Run')
        if ( [System.Convert]::ToDecimal( $PSVersionTable.PSVersion.Minor) -lt 3 ) {
        $ModuleBuilder = $AssemblyBuilder.DefineDynamicModule('InMemoryModule', $false) }
        else { $ModuleBuilder = $AssemblyBuilder.DefineDynamicModule('InMemoryModule')  }
        $TypeBuilder = $ModuleBuilder.DefineType('MyDelegateType', 'Class, Public, Sealed, AnsiClass, AutoClass', [System.MulticastDelegate])
        $ConstructorBuilder = $TypeBuilder.DefineConstructor('RTSpecialName, HideBySig, Public', [System.Reflection.CallingConventions]::Standard, $Parameters)
        $ConstructorBuilder.SetImplementationFlags('Runtime, Managed')
        $MethodBuilder = $TypeBuilder.DefineMethod('Invoke', 'Public, HideBySig, NewSlot, Virtual', $ReturnType, $Parameters)
        $MethodBuilder.SetImplementationFlags('Runtime, Managed')
        
        return $TypeBuilder.CreateType()
    }

    function Get-ProcAddress
    {
        Param (
            [Parameter(Position = 0, Mandatory = $True)] [String] $Module,
            [Parameter(Position = 1, Mandatory = $True)] [String] $Procedure
        )

        # Get a reference to System.dll in the GAC
        #$SystemAssembly = [AppDomain]::CurrentDomain.GetAssemblies() |
           # Where-Object { $_.GlobalAssemblyCache -And $_.Location.Split('\\')[-1].Equals('System.dll') }
        $SystemAssembly=[Reflection.Assembly]::LoadFile('C:\windows\Microsoft.NET\assembly\GAC_MSIL\System\v4.0_4.0.0.0__b77a5c561934e089\system.dll')
        $UnsafeNativeMethods = $SystemAssembly.GetType('Microsoft.Win32.UnsafeNativeMethods')
        # Get a reference to the GetModuleHandle and GetProcAddress methods
        $GetModuleHandle = $UnsafeNativeMethods.GetMethod('GetModuleHandle')
        $GetProcAddress = $UnsafeNativeMethods.GetMethod('GetProcAddress', [reflection.bindingflags] "Public,Static", $null, [System.Reflection.CallingConventions]::Any, @((New-Object System.Runtime.InteropServices.HandleRef).GetType(), [string]), $null);
        # Get a handle to the module specified
        $Kern32Handle = $GetModuleHandle.Invoke($null, @($Module))
        $tmpPtr = New-Object IntPtr
        $HandleRef = New-Object System.Runtime.InteropServices.HandleRef($tmpPtr, $Kern32Handle)
        # Return the address of the function
        
        return $GetProcAddress.Invoke($null, @([System.Runtime.InteropServices.HandleRef]$HandleRef, $Procedure))
    }
    
    $OnDisk = $True
    if ($PsCmdlet.ParameterSetName -eq 'InMemory') { $OnDisk = $False }
    
    
    $OpenProcessAddr = Get-ProcAddress kernel32.dll OpenProcess
    $OpenProcessDelegate = Get-DelegateType @([UInt32], [Bool], [UInt32]) ([IntPtr])
    $OpenProcess = [System.Runtime.InteropServices.Marshal]::GetDelegateForFunctionPointer($OpenProcessAddr, [Type] $OpenProcessDelegate)
    $ReadProcessMemoryAddr = Get-ProcAddress kernel32.dll ReadProcessMemory
    $ReadProcessMemoryDelegate = Get-DelegateType @([IntPtr], [IntPtr], [IntPtr], [Int], [Int].MakeByRefType()) ([Bool])
    $ReadProcessMemory = [System.Runtime.InteropServices.Marshal]::GetDelegateForFunctionPointer($ReadProcessMemoryAddr, [Type] $ReadProcessMemoryDelegate)
    $CloseHandleAddr = Get-ProcAddress kernel32.dll CloseHandle
    $CloseHandleDelegate = Get-DelegateType @([IntPtr]) ([Bool])
    $CloseHandle = [System.Runtime.InteropServices.Marshal]::GetDelegateForFunctionPointer($CloseHandleAddr, [Type] $CloseHandleDelegate)
    
    if ($OnDisk) {
    
        $FileStream = New-Object System.IO.FileStream($FilePath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read)
        $FileByteArray = New-Object Byte[]($FileStream.Length)
        $FileStream.Read($FileByteArray, 0, $FileStream.Length) | Out-Null
        $FileStream.Close()
        $Handle = [System.Runtime.InteropServices.GCHandle]::Alloc($FileByteArray, 'Pinned')
        $PEBaseAddr = $Handle.AddrOfPinnedObject()
        
    } else {
    
        # Size of the memory page allocated for the PE header
        $HeaderSize = 0x1000
        # Allocate space for when the PE header is read from the remote process
        $PEBaseAddr = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($HeaderSize + 1)
        # Get handle to the process
        $hProcess = $OpenProcess.Invoke(0x10, $false, $ProcessID) # PROCESS_VM_READ (0x00000010)
        
        # Read PE header from remote process
        if (!$ReadProcessMemory.Invoke($hProcess, $ModuleBaseAddress, $PEBaseAddr, $HeaderSize, [Ref] 0)) {
            if ($ModuleName) {
                Write-Warning "Failed to read PE header of $ModuleName"
            } else {
                Write-Warning "Failed to read PE header of process ID: $ProcessID"
            }
            
            Write-Warning "Error code: 0x$([System.Runtime.InteropServices.Marshal]::GetLastWin32Error().ToString('X8'))"
            $CloseHandle.Invoke($hProcess) | Out-Null
            return
        }
        
    }
    
    $DosHeader = [System.Runtime.InteropServices.Marshal]::PtrToStructure($PEBaseAddr, [Type] [PE+_IMAGE_DOS_HEADER])
    $PointerNtHeader = [IntPtr] ($PEBaseAddr.ToInt64() + $DosHeader.e_lfanew)
    $NtHeader = [System.Runtime.InteropServices.Marshal]::PtrToStructure($PointerNtHeader, [Type] [PE+_IMAGE_NT_HEADERS32])
    $Architecture = ($NtHeader.FileHeader.Machine).ToString()
    
    $BinaryPtrWidth = 4

    # Define relevant structure types depending upon whether the binary is 32 or 64-bit
    if ($Architecture -eq 'AMD64') {
    
        $BinaryPtrWidth = 8

        $PEStruct = @{
            IMAGE_OPTIONAL_HEADER = [PE+_IMAGE_OPTIONAL_HEADER64]
            NT_HEADER = [PE+_IMAGE_NT_HEADERS64]
        }

        $ThunkDataStruct = [PE+_IMAGE_THUNK_DATA64]

        Write-Verbose "Architecture: $Architecture"
        Write-Verbose 'Proceeding with parsing a 64-bit binary.'
        
    } elseif ($Architecture -eq 'I386' -or $Architecture -eq 'ARMNT' -or $Architecture -eq 'THUMB') {
    
        $PEStruct = @{
            IMAGE_OPTIONAL_HEADER = [PE+_IMAGE_OPTIONAL_HEADER32]
            NT_HEADER = [PE+_IMAGE_NT_HEADERS32]
        }

        $ThunkDataStruct = [PE+_IMAGE_THUNK_DATA32]

        Write-Verbose "Architecture: $Architecture"
        Write-Verbose 'Proceeding with parsing a 32-bit binary.'
        
    } else {
    
        Write-Warning 'Get-PEHeader only supports binaries compiled for x86, AMD64, and ARM.'
        return
        
    }
    
    # Need to get a new NT header in case the architecture changed
    $NtHeader = [System.Runtime.InteropServices.Marshal]::PtrToStructure($PointerNtHeader, [Type] $PEStruct['NT_HEADER'])
    # Display all section headers
    $NumSections = $NtHeader.FileHeader.NumberOfSections
    $NumRva = $NtHeader.OptionalHeader.NumberOfRvaAndSizes
    $PointerSectionHeader = [IntPtr] ($PointerNtHeader.ToInt64() + [System.Runtime.InteropServices.Marshal]::SizeOf([Type] $PEStruct['NT_HEADER']))
    $SectionHeaders = New-Object PSObject[]($NumSections)
    foreach ($i in 0..($NumSections - 1))
    {
        $SectionHeaders[$i] = [System.Runtime.InteropServices.Marshal]::PtrToStructure(([IntPtr] ($PointerSectionHeader.ToInt64() + ($i * [System.Runtime.InteropServices.Marshal]::SizeOf([Type] [PE+_IMAGE_SECTION_HEADER])))), [Type] [PE+_IMAGE_SECTION_HEADER])
    }
    
    
    if (!$OnDisk) {
        
        $ReadSize = $NtHeader.OptionalHeader.SizeOfImage
        # Free memory allocated for the PE header
        [System.Runtime.InteropServices.Marshal]::FreeHGlobal($PEBaseAddr)
        $PEBaseAddr = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($ReadSize + 1)
        
        # Read process memory of each section header
        foreach ($SectionHeader in $SectionHeaders) {
            if (!$ReadProcessMemory.Invoke($hProcess, [IntPtr] ($ModuleBaseAddress.ToInt64() + $SectionHeader.VirtualAddress), [IntPtr] ($PEBaseAddr.ToInt64() + $SectionHeader.VirtualAddress), $SectionHeader.VirtualSize, [Ref] 0)) {
                if ($ModuleName) {
                    Write-Warning "Failed to read $($SectionHeader.Name) section of $ModuleName"
                } else {
                    Write-Warning "Failed to read $($SectionHeader.Name) section of process ID: $ProcessID"
                }
                
                Write-Warning "Error code: 0x$([System.Runtime.InteropServices.Marshal]::GetLastWin32Error().ToString('X8'))"
                $CloseHandle.Invoke($hProcess) | Out-Null
                return
            }
        }
        
        # Close handle to the remote process since we no longer need to access the process.
        $CloseHandle.Invoke($hProcess) | Out-Null
        
    }

    if ($PSBoundParameters['GetSectionData'])
    {
        foreach ($i in 0..($NumSections - 1))
        {
            $RawBytes = $null

            if ($OnDisk)
            {
                $RawBytes = New-Object Byte[]($SectionHeaders[$i].SizeOfRawData)
                [Runtime.InteropServices.Marshal]::Copy([IntPtr] ($PEBaseAddr.ToInt64() + $SectionHeaders[$i].PointerToRawData), $RawBytes, 0, $SectionHeaders[$i].SizeOfRawData)
            }
            else
            {
                $RawBytes = New-Object Byte[]($SectionHeaders[$i].VirtualSize)
                [Runtime.InteropServices.Marshal]::Copy([IntPtr] ($PEBaseAddr.ToInt64() + $SectionHeaders[$i].VirtualAddress), $RawBytes, 0, $SectionHeaders[$i].VirtualSize)
            }

            $SectionHeaders[$i] = Add-Member -InputObject ($SectionHeaders[$i]) -MemberType NoteProperty -Name RawData -Value $RawBytes -PassThru -Force
        }
    }
    
    function Get-Exports()
    {
    
        if ($NTHeader.OptionalHeader.DataDirectory[0].VirtualAddress -eq 0) {
            Write-Verbose 'Module does not contain any exports'
            return
        }

        # List all function Rvas in the export table
        $ExportPointer = [IntPtr] ($PEBaseAddr.ToInt64() + $NtHeader.OptionalHeader.DataDirectory[0].VirtualAddress)
        # This range will be used to test for the existence of forwarded functions
        $ExportDirLow = $NtHeader.OptionalHeader.DataDirectory[0].VirtualAddress
        if ($OnDisk) { 
            $ExportPointer = Convert-RVAToFileOffset $ExportPointer
            $ExportDirLow = Convert-RVAToFileOffset $ExportDirLow
            $ExportDirHigh = $ExportDirLow.ToInt32() + $NtHeader.OptionalHeader.DataDirectory[0].Size
        } else { $ExportDirHigh = $ExportDirLow + $NtHeader.OptionalHeader.DataDirectory[0].Size }
        
        $ExportDirectory = [System.Runtime.InteropServices.Marshal]::PtrToStructure($ExportPointer, [Type] [PE+_IMAGE_EXPORT_DIRECTORY])
        $AddressOfNamePtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ExportDirectory.AddressOfNames)
        $NameOrdinalAddrPtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ExportDirectory.AddressOfNameOrdinals)
        $AddressOfFunctionsPtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ExportDirectory.AddressOfFunctions)
        $NumNamesFuncs = $ExportDirectory.NumberOfFunctions - $ExportDirectory.NumberOfNames
        $NumNames = $ExportDirectory.NumberOfNames
        $NumFunctions = $ExportDirectory.NumberOfFunctions
        $Base = $ExportDirectory.Base
        
        # Recalculate file offsets based upon relative virtual addresses
        if ($OnDisk) {
            $AddressOfNamePtr = Convert-RVAToFileOffset $AddressOfNamePtr
            $NameOrdinalAddrPtr = Convert-RVAToFileOffset $NameOrdinalAddrPtr
            $AddressOfFunctionsPtr = Convert-RVAToFileOffset $AddressOfFunctionsPtr
        }

        if ($NumFunctions -gt 0) {
        
            # Create an empty hash table that will contain indices to exported functions and their RVAs
            $FunctionHashTable = @{}
        
            foreach ($i in 0..($NumFunctions - 1))
            {
                
                $RvaFunction = [System.Runtime.InteropServices.Marshal]::ReadInt32($AddressOfFunctionsPtr.ToInt64() + ($i * 4))
                # Function is exported by ordinal if $RvaFunction -ne 0. I.E. NumberOfFunction != the number of actual, exported functions.
                if ($RvaFunction) { $FunctionHashTable[[Int]$i] = $RvaFunction }
                
            }
            
            # Create an empty hash table that will contain indices into RVA array and the function's name
            $NameHashTable = @{}
            
            foreach ($i in 0..($NumNames - 1))
            {
            
                $RvaName = [System.Runtime.InteropServices.Marshal]::ReadInt32($AddressOfNamePtr.ToInt64() + ($i * 4))
                $FuncNameAddr = [IntPtr] ($PEBaseAddr.ToInt64() + $RvaName)
                if ($OnDisk) { $FuncNameAddr= Convert-RVAToFileOffset $FuncNameAddr }
                $FuncName = [System.Runtime.InteropServices.Marshal]::PtrToStringAnsi($FuncNameAddr)
                $NameOrdinal = [Int][System.Runtime.InteropServices.Marshal]::ReadInt16($NameOrdinalAddrPtr.ToInt64() + ($i * 2))
                $NameHashTable[$NameOrdinal] = $FuncName
                
            }
            
            foreach ($Key in $FunctionHashTable.Keys)
            {
                $Result = @{}
                
                if ($NameHashTable[$Key]) {
                    $Result['FunctionName'] = $NameHashTable[$Key]
                } else {
                    $Result['FunctionName'] = ''
                }
                
                if (($FunctionHashTable[$Key] -ge $ExportDirLow) -and ($FunctionHashTable[$Key] -lt $ExportDirHigh)) {
                    $ForwardedNameAddr = [IntPtr] ($PEBaseAddr.ToInt64() + $FunctionHashTable[$Key])
                    if ($OnDisk) { $ForwardedNameAddr = Convert-RVAToFileOffset $ForwardedNameAddr }
                    $ForwardedName = [System.Runtime.InteropServices.Marshal]::PtrToStringAnsi($ForwardedNameAddr)
                    # This script does not attempt to resolve the virtual addresses of forwarded functions
                    $Result['ForwardedName'] = $ForwardedName
                } else {
                    $Result['ForwardedName'] = ''
                }
                
                $Result['Ordinal'] = "0x$(($Key + $Base).ToString('X4'))"
                $Result['RVA'] = "0x$($FunctionHashTable[$Key].ToString("X$($BinaryPtrWidth*2)"))"
                #$Result['VA'] = "0x$(($FunctionHashTable[$Key] + $PEBaseAddr.ToInt64()).ToString("X$($BinaryPtrWidth*2)"))"
                
                $Export = New-Object PSObject -Property $Result
                $Export.PSObject.TypeNames.Insert(0, 'Export')
                
                $Export
                
            }
            
        } else {  Write-Verbose 'Module does not export any functions.' }

    }

    function Get-Imports()
    {
        if ($NTHeader.OptionalHeader.DataDirectory[1].VirtualAddress -eq 0) {
            Write-Verbose 'Module does not contain any imports'
            return
        }
    
        $FirstImageImportDescriptorPtr = [IntPtr] ($PEBaseAddr.ToInt64() + $NtHeader.OptionalHeader.DataDirectory[1].VirtualAddress)
        if ($OnDisk) { $FirstImageImportDescriptorPtr = Convert-RVAToFileOffset $FirstImageImportDescriptorPtr }
        $ImportDescriptorPtr = $FirstImageImportDescriptorPtr
        
        $i = 0
        # Get all imported modules
        while ($true)
        {
            $ImportDescriptorPtr = [IntPtr] ($FirstImageImportDescriptorPtr.ToInt64() + ($i * [System.Runtime.InteropServices.Marshal]::SizeOf([Type] [PE+_IMAGE_IMPORT_DESCRIPTOR])))
            $ImportDescriptor = [System.Runtime.InteropServices.Marshal]::PtrToStructure($ImportDescriptorPtr, [Type] [PE+_IMAGE_IMPORT_DESCRIPTOR])
            if ($ImportDescriptor.OriginalFirstThunk -eq 0) { break }
            $DllNamePtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ImportDescriptor.Name)
            if ($OnDisk) { $DllNamePtr = Convert-RVAToFileOffset $DllNamePtr }
            $DllName = [System.Runtime.InteropServices.Marshal]::PtrToStringAnsi($DllNamePtr)
            $FirstFuncAddrPtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ImportDescriptor.FirstThunk)
            if ($OnDisk) { $FirstFuncAddrPtr = Convert-RVAToFileOffset $FirstFuncAddrPtr }
            $FuncAddrPtr = $FirstFuncAddrPtr
            $FirstOFTPtr = [IntPtr] ($PEBaseAddr.ToInt64() + $ImportDescriptor.OriginalFirstThunk)
            if ($OnDisk) { $FirstOFTPtr = Convert-RVAToFileOffset $FirstOFTPtr }
            $OFTPtr = $FirstOFTPtr
            $j = 0
            while ($true)
            {
                $FuncAddrPtr = [IntPtr] ($FirstFuncAddrPtr.ToInt64() + ($j * [System.Runtime.InteropServices.Marshal]::SizeOf([Type] $ThunkDataStruct)))
                $FuncAddr = [System.Runtime.InteropServices.Marshal]::PtrToStructure($FuncAddrPtr, [Type] $ThunkDataStruct)
                $OFTPtr = [IntPtr] ($FirstOFTPtr.ToInt64() + ($j * [System.Runtime.InteropServices.Marshal]::SizeOf([Type] $ThunkDataStruct)))
                $ThunkData = [System.Runtime.InteropServices.Marshal]::PtrToStructure($OFTPtr, [Type] $ThunkDataStruct)
                $Result = @{ ModuleName = $DllName }
                
                if (([System.Convert]::ToString($ThunkData.AddressOfData, 2)).PadLeft(32, '0')[0] -eq '1')
                {
                    # Trim high order bit in order to get the ordinal value
                    $TempOrdinal = [System.Convert]::ToInt64(([System.Convert]::ToString($ThunkData.AddressOfData, 2))[1..63] -join '', 2)
                    $TempOrdinal = $TempOrdinal.ToString('X16')[-1..-4]
                    [Array]::Reverse($TempOrdinal)
                    $Ordinal = ''
                    $TempOrdinal | ForEach-Object { $Ordinal += $_ }
                    $Result['Ordinal'] = "0x$Ordinal"
                    $Result['FunctionName'] = ''
                }
                else
                {
                    $ImportByNamePtr = [IntPtr] ($PEBaseAddr.ToInt64() + [Int64]$ThunkData.AddressOfData + 2)
                    if ($OnDisk) { $ImportByNamePtr = Convert-RVAToFileOffset $ImportByNamePtr }
                    $FuncName = [System.Runtime.InteropServices.Marshal]::PtrToStringAnsi($ImportByNamePtr)
                    $Result['Ordinal'] = ''
                    $Result['FunctionName'] = $FuncName
                }
                
                $Result['RVA'] = "0x$($FuncAddr.AddressOfData.ToString("X$($BinaryPtrWidth*2)"))"

                if ($FuncAddr.AddressOfData -eq 0) { break }
                if ($OFTPtr -eq 0) { break }
                
                $Import = New-Object PSObject -Property $Result
                $Import.PSObject.TypeNames.Insert(0, 'Import')
                
                $Import
                
                $j++
                
            }
            
            $i++
            
        }

    }
    
    function Convert-RVAToFileOffset([IntPtr] $Rva)
    {
    
        foreach ($Section in $SectionHeaders) {
            if ((($Rva.ToInt64() - $PEBaseAddr.ToInt64()) -ge $Section.VirtualAddress) -and (($Rva.ToInt64() - $PEBaseAddr.ToInt64()) -lt ($Section.VirtualAddress + $Section.VirtualSize))) {
                return [IntPtr] ($Rva.ToInt64() - ($Section.VirtualAddress - $Section.PointerToRawData))
            }
        }
        
        # Pointer did not fall in the address ranges of the section headers
        return $Rva
        
    }
    
    $PEFields = @{
        Module = $ModuleName
        DOSHeader = $DosHeader
        PESignature = $NTHeader.Signature
        FileHeader = $NTHeader.FileHeader
        OptionalHeader = $NTHeader.OptionalHeader
        SectionHeaders = $SectionHeaders
        Imports = Get-Imports
        Exports = Get-Exports
    }
    
    if ($Ondisk) {
        $Handle.Free()
    } else {
        # Free memory allocated for the PE header
        [System.Runtime.InteropServices.Marshal]::FreeHGlobal($PEBaseAddr)
    }
    
    $PEHeader = New-Object PSObject -Property $PEFields
    $PEHeader.PSObject.TypeNames.Insert(0, 'PEHeader')

    $ScriptBlock = {
        $SymServerURL = 'http://msdl.microsoft.com/download/symbols'
        $FileName = $this.Module.Split('\')[-1]
        $Request = "{0}/{1}/{2:X8}{3:X}/{1}" -f $SymServerURL, $FileName, $this.FileHeader.TimeDateStamp, $this.OptionalHeader.SizeOfImage
        $Request = "$($Request.Substring(0, $Request.Length - 1))_"
        $WebClient = New-Object Net.WebClient
        $WebClient.Headers.Add('User-Agent', 'Microsoft-Symbol-Server/6.6.0007.5')
        Write-Host "Downloading $FileName from the Microsoft symbol server..."
        $CabBytes = $WebClient.DownloadData($Request)
        $CabPath = "$PWD\$($FileName.Split('.')[0]).cab"
        Write-Host "Download complete. Saving it to $("$(Split-Path $CabPath)\$FileName")."
        [IO.File]::WriteAllBytes($CabPath, $CabBytes)
        $Shell = New-Object -Comobject Shell.Application
        $CabFile = $Shell.Namespace($CabPath).Items()
        $Destination = $Shell.Namespace((Split-Path $CabPath))
        $Destination.CopyHere($CabFile)
        Remove-Item $CabPath -Force
    }

    $PEHeader = Add-Member -InputObject $PEHeader -MemberType ScriptMethod -Name DownloadFromMSSymbolServer -Value $ScriptBlock -PassThru -Force

    return $PEHeader
    
}
}
'@

New-Item -Force -ItemType Directory -Path "$env:ProgramFiles\PowerShell\7\Modules\Get-PEHeader"
$script |Out-File "$env:ProgramFiles\PowerShell\7\Modules\Get-PEHeader\Get-PEHeader.psm1"
}

function func_Get-MsiDatabaseProperties2
{
$script = @'
#https://gist.githubusercontent.com/hclpandv/4fa30f0c985b2febdf6522584f12d05d/raw/beadded44093b4ad6da77493ee5ae015473b2729/

#PowerShell Function to Get MSI Properties.

Function Get-MsiDatabaseProperties () {
    <#     
    .SYNOPSIS     This function retrieves properties from a Windows Installer MSI database.     
    .DESCRIPTION     This function uses the WindowInstaller COM object to pull all values from the Property table from a MSI     
    .EXAMPLE     Get-MsiDatabaseProperties 'MSI_PATH'     
    .PARAMETER FilePath     The path to the MSI you'd like to query     
    #>
    [CmdletBinding()]
    param (
    [Parameter(Mandatory=$True,
        ValueFromPipeline=$True,
        ValueFromPipelineByPropertyName=$True,
        HelpMessage='What is the path of the MSI you would like to query?')]
    [IO.FileInfo[]]$FilePath
    )
 
    begin {
        $com_object = New-Object -com WindowsInstaller.Installer
    }
 
    process {
        try {
 
            $database = $com_object.GetType().InvokeMember(
                "OpenDatabase",
                "InvokeMethod",
                $Null,
                $com_object,
                @($FilePath.FullName, 0)
            )
 
            $query = "SELECT * FROM Property"  <# or other examples: "SELECT 'Key' FROM Registry"  or "SELECT * FROM LaunchConditions" #>
            $View = $database.GetType().InvokeMember(
                    "OpenView",
                    "InvokeMethod",
                    $Null,
                    $database,
                    ($query)
            )
 
            $View.GetType().InvokeMember("Execute", "InvokeMethod", $Null, $View, $Null)
 
            $record = $View.GetType().InvokeMember(
                    "Fetch",
                    "InvokeMethod",
                    $Null,
                    $View,
                    $Null
            )
 
            $msi_props = @{}
            while ($record -ne $null) {
                $prop_name = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 1)
                $prop_value = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 2)
                $msi_props[$prop_name] = $prop_value
                $record = $View.GetType().InvokeMember(
                    "Fetch",
                    "InvokeMethod",
                    $Null,
                    $View,
                    $Null
                )
            }
 
            $msi_props |fl
            
            [System.Runtime.Interopservices.Marshal]::ReleaseComObject($view) | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($database) | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($com_object) | Out-Null
         } catch {
            throw "Failed to get MSI file version the error was: {0}." -f $_
        }
    }
    
}

#Usage Below
#(Get-MsiDatabaseProperties -FilePath D:\abc.msi).ProductCode
'@

New-Item -Force -ItemType Directory -Path "$env:ProgramFiles\PowerShell\7\Modules\Get-MsiDatabaseProperties"
$script |Out-File "$env:ProgramFiles\PowerShell\7\Modules\Get-MsiDatabaseProperties\Get-MsiDatabaseProperties.psm1"
}

function func_Get-MsiDatabaseRegistryKeys2
{
$script = @'
#https://gist.githubusercontent.com/hclpandv/4fa30f0c985b2febdf6522584f12d05d/raw/beadded44093b4ad6da77493ee5ae015473b2729/

#PowerShell Function to Get MSI RegKeys.

Function Get-MsiDatabaseRegistryKeys() {
    <#     
    .SYNOPSIS     This function retrieves properties from a Windows Installer MSI database.     
    .DESCRIPTION     This function uses the WindowInstaller COM object to pull all values from the Property table from a MSI     
    .EXAMPLE     Get-MsiDatabaseProperties 'MSI_PATH'     
    .PARAMETER FilePath     The path to the MSI you'd like to query     
    #>
    [CmdletBinding()]
    param (
    [Parameter(Mandatory=$True,
        ValueFromPipeline=$True,
        ValueFromPipelineByPropertyName=$True,
        HelpMessage='What is the path of the MSI you would like to query?')]
    [IO.FileInfo[]]$FilePath
    )
 
    begin {
        $com_object = New-Object -com WindowsInstaller.Installer
    }
 
    process {
        try {
 
            $database = $com_object.GetType().InvokeMember( "OpenDatabase", "InvokeMethod", $Null, $com_object, @($FilePath.FullName, 0) )
 
            $query = "SELECT * FROM Registry"  <# or other examples: "SELECT 'Key' FROM Registry"  or "SELECT * FROM LaunchConditions" #>
            $View = $database.GetType().InvokeMember( "OpenView", "InvokeMethod", $Null, $database, ($query) )
 
            $View.GetType().InvokeMember("Execute", "InvokeMethod", $Null, $View, $Null)
 
            $record = $View.GetType().InvokeMember( "Fetch", "InvokeMethod", $Null, $View, $Null )
 
            $msi_props = @{}
            while ($record -ne $null) {
                $prop_root = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 2)
                if($prop_root -eq '0') {$prop_root = 'HKEY_CLASSES_ROOT'}
                if($prop_root -eq '2') {$prop_root = 'HKEY_LOCAL_MACHINE'}
                $prop_key = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 3)
                $( '[' + "$prop_root" + '\' + "$prop_key" + ']') 
                $prop_name = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 4)
                $prop_value = $record.GetType().InvokeMember("StringData", "GetProperty", $Null, $record, 5)
                $quote = '"'; $type = ''; $idx = 0
                if($prop_value[0] -eq '#') { 
                    $quote = ''; $idx = 0
                    if($prop_value[1] -eq 'x') {$type = 'hex:'; $idx = 2}
                    else                      {$type = 'dword:'; $idx = 1}
                 }
                $quote +  "$prop_name" + $quote + '=' + $quote + $type + $prop_value.SubString($idx) + $quote

                $record = $View.GetType().InvokeMember( "Fetch", "InvokeMethod", $Null, $View, $Null)

            }
             
            [System.Runtime.Interopservices.Marshal]::ReleaseComObject($view) | Out-Null
            [System.Runtime.Interopservices.Marshal]::ReleaseComObject($database) | Out-Null
            [System.Runtime.Interopservices.Marshal]::ReleaseComObject($com_object) | Out-Null
         } catch {
            throw "Failed to get MSI file version the error was: {0}." -f $_
        }
    }
    
}
#Usage Below
#(Get-MsiDatabaseProperties -FilePath D:\abc.msi).ProductCode
'@

New-Item -Force -ItemType Directory -Path "$env:ProgramFiles\PowerShell\7\Modules\Get-MsiDatabaseRegistryKeys"
$script |Out-File "$env:ProgramFiles\PowerShell\7\Modules\Get-MsiDatabaseRegistryKeys\Get-MsiDatabaseRegistryKeys.psm1"
}

#https://learn-powershell.net/2012/11/02/powershell-and-wpf-stackpanel/
#https://learn-powershell.net/2012/10/14/powershell-and-wpf-writing-data-to-a-ui-from-a-different-runspace/

function func_Start-PSPester2 {
<#
.SYNOPSIS
    Prepares a PowerShell repository clone for running its test suite.
.DESCRIPTION
    This script automates the setup required to run the PowerShell repository's
    tests. It checks for prerequisites, installs the .NET SDK and necessary
    PowerShell modules (including Pester), and then runs the Pester tests using
    the repository's build module.
.NOTES
    Run this script from the root of your cloned PowerShell repository.
    It is recommended to run PowerShell as an administrator on Windows.
#>

[CmdletBinding()]
param(
    # Skip building PowerShell before running tests. Tests may fail if the
    # build is required (most integration tests need a fresh build).
    [switch]$SkipBuild,

    # Additional parameters to pass to Start-PSPester (e.g., -Tests, -Tag, -ExcludeTag).
    [Parameter(ValueFromRemainingArguments)]
    [string[]]$PesterArgs
)


func_git.portable
func_tar
refreshenv

cd 'c:\'
git.exe clone 'https://github.com/PowerShell/PowerShell.git'
cd PowerShell


$ErrorActionPreference = 'Stop'

function Write-Step {
    param([string]$Message)
    Write-Host "`n=== $Message ===" -ForegroundColor Cyan
}

function Test-Command {
    param([string]$Command)
    return [bool](Get-Command $Command -ErrorAction SilentlyContinue)
}

# --- 1. Verify we are in the repository root ---
Write-Step "Verifying repository root"
if (-not (Test-Path '.\build.psm1')) {
    throw "Could not find 'build.psm1'. Please run this script from the root of the PowerShell repository."
}
Write-Host "Repository root detected." -ForegroundColor Green

# --- 2. Check prerequisites ---
Write-Step "Checking prerequisites"

if (-not (Test-Command 'git')) {
    throw "Git is not installed or not in PATH. Please install Git first."
}
Write-Host "Git found." -ForegroundColor Green

if (-not (Test-Command 'dotnet')) {
    Write-Warning "dotnet CLI not found. It will be installed by Start-PSBootstrap."
} else {
    Write-Host "dotnet CLI found." -ForegroundColor Green
}

# --- 3. Bootstrap the build environment ---
Write-Step "Bootstrapping build environment"
Write-Host "Importing build.psm1 ..."
Import-Module .\build.psm1 -Force

Write-Host "Running Start-PSBootstrap to install the .NET SDK and other dependencies ..."
Start-PSBootstrap -Scenario Dotnet -Force
Write-Host "Bootstrap complete." -ForegroundColor Green

# --- 4. Build PowerShell (unless skipped) ---
if (-not $SkipBuild) {
    Write-Step "Building PowerShell (recommended for accurate test results)"
    # -UseNuGetOrg is required because the private feed needs authentication.
    Start-PSBuild -Clean -PSModuleRestore -UseNuGetOrg
    Write-Host "Build complete." -ForegroundColor Green
} else {
    Write-Warning "Skipping build. Some tests may fail if they require the freshly built pwsh."
}

# --- 5. Restore Pester ---
Write-Step "Restoring the correct Pester version"
# Restore-PSPester downloads the Pester version required by the repository.
Restore-PSPester
Write-Host "Pester restored." -ForegroundColor Green

# --- 6. Run the tests ---
Write-Step "Running Pester tests"
if ($PesterArgs.Count -gt 0) {
    Write-Host "Passing additional arguments to Start-PSPester: $PesterArgs"
    Start-PSPester @PesterArgs
} else {
    Start-PSPester
}

Write-Host "`nTest run finished." -ForegroundColor Cyan
}
