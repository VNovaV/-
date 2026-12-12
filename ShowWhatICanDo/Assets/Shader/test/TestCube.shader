Shader "Custom/TestCube"
{
    Properties
    {
        _Color ("Color", Color) = (1,1,1,1)
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        _Glossiness ("Smoothness", Range(0,1)) = 0.5
        _Metallic ("Metallic", Range(0,1)) = 0.0
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }

        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            struct appdata 
            {
                float4 vertex:POSITION;
                float2 uv:TEXCOORD0;
                float3 normal:NORMAL;
                float4 color:COLOR;
            };
            struct v2f
            {
                float4 pos:SV_POSITION;
                float2 uv:TEXCOORD0;
                float3 normalWS:TEXCOORD1;
                float3 positionWS:TEXCOORD2;
                float4 color:TEXCOORD3;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = TransformObjectToHClip(v.vertex.xyz);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                o.uv = v.uv;
                o.normalWS = TransformObjectToWorldDir(v.normal);
                o.color = v.color;
                return o;
            }
            float4 frag(v2f i):SV_TARGET
            {
                float3 fromColor = i.color.rgb;
                float3 fromConst = 0.5;
                return float4(i.uv.x<0.5 ? fromColor:fromConst,1);
            }

            ENDHLSL
        }
        
    }
    FallBack "Diffuse"
}
