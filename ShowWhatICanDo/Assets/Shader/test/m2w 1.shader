Shader "Custom/m2w"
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
        Tags { "RenderType"="Opaque" "RenderPipeline" = "UniversalPipeline" }
        
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            CBUFFER_START(UnityPerMaterial)
            float4 _Color;
            float _Glossiness;
            float _Metallic;
            CBUFFER_END
            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
            };
            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : TEXCOORD1;
                float3 a : TEXCOORD2;
                float3 b : TEXCOORD3;
                float3 c : TEXCOORD4;
            };
            v2f vert(appdata v)
            {
                //float3 normalWS = TransformObjectToWorldNormal(v.normal);
                float3 normalWS = mul( v.normal,(float3x3)GetWorldToObjectMatrix());
                v2f o;
                o.pos = TransformObjectToHClip(v.vertex.xyz);
                o.uv = v.uv;
                //o.normal = TransformWorldToView(v.normal);
                //o.normal =  TransformObjectToHClip(v.normal);
                o.normal = normalWS;

                float3x3 W2O = (float3x3)GetWorldToObjectMatrix();

                o.a = mul(v.normal, W2O);              // 行向量 × 矩阵
                o.b = mul(W2O, v.normal);              // 矩阵 × 列向量
                o.c = mul(transpose(W2O), v.normal);   // 转置之后，再按列向量乘


                return o;
            }
            float4 frag(v2f i) : SV_TARGET
            {
                float4 col = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, i.uv);
                col.rgb *= _Color.rgb;
                col.a *= _Color.a;
                //col *= float4(i.normal,1);
                return float4(i.b,1);
            }
            ENDHLSL
        }
        

    }
}
