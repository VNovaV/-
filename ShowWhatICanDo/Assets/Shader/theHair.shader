Shader "Custom/theHair"
{
    Properties
    {
        [Toggle]_isSkin("isSkin",float) = 0
        _Color("MainColor",Color) = (1,1,1,1)
        _Texture("Texture",2D) = "white"{}

        _RampTex("RampTex",2D) = "white"{}
        _RampPower("RampPower",Range(0,1)) = 1
        //法线
        _NTex("NTex",2D) = "white"{}
        //M图
        _MTex("MTex",2D) = "white"{}
        //描边
        _OutLineColor("OutLineColor",Color) = (1,1,1,1)
        _OutLineWidth("OutLineWidth",Range(0,0.1)) = 0.02
        //高光
        _SpecPower("SpecPower",Range(1,128)) = 16
        _SpecSize("SpecSize",Range(0,1)) = 0.5
        _SpecRampTex("SpecRampTex",2D) = "white"{}
        _SpecRange("SpecRange",Range(0,1)) = 0.2
        //边缘光
        _RimColor("RimColor",Color) = (1,1,1,1)
        _RimPower("RimPower",Range(1,128)) = 16
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline"  }
        Pass
        {
            Cull Off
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
            TEXTURE2D(_SpecRampTex);
            SAMPLER(sampler_SpecRampTex);
            TEXTURE2D(_NTex);
            SAMPLER(sampler_NTex);
            TEXTURE2D(_MTex);
            SAMPLER(sampler_MTex);
            CBUFFER_START(UnityPerMaterial)
            float4 _Color;
            float _SpecPower;
            float _SpecSize;
            float _SpecRange;
            float4 _RimColor;
            float _RimPower;
            float4 _OutLineColor;
            float _OutLineWidth;
            float _isSkin;
            float _RampPower;
            CBUFFER_END
            
            struct appdata 
            {
                float4 vertex:POSITION;
                float2 uv:TEXCOORD0;
                float3 normal:NORMAL;
                float4 tangentOS:TANGENT;
            };
            struct v2f
            {
                float4 pos:SV_POSITION;
                float2 uv:TEXCOORD0;
                float3 normalWS:TEXCOORD1;
                float3 positionWS:TEXCOORD2;
                float4 tangentWS:TEXCOORD3;
            };

            v2f vert(appdata v)
            {
                v2f o;
                o.pos =  TransformObjectToHClip(v.vertex.xyz);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                o.uv = v.uv;
                // 法线不能直接乘世界矩阵：非均匀缩放会破坏"法线垂直于表面"这个关系
                // 只有逆转置矩阵能满足 (M⁻ᵀN)·(MT) = N·T = 0，所以用 M 的逆转置
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                o.tangentWS = float4(TransformObjectToWorldDir(v.tangentOS.xyz), v.tangentOS.w);
                return o;
            }
            float4 frag(v2f i) : SV_TARGET
            {
                //获取光源
                Light mainLight = GetMainLight();
                //获取视线方向
                float3 viewDir = normalize(GetWorldSpaceViewDir(i.positionWS));
                
                //ID分层
                float4 TEXM = SAMPLE_TEXTURE2D(_MTex,sampler_MTex,i.uv);
                float r = TEXM.r;
                float materialID =  (r>0.85) ? 1 :((r>0.5)? 0.33:0);

                //TBN
                float3 normalTS  = UnpackNormal(SAMPLE_TEXTURE2D(_NTex,sampler_NTex,i.uv));
                float3x3 TBN = CreateTangentToWorld(normalize(i.normalWS),
                                                    normalize(i.tangentWS.xyz),
                                                    i.tangentWS.w);
                float3 normalWS = TransformTangentToWorld(normalTS,TBN,true);

                //计算半程向量
                float3 halfwayVector = normalize(mainLight.direction + viewDir);
                //计算高光强度
                float specBase = pow(saturate(dot(normalize(normalWS), halfwayVector)), (_SpecPower ));
                specBase = specBase * materialID;
                //梯度值分层高光强度
                float specMask = smoothstep(_SpecSize - _SpecRange,_SpecSize + _SpecRange, specBase);
                

                //边缘光强度（视线方向与法线方向的夹角越接近90，边缘光越强）
                float rim = 1 - saturate(dot(normalize(normalWS), viewDir));
                float rimMask = pow(rim, _RimPower);


                //计算光照强度
                float Dot = dot(normalize(normalWS), mainLight.direction);
                // 计算半兰伯特光照，使得背光不是全黑，也可以使用ramp全色域
                float halfLambert = saturate(Dot*0.5+0.5);
               
                //合成过程
                float3 rampColor;
                rampColor = SAMPLE_TEXTURE2D(_RampTex, sampler_RampTex, float2(halfLambert,materialID)).rgb;
                if(_isSkin>0)rampColor = SAMPLE_TEXTURE2D(_RampTex, sampler_RampTex, float2(halfLambert,0.66)).rgb;
                float3 specRampColor = saturate(SAMPLE_TEXTURE2D(_SpecRampTex, sampler_SpecRampTex, float2(specBase,0.5)).rgb);
                rampColor = pow( rampColor ,_RampPower);

                float4 col = SAMPLE_TEXTURE2D(_Texture, sampler_Texture, i.uv);
                //贴图颜色和主颜色
                float3 result = col.rgb * _Color.xyz;
                //主光源颜色和半兰伯特光照强度
                result = result * mainLight.color.rgb * rampColor ;
                //叠加高光
                result = result + mainLight.color.rgb * specRampColor.rgb * specMask;
                //叠加边缘光
                result = result + _RimColor.rgb * rimMask *0.1;
                result = saturate(result);
                return float4(result,col.a);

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
            float4 _Color;
            float _SpecPower;
            float _SpecSize;
            float4 _RimColor;
            float _RimPower;
            float4 _OutLineColor;
            float _OutLineWidth;
            CBUFFER_END
            
            struct appdataOutLine
            {
                float4 vertex:POSITION;
                float3 normal:NORMAL;
            };
            struct v2fOutLine 
            {
                float4 pos:SV_POSITION;
                float3 normalWS:TEXCOORD1;
            };
            v2fOutLine vertOutLine(appdataOutLine v)
            {
                v2fOutLine o;
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                float3 normalVS = TransformWorldToViewDir(o.normalWS,true);
               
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