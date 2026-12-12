Shader "Custom/Newoutline"
{
    Properties
    {
        _Color("MainColor",Color) = (1,1,1,1)
        _Texture("Texture",2D) = "white"{}
        _RampTex("RampTex",2D) = "white"{}
        //描边
        _OutLineColor("OutLineColor",Color) = (1,1,1,1)
        _OutLineWidth("OutLineWidth",Range(0,0.1)) = 0.02

    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        Pass
        {
            Tags { "LightMode" = "UniversalForward" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            TEXTURE2D(_Texture);
            SAMPLER(sampler_Texture);
            TEXTURE2D(_RampTex);
            SAMPLER(sampler_RampTex);

            CBUFFER_START(UnityPerMaterial)
            float4 _Color;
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
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos =  TransformObjectToHClip(v.vertex.xyz);
                o.uv = v.uv;
                // 法线不能直接乘世界矩阵：非均匀缩放会破坏"法线垂直于表面"这个关系
                // 只有逆转置矩阵能满足 (M⁻ᵀN)·(MT) = N·T = 0，所以用 M 的逆转置
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                return o;
            }
            float4 frag(v2f i) : SV_TARGET
            {
                //获取光源
                Light mainLight = GetMainLight();

                //计算光照强度
                float Dot = dot(normalize(i.normalWS), mainLight.direction);
                // 计算半兰伯特光照，使得背光不是全黑，也可以使用ramp全色域
                float halfLambert = saturate(Dot*0.5+0.5);
               
               float3 rampColor = SAMPLE_TEXTURE2D(_RampTex, sampler_RampTex, float2(halfLambert,0.5)).rgb;
               
               float4 col = SAMPLE_TEXTURE2D(_Texture, sampler_Texture, i.uv);
                return float4( col.rgb *_Color.xyz * rampColor,col.a);
                //return float4(halfLambert.xxx , 1);

            }
            ENDHLSL
        }
        Pass
        {
            Cull Front
            HLSLPROGRAM
            #pragma vertex vertOutLine
            #pragma fragment fragOutLine
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            CBUFFER_START(UnityPerMaterial)
            float4 _OutLineColor;
            float _OutLineWidth;
            CBUFFER_END
            
            struct appdataOutLine
            {
                float4 vertex:POSITION;
                float3 normal:NORMAL;
                float4 color:COLOR;
            };
            struct v2fOutLine 
            {
                float4 pos:SV_POSITION;
                float3 normalWS:TEXCOORD1;
                float4 color:TEXCOORD2;
            };
            v2fOutLine vertOutLine(appdataOutLine v)
            {
                v2fOutLine o;
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                o.color.rgb = TransformObjectToWorldNormal(v.color.rgb);
                //float3 normalVS = TransformWorldToViewDir(o.normalWS,true);
                float3 normalVS = TransformWorldToViewDir(o.color.rgb,true); 
                float3 posVS = TransformWorldToView(TransformObjectToWorld(v.vertex.xyz));
                float depth = -posVS.z;

                posVS += normalVS * _OutLineWidth * depth;
                o.pos = TransformWViewToHClip(posVS);

                return o;
            }
            float4 fragOutLine(v2fOutLine i) : SV_TARGET
            {
                return _OutLineColor;
            }
            ENDHLSL
        }
    }
}