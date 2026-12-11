Shader "Custom/theIDtest"
{
    Properties
    {
        //开关
        [Toggle]_M("测试M贴图",Float) = 0
        [KeywordEnum(ID,Iron,Skin,Light,None)] _MKeyword("_MKeyword",Float) = 0

        [Toggle]_N("测试N贴图",Float) = 0
        [KeywordEnum(Normal,LightMask,baseNormal,none)] _NKeyword("_MKeyword",Float) = 0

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
            float _MKeyword;
            float _NKeyword;
            float _M;
            float _N;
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
        
            v2f vert (appdata v)
            {
                v2f o;
                o.pos = TransformObjectToHClip(v.vertex.xyz);
                o.positionWS = TransformObjectToWorld(v.vertex.xyz);
                o.uv = v.uv;
                o.normalWS = TransformObjectToWorldNormal(v.normal);
                o.tangentWS = float4(TransformObjectToWorldDir(v.tangentOS.xyz), v.tangentOS.w);
                return o;
            }
            float4 SelectByMaterialID(int materialID)
            {
                float4 option1 = float4(1,0,0,1);
                float4 option2 = float4(0,1,0,1);
                float4 option3 = float4(0,0,1,1); 
                float4 option4 = float4(1,1,0,1); 
                float4 option5 = float4(1,0,1,1);
                return (materialID > 0 ? (materialID > 1 ? (materialID > 2 ? (materialID > 3 ? option5 : option4) : option3) : option2) : option1);
            }

            float4 frag (v2f i) : SV_TARGET
            {
                float4 TEXM = SAMPLE_TEXTURE2D(_M_Tex,sampler_M_Tex,i.uv);
                float3 TEXN = UnpackNormal(SAMPLE_TEXTURE2D(_N_Tex,sampler_N_Tex,i.uv));
                float materialID = max( 0 , 4 - floor(TEXM.r * 5));
                float r = TEXM.r;
                float materialID2 = (r>0.85) ? 1 :((r>0.5)? 0.5:0);
                float3x3 TBN = CreateTangentToWorld(normalize(i.normalWS),
                                                    normalize(i.tangentWS.xyz),
                                                    i.tangentWS.w);
                float3 normalWS = TransformTangentToWorld(TEXN,TBN,true);

                //float2 xy = TEXN.ga * 2.0 - 1.0;
                //float  z  = sqrt(saturate(1.0 - dot(xy, xy)));
                //float3 n  = float3(xy, z);
                //float2 xy = TEXN.xy * 2.0 - 1.0;
                //float  z  = sqrt(saturate(1.0 - dot(xy, xy)));
                //float3 n  = float3(xy, z);
                
                if(_M>0.5)
                {
                    //if(_MKeyword==0)return float4(SelectByMaterialID(materialID));
                    if(_MKeyword==0)return float4(materialID2.rrr,1);
                    if(_MKeyword==1)return float4(TEXM.ggg,1);
                    if(_MKeyword==2)return float4(TEXM.bbb,1);
                    if(_MKeyword==3)return float4(TEXM.aaa,1);
                }
                else if(_N>0.5)
                {
                    //if(_NRG>0.5)return float4(n*0.5+0.5,1);
                    if(_NKeyword==0)return float4(TEXN*0.5+0.5, 1);
                    if(_NKeyword == 1)return float4(normalWS,1);
                    if(_NKeyword == 2)return float4(i.normalWS,1);
                    //if(_NB>0.5)return float4(TEXN.aaa,1);
                }
                
                return float4(1,1,1,1);
            }
            ENDHLSL
        }
    }
    
}
