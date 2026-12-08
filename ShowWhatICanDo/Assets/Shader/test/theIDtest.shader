Shader "Custom/theIDtest"
{
    Properties
    {
        //开关
        [Toggle]_M("测试M贴图",Float) = 0
            [Toggle]_R("测试材质ID",Float) = 0
            [Toggle]_G("测试金属度",Float) = 0
            [Toggle]_B("测试皮肤光滑度和头发高光遮罩",Float) = 0
            [Toggle]_A("高光度",Float) = 0
        [Toggle]_N("测试N贴图",Float) = 0
            [Toggle]_NRG("法线在切线空间的切线和副切线的分量ID",Float) = 0
            [Toggle]_NB("光照阈值偏移量",Float) = 0
        
        
        _Color ("Color", Color) = (1,1,1,1)
        _M_Tex ("M_Tex", 2D) = "white" {}
        _N_Tex("N_Tex",2D) = "white"{}

    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        pass
        {
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            TEXTURE2D(_M_Tex);
            SAMPLER(sampler_M_Tex);
            TEXTURE2D(_N_Tex);
            SAMPLER(sampler_N_Tex);


            CBUFFER_START(UnityPerMaterial)
            float4 _Color;
            float _M;
                float _R;
                float _G;
                float _B;
                float _A;
            float _N;
                float _NRG;
                float _NB;
            CBUFFER_END

            struct appdata 
            {
                float4 vertex:POSITION;
                float2 uv:TEXCOORD0;
                float3 normal:NORMAL;
            };
            struct v2f
            {
                float4 pos:SV_POSITION;
                float2 uv:TEXCOORD0;
                float3 normalWS:TEXCOORD1;
                float3 positionWS:TEXCOORD2;
            };
        
            v2f vert (appdata v)
            {
                v2f o;
                o.pos = TransformObjectToHClip(v.vertex.xyz);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                o.uv = v.uv;
                o.normalWS = TransformObjectToWorld(v.normal);
                return o;
            }

            float4 frag (v2f i) : SV_TARGET
            {
                float4 TEXM = saturate(SAMPLE_TEXTURE2D(_M_Tex,sampler_M_Tex,i.uv));
                float4 TEXN = saturate(SAMPLE_TEXTURE2D(_N_Tex,sampler_N_Tex,i.uv));
                
                if(_M>0.5)
                {
                    if(_R>0.5)return float4(TEXM.rrr,1);
                    if(_G > 0.5)return float4(TEXM.ggg,1);
                    if(_B>0.5)return float4(TEXM.bbb,1);
                    if(_A>0.5)return float4(TEXM.aaa,1);
                }
                else if(_N>0.5)
                {
                    if(_NRG>0.5)return float4(TEXN.rg,dot(TEXN.r,TEXN.g),1);
                    if(_NB>0.5)return float4(TEXN.bbb,1);
                }
                
                return float4(1,1,1,1);
            }
            ENDHLSL
        }
    }
    
}
