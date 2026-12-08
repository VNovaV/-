Shader "Custom/normal"
{
    Properties
    {
        //基础色
        _Color("MainColor",Color) = (1,1,1,1)
        _Texture("Texture",2D) = "white"{}
        _RampTex("RampTex",2D) = "white"{}
        //高光
        _SpecPower("SpecPower",Range(1,128)) = 16
        _SpacSize("SpacSize",Range(0,1)) = 0.5
        _SpasColor("SpasColor",Color) = (1,1,1,1)
        //边缘光
        _RimColor("RimColor",Color) = (1,1,1,1)
        _RimPower("RimPower",Range(1,128)) = 16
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
            float _SpecPower;
            float _SpacSize;
            float4 _RimColor;
            float _RimPower;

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
            v2f vert(appdata v)
            {
                v2f o;
                o.pos =  TransformObjectToHClip(v.vertex.xyz);
                o.uv = v.uv;
                // 法线不能直接乘世界矩阵：非均匀缩放会破坏"法线垂直于表面"这个关系
                // 只有逆转置矩阵能满足 (M⁻ᵀN)·(MT) = N·T = 0，所以用 M 的逆转置
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                return o;
            }
            float4 frag(v2f i) : SV_TARGET
            {
                //获取主光源信息
                Light mainLight = GetMainLight();
                //获取视点方向（表面到相机）
                float3 V = GetWorldSpaceViewDir(i.positionWS);
                //计算半程向量（光源方向与视点方向的中间向量，是判断反射强度的数值）
                float3 H = normalize(mainLight.direction + V);

                //卡通高光用 Blinn-Phong
                float spec = pow(dot(normalize(i.normalWS), H), _SpecPower);
                spec = step(_SpacSize, spec);


                //光照与法线的点积，得到光照强度
                float Dot = dot(normalize(i.normalWS), mainLight.direction);
                //半兰伯特光照模型，避免背面过暗，并且使ramp贴图色域全部使用
                float halfLambert = saturate(Dot * 0.5 + 0.5);
                //使用ramp贴图来控制光照和阴影颜色
                float3 rampColor = SAMPLE_TEXTURE2D(_RampTex, sampler_RampTex, float2(halfLambert,0.5)).rgb;
                float4 col = SAMPLE_TEXTURE2D(_Texture, sampler_Texture, i.uv);
                return float4( col.rgb *_Color.xyz * rampColor,col.a);
                //return float4(halfLambert.xxx , 1);

            }
            ENDHLSL
        }
    }
}