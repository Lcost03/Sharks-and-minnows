// Made with Amplify Shader Editor v1.9.9.12
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "Vefects/SH_Vefects_BIRP_Wind_Dust_Specs_01_Unlit"
{
	Properties
	{
		_EmissiveMult( "Emissive Mult", Float ) = 1
		[Space(33)][Header(LUT Texture)][Space(13)] _LUT( "LUT", 2D ) = "white" {}
		_LUTRange( "LUT Range", Float ) = 1
		_LUTOffset( "LUT Offset", Float ) = 0
		_LUTPan( "LUT Pan", Float ) = 0
		_LUTErosion( "LUT Erosion", Float ) = 1
		_EroSSSmoothness( "Ero SS Smoothness", Float ) = 1
		[Space(33)][Header(Main Texture)][Space(13)] _MainTexture( "Main Texture", 2D ) = "white" {}
		_UVPan( "UV Pan", Vector ) = ( 0, 0, 0, 0 )
		_UVScale( "UV Scale", Vector ) = ( 1, 1, 0, 0 )
		_UVDPan( "UV D Pan", Vector ) = ( 0, 0, 0, 0 )
		[Space(33)][Header(Distortion Texture)][Space(13)] _UVDTexture( "UV D Texture", 2D ) = "white" {}
		_UVDScale( "UV D Scale", Vector ) = ( 1, 1, 0, 0 )
		_UVDScaleUniform( "UV D Scale Uniform", Float ) = 1
		_UVDSpeed( "UV D Speed", Float ) = 1
		_UVDStrength( "UV D Strength", Float ) = 0.25
		_UVDCBSBias( "UV D CBS Bias", Float ) = -0.5
		_UVDCBSScale( "UV D CBS Scale", Float ) = 2
		_UVDLerp( "UV D Lerp", Float ) = 0
		[Space(33)][Header(Cutout)][Space(13)] _Cutout( "Cutout", 2D ) = "white" {}
		_CutoutRGBASelect( "Cutout RGBA Select", Vector ) = ( 0, 1, 0, 0 )
		_CutoutEro( "Cutout Ero", Float ) = 0
		_CutoutEroSSSmoothness( "Cutout Ero SS Smoothness", Float ) = 1
		[Space(33)][Header(Camera Depth Fade)][Space(13)] _CameraDepthFadeLength( "Camera Depth Fade Length", Float ) = 3
		_CameraDepthFadeOffset( "Camera Depth Fade Offset", Float ) = 0
		[Space(33)][Header(Depth Fade)][Space(13)] _DepthFade( "Depth Fade", Float ) = 1
		[Space(13)][Header(AR)][Space(13)] _Cull1( "Cull", Float ) = 2
		_Src1( "Src", Float ) = 5
		_Dst1( "Dst", Float ) = 10
		_ZWrite1( "ZWrite", Float ) = 0
		_ZTest1( "ZTest", Float ) = 2

	}

	SubShader
	{
		

		

		Tags { "RenderType"="Transparent" "Queue"="Transparent" }

	LOD 0

		ZWrite [_ZWrite1]
		Cull [_Cull1]
		AlphaToMask Off
		ColorMask RGBA
		Blend One Zero, One Zero
		BlendOp Add, Add

		

		Blend [_Src1] [_Dst1], One Zero
		BlendOp Add, Add
		

		CGINCLUDE
			#pragma target 3.5
			// ensure rendering platforms toggle list is visible

			float4 ComputeClipSpacePosition( float2 screenPosNorm, float deviceDepth )
			{
				float4 positionCS = float4( screenPosNorm * 2.0 - 1.0, deviceDepth, 1.0 );
			#if UNITY_UV_STARTS_AT_TOP
				positionCS.y = -positionCS.y;
			#endif
				return positionCS;
			}
		ENDCG

		
		Pass
		{
			
			Name "Unlit"
			Tags { "LightMode"="ForwardBase" }

			Cull [_Cull1]
			ZWrite [_ZWrite1]
			ZTest [_ZTest1]
			Offset 0 , 0
			ColorMask RGBA
			Blend [_Src1] [_Dst1], One OneMinusSrcAlpha
			BlendOp Add, Add

			

			CGPROGRAM
				#define ASE_SURFACE_TRANSPARENT
				#define ASE_VERSION 19912

				#pragma vertex vert
				#pragma fragment frag
				#pragma multi_compile_instancing
				#include "UnityCG.cginc"

				#include "UnityShaderVariables.cginc"
				#define ASE_NEEDS_TEXTURE_COORDINATES0
				#define ASE_NEEDS_FRAG_TEXTURE_COORDINATES0
				#define ASE_NEEDS_FRAG_COLOR
				#define ASE_NEEDS_FRAG_SCREEN_POSITION_NORMALIZED
				#define ASE_NEEDS_VERT_POSITION


				#if defined(ASE_WRITE_DEPTH_CONSERVATIVE) && (SHADER_TARGET >= 45)
					#define ASE_SV_DEPTH SV_DepthLessEqual
					#define ASE_SV_POSITION_QUALIFIERS linear noperspective centroid
				#else
					#define ASE_SV_DEPTH SV_Depth
					#define ASE_SV_POSITION_QUALIFIERS
				#endif

				struct appdata
				{
					float4 vertex : POSITION;
					float3 normal : NORMAL;
					float4 tangent : TANGENT;
					float4 ase_color : COLOR;
					float4 ase_texcoord : TEXCOORD0;
					UNITY_VERTEX_INPUT_INSTANCE_ID
				};

				struct v2f
				{
					ASE_SV_POSITION_QUALIFIERS float4 pos : SV_POSITION;
					float4 ase_color : COLOR;
					float4 ase_texcoord : TEXCOORD0;
					float4 ase_texcoord1 : TEXCOORD1;
					UNITY_VERTEX_INPUT_INSTANCE_ID
					UNITY_VERTEX_OUTPUT_STEREO
				};

				uniform float _Cull1;
				uniform float _Src1;
				uniform float _Dst1;
				uniform float _ZTest1;
				uniform float _ZWrite1;
				uniform sampler2D _LUT;
				uniform float _LUTPan;
				uniform sampler2D _MainTexture;
				uniform float2 _UVPan;
				uniform float2 _UVScale;
				uniform sampler2D _UVDTexture;
				uniform float2 _UVDPan;
				uniform float _UVDSpeed;
				uniform float2 _UVDScale;
				uniform float _UVDScaleUniform;
				uniform float _UVDStrength;
				uniform float _UVDCBSBias;
				uniform float _UVDCBSScale;
				uniform float _UVDLerp;
				uniform float _CutoutEro;
				uniform float _CutoutEroSSSmoothness;
				uniform sampler2D _Cutout;
				uniform float4 _Cutout_ST;
				uniform float4 _CutoutRGBASelect;
				uniform float _LUTErosion;
				uniform float _LUTRange;
				uniform float _LUTOffset;
				uniform float _EmissiveMult;
				uniform float _EroSSSmoothness;
				UNITY_DECLARE_DEPTH_TEXTURE( _CameraDepthTexture );
				uniform float4 _CameraDepthTexture_TexelSize;
				uniform float _DepthFade;
				uniform float _CameraDepthFadeLength;
				uniform float _CameraDepthFadeOffset;


				
				v2f vert( appdata v  )
				{
					UNITY_SETUP_INSTANCE_ID(v);
					v2f o;
					UNITY_INITIALIZE_OUTPUT(v2f,o);
					UNITY_TRANSFER_INSTANCE_ID(v,o);
					UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(o);

					float3 objectToViewPos = UnityObjectToViewPos( v.vertex.xyz );
					float eyeDepth = -objectToViewPos.z;
					o.ase_texcoord1.x = eyeDepth;
					
					o.ase_color = v.ase_color;
					o.ase_texcoord = v.ase_texcoord;
					
					//setting value to unused interpolator channels and avoid initialization warnings
					o.ase_texcoord1.yzw = 0;

					#ifdef ASE_ABSOLUTE_VERTEX_POS
						float3 defaultVertexValue = v.vertex.xyz;
					#else
						float3 defaultVertexValue = float3(0, 0, 0);
					#endif
					float3 vertexValue = defaultVertexValue;
					#ifdef ASE_ABSOLUTE_VERTEX_POS
						v.vertex.xyz = vertexValue;
					#else
						v.vertex.xyz += vertexValue;
					#endif
					v.vertex.w = 1;
					v.normal = v.normal;
					v.tangent = v.tangent;

					o.pos = UnityObjectToClipPos( v.vertex );

					#if defined( ASE_SHADOWS )
						UNITY_TRANSFER_SHADOW( o, v.texcoord );
					#endif
					return o;
				}

				half4 frag( v2f IN 
							#if defined( ASE_WRITE_DEPTH )
								, out float outputDepth : SV_Depth
							#endif
				) : SV_Target
				{
					UNITY_SETUP_INSTANCE_ID( IN );
					UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( IN );

					float4 ScreenPosNorm = float4( IN.pos.xy * ( _ScreenParams.zw - 1.0 ), IN.pos.zw );
					float4 ClipPos = ComputeClipSpacePosition( ScreenPosNorm.xy, IN.pos.z ) * IN.pos.w;
					float4 ScreenPos = ComputeScreenPos( ClipPos );

					float2 temp_cast_0 = (_LUTPan).xx;
					float2 texCoord18 = IN.ase_texcoord.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner25 = ( 1.0 * _Time.y * _UVPan + ( texCoord18 * _UVScale ));
					float2 texCoord10 = IN.ase_texcoord.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner14 = ( 1.0 * _Time.y * ( _UVDPan * _UVDSpeed ) + ( texCoord10 * ( _UVDScale * _UVDScaleUniform ) ));
					float2 lerpResult24 = lerp( float2( 0,0 ) , ( ( (( tex2D( _UVDTexture, panner14 ).rgb * _UVDStrength )).xy + _UVDCBSBias ) * _UVDCBSScale ) , _UVDLerp);
					float randoff155 = IN.ase_texcoord.w;
					float2 uv_Cutout = IN.ase_texcoord.xy * _Cutout_ST.xy + _Cutout_ST.zw;
					float dotResult143 = dot( tex2D( _Cutout, uv_Cutout ) , _CutoutRGBASelect );
					float smoothstepResult150 = smoothstep( _CutoutEro , ( _CutoutEro + _CutoutEroSSSmoothness ) , saturate( dotResult143 ));
					float4 temp_output_151_0 = saturate( ( tex2D( _MainTexture, ( ( panner25 + lerpResult24 ) + randoff155 ) ) * saturate( smoothstepResult150 ) ) );
					float4 temp_cast_2 = (IN.ase_texcoord.z).xxxx;
					float4 temp_cast_3 = (( IN.ase_texcoord.z + 1.0 )).xxxx;
					float4 smoothstepResult75 = smoothstep( temp_cast_2 , temp_cast_3 , temp_output_151_0);
					float4 lerpResult73 = lerp( temp_output_151_0 , saturate( smoothstepResult75 ) , _LUTErosion);
					float2 panner67 = ( 1.0 * _Time.y * temp_cast_0 + ( ( lerpResult73 * _LUTRange ) + _LUTOffset ).rg);
					
					float4 temp_cast_6 = (IN.ase_texcoord.z).xxxx;
					float4 temp_cast_7 = (( IN.ase_texcoord.z + _EroSSSmoothness )).xxxx;
					float4 smoothstepResult70 = smoothstep( temp_cast_6 , temp_cast_7 , temp_output_151_0);
					float screenDepth129 = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE( _CameraDepthTexture, ScreenPosNorm.xy ));
					float distanceDepth129 = saturate( ( screenDepth129 - LinearEyeDepth( ScreenPosNorm.z ) ) / ( _DepthFade ) );
					float eyeDepth = IN.ase_texcoord1.x;
					float cameraDepthFade135 = (( eyeDepth -_ProjectionParams.y - _CameraDepthFadeOffset ) / _CameraDepthFadeLength);
					float4 OP139 = saturate( ( saturate( ( saturate( ( IN.ase_color.a * saturate( smoothstepResult70 ) ) ) * saturate( distanceDepth129 ) ) ) * saturate( cameraDepthFade135 ) ) );
					

					float3 Color = ( ( IN.ase_color * tex2D( _LUT, panner67 ) ) * _EmissiveMult ).rgb;
					float Alpha = OP139.r;
					half AlphaClipThreshold = 0.5;
					half AlphaClipThresholdShadow = 0.5;

					#if defined( ASE_WRITE_DEPTH )
						outputDepth = IN.pos.z;
					#endif

					#ifdef _ALPHATEST_ON
						clip( Alpha - AlphaClipThreshold );
					#endif

				#if defined( ASE_SURFACE_TRANSPARENT ) || defined( ASE_OPAQUE_KEEP_ALPHA )
					return half4( Color, Alpha );
				#else
					return half4( Color, 1.0 );
				#endif
				}
			ENDCG
		}

		
		Pass
		{
			
			Name "ShadowCaster"
			Tags { "LightMode"="ShadowCaster" }

			ZWrite On
			ZTest LEqual
			AlphaToMask Off

			CGPROGRAM
				#define ASE_SURFACE_TRANSPARENT
				#define ASE_VERSION 19912

				#pragma vertex vert
				#pragma fragment frag
				#pragma multi_compile_shadowcaster
				#ifndef UNITY_PASS_SHADOWCASTER
					#define UNITY_PASS_SHADOWCASTER
				#endif
				#include "UnityCG.cginc"

				#include "UnityShaderVariables.cginc"
				#define ASE_NEEDS_TEXTURE_COORDINATES0
				#define ASE_NEEDS_FRAG_TEXTURE_COORDINATES0
				#define ASE_NEEDS_VERT_POSITION


				#if defined(ASE_WRITE_DEPTH_CONSERVATIVE) && (SHADER_TARGET >= 45)
					#define ASE_SV_DEPTH SV_DepthLessEqual
					#define ASE_SV_POSITION_QUALIFIERS linear noperspective centroid
				#else
					#define ASE_SV_DEPTH SV_Depth
					#define ASE_SV_POSITION_QUALIFIERS
				#endif

				struct appdata
				{
					float4 vertex : POSITION;
					float3 normal : NORMAL;
					float4 tangent : TANGENT;
					float4 ase_color : COLOR;
					float4 ase_texcoord : TEXCOORD0;
					UNITY_VERTEX_INPUT_INSTANCE_ID
				};

				struct v2f
				{
					ASE_SV_POSITION_QUALIFIERS UNITY_POSITION( pos );
					V2F_SHADOW_CASTER_NOPOS
					float4 ase_color : COLOR;
					float4 ase_texcoord1 : TEXCOORD1;
					float4 ase_texcoord2 : TEXCOORD2;
					float4 ase_texcoord3 : TEXCOORD3;
					UNITY_VERTEX_INPUT_INSTANCE_ID
					UNITY_VERTEX_OUTPUT_STEREO
				};

				#ifdef UNITY_STANDARD_USE_DITHER_MASK
					sampler3D _DitherMaskLOD;
				#endif

				uniform float _Cull1;
				uniform float _Src1;
				uniform float _Dst1;
				uniform float _ZTest1;
				uniform float _ZWrite1;
				uniform float _EroSSSmoothness;
				uniform sampler2D _MainTexture;
				uniform float2 _UVPan;
				uniform float2 _UVScale;
				uniform sampler2D _UVDTexture;
				uniform float2 _UVDPan;
				uniform float _UVDSpeed;
				uniform float2 _UVDScale;
				uniform float _UVDScaleUniform;
				uniform float _UVDStrength;
				uniform float _UVDCBSBias;
				uniform float _UVDCBSScale;
				uniform float _UVDLerp;
				uniform float _CutoutEro;
				uniform float _CutoutEroSSSmoothness;
				uniform sampler2D _Cutout;
				uniform float4 _Cutout_ST;
				uniform float4 _CutoutRGBASelect;
				UNITY_DECLARE_DEPTH_TEXTURE( _CameraDepthTexture );
				uniform float4 _CameraDepthTexture_TexelSize;
				uniform float _DepthFade;
				uniform float _CameraDepthFadeLength;
				uniform float _CameraDepthFadeOffset;


				
				v2f vert( appdata v  )
				{
					UNITY_SETUP_INSTANCE_ID( v );
					v2f o;
					UNITY_INITIALIZE_OUTPUT( v2f, o );
					UNITY_TRANSFER_INSTANCE_ID( v, o );
					UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( o );

					float4 ase_positionCS = UnityObjectToClipPos( v.vertex );
					float4 screenPos = ComputeScreenPos( ase_positionCS );
					o.ase_texcoord2 = screenPos;
					float3 objectToViewPos = UnityObjectToViewPos( v.vertex.xyz );
					float eyeDepth = -objectToViewPos.z;
					o.ase_texcoord3.x = eyeDepth;
					
					o.ase_color = v.ase_color;
					o.ase_texcoord1 = v.ase_texcoord;
					
					//setting value to unused interpolator channels and avoid initialization warnings
					o.ase_texcoord3.yzw = 0;

					#ifdef ASE_ABSOLUTE_VERTEX_POS
						float3 defaultVertexValue = v.vertex.xyz;
					#else
						float3 defaultVertexValue = float3(0, 0, 0);
					#endif
					float3 vertexValue = defaultVertexValue;
					#ifdef ASE_ABSOLUTE_VERTEX_POS
						v.vertex.xyz = vertexValue;
					#else
						v.vertex.xyz += vertexValue;
					#endif
					v.vertex.w = 1;
					v.normal = v.normal;
					v.tangent = v.tangent;

					TRANSFER_SHADOW_CASTER_NORMALOFFSET(o)
					return o;
				}

				half4 frag( v2f IN 
							#if defined( ASE_WRITE_DEPTH )
								, out float outputDepth : SV_Depth
							#endif
							) : SV_Target
				{
					UNITY_SETUP_INSTANCE_ID(IN);

					#ifdef LOD_FADE_CROSSFADE
						UNITY_APPLY_DITHER_CROSSFADE(IN.pos.xy);
					#endif

					float4 temp_cast_0 = (IN.ase_texcoord1.z).xxxx;
					float4 temp_cast_1 = (( IN.ase_texcoord1.z + _EroSSSmoothness )).xxxx;
					float2 texCoord18 = IN.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner25 = ( 1.0 * _Time.y * _UVPan + ( texCoord18 * _UVScale ));
					float2 texCoord10 = IN.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner14 = ( 1.0 * _Time.y * ( _UVDPan * _UVDSpeed ) + ( texCoord10 * ( _UVDScale * _UVDScaleUniform ) ));
					float2 lerpResult24 = lerp( float2( 0,0 ) , ( ( (( tex2D( _UVDTexture, panner14 ).rgb * _UVDStrength )).xy + _UVDCBSBias ) * _UVDCBSScale ) , _UVDLerp);
					float randoff155 = IN.ase_texcoord1.w;
					float2 uv_Cutout = IN.ase_texcoord1.xy * _Cutout_ST.xy + _Cutout_ST.zw;
					float dotResult143 = dot( tex2D( _Cutout, uv_Cutout ) , _CutoutRGBASelect );
					float smoothstepResult150 = smoothstep( _CutoutEro , ( _CutoutEro + _CutoutEroSSSmoothness ) , saturate( dotResult143 ));
					float4 temp_output_151_0 = saturate( ( tex2D( _MainTexture, ( ( panner25 + lerpResult24 ) + randoff155 ) ) * saturate( smoothstepResult150 ) ) );
					float4 smoothstepResult70 = smoothstep( temp_cast_0 , temp_cast_1 , temp_output_151_0);
					float4 screenPos = IN.ase_texcoord2;
					float4 ase_positionSSNorm = screenPos / screenPos.w;
					ase_positionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_positionSSNorm.z : ase_positionSSNorm.z * 0.5 + 0.5;
					float screenDepth129 = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE( _CameraDepthTexture, ase_positionSSNorm.xy ));
					float distanceDepth129 = saturate( ( screenDepth129 - LinearEyeDepth( ase_positionSSNorm.z ) ) / ( _DepthFade ) );
					float eyeDepth = IN.ase_texcoord3.x;
					float cameraDepthFade135 = (( eyeDepth -_ProjectionParams.y - _CameraDepthFadeOffset ) / _CameraDepthFadeLength);
					float4 OP139 = saturate( ( saturate( ( saturate( ( IN.ase_color.a * saturate( smoothstepResult70 ) ) ) * saturate( distanceDepth129 ) ) ) * saturate( cameraDepthFade135 ) ) );
					

					float Alpha = OP139.r;
					half AlphaClipThreshold = 0.5;
					half AlphaClipThresholdShadow = 0.5;

					#if defined( ASE_WRITE_DEPTH )
						outputDepth = IN.pos.z;
					#endif

					#ifdef _ALPHATEST_SHADOW_ON
						if (unity_LightShadowBias.z != 0.0)
							clip(Alpha - AlphaClipThresholdShadow);
						#ifdef _ALPHATEST_ON
						else
							clip(Alpha - AlphaClipThreshold);
						#endif
					#else
						#ifdef _ALPHATEST_ON
							clip(Alpha - AlphaClipThreshold);
						#endif
					#endif

					#ifdef UNITY_STANDARD_USE_DITHER_MASK
						half alphaRef = tex3D(_DitherMaskLOD, float3(IN.pos.xy*0.25,Alpha*0.9375)).a;
						clip(alphaRef - 0.01);
					#endif

					SHADOW_CASTER_FRAGMENT(IN)
				}
			ENDCG
		}
		
	}
	CustomEditor "AmplifyShaderEditor.MaterialInspector"
	
	Fallback Off
}
/*ASEBEGIN
Version=19912
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":11,"pos":[-9728,1024],"params":["Inherit","False","Property","_UVDScale","UV D Scale","12","0","Create","True","0","0","0","False","0","False","Object","-1","","1,1","2,2","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":82,"pos":[-9728,1280],"params":["Inherit","False","Property","_UVDScaleUniform","UV D Scale Uniform","13","0","Create","True","0","0","0","False","0","False","Object","-1","","1","2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.TextureCoordinatesNode, AmplifyShaderEditor","id":10,"pos":[-10112,896],"params":["Inherit","False","0","-1","2","3","2","SAMPLER2D","","False","0","FLOAT2","1,1","False","1","FLOAT2","0,0","False","5","FLOAT2","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":12,"pos":[-9472,1024],"params":["Inherit","False","Property","_UVDPan","UV D Pan","10","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","0.3,0","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":112,"pos":[-9728,1152],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":83,"pos":[-9472,1280],"params":["Inherit","False","Property","_UVDSpeed","UV D Speed","14","0","Create","True","0","0","0","False","0","False","Object","-1","","1","2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":13,"pos":[-9728,896],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":110,"pos":[-9472,1152],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.PannerNode, AmplifyShaderEditor","id":14,"pos":[-9472,896],"params":["Inherit","False","3","0","FLOAT2","0,0","False","2","FLOAT2","0,0","False","1","FLOAT","1","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.TexturePropertyNode, AmplifyShaderEditor","id":84,"pos":[-9216,1152],"params":["Inherit","True","Property","_UVDTexture","UV D Texture","11","0","Create","True","0","0","0","False","3","Space(33)","Header(Distortion Texture)","Space(13)","False","","None","None","False","white","Auto","Texture2D","False","-1","0","2","SAMPLER2D","0","SAMPLERSTATE","1"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":15,"pos":[-9216,896],"params":["Inherit","True","Property","_UVDTex","UV D Tex","15","0","Create","True","0","0","0","False","3","Space(33)","Header(Distortion Texture)","Space(33)","False","","-1","None","None","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":86,"pos":[-8832,1024],"params":["Inherit","False","Property","_UVDStrength","UV D Strength","15","0","Create","True","0","0","0","False","0","False","Object","-1","","0.25","0.25","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":111,"pos":[-8832,896],"params":["Inherit","False","2","2","0","FLOAT3","0,0,0","False","1","FLOAT","0","False","1","FLOAT3","0"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":16,"pos":[-9344,640],"params":["Inherit","False","Property","_UVScale","UV Scale","9","0","Create","True","0","0","0","False","0","False","Object","-1","","1,1","1,1","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.TextureCoordinatesNode, AmplifyShaderEditor","id":18,"pos":[-9600,512],"params":["Inherit","False","0","-1","2","3","2","SAMPLER2D","","False","0","FLOAT2","1,1","False","1","FLOAT2","0,0","False","5","FLOAT2","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":91,"pos":[-8320,1152],"params":["Inherit","False","Property","_UVDCBSBias","UV D CBS Bias","16","0","Create","True","0","0","0","False","0","False","Object","-1","","-0.5","-0.25","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":92,"pos":[-8320,1280],"params":["Inherit","False","Property","_UVDCBSScale","UV D CBS Scale","17","0","Create","True","0","0","0","False","0","False","Object","-1","","2","2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.ComponentMaskNode, AmplifyShaderEditor","id":17,"pos":[-8576,896],"params":["Inherit","False","True","True","False","False","1","0","FLOAT3","0,0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":142,"pos":[-7296,1024],"params":["Inherit","True","Property","_Cutout","Cutout","19","0","Create","True","0","0","0","False","3","Space(33)","Header(Cutout)","Space(13)","False","","-1","7e505bb275e04ac4892e0fe7abe90a2d","7e505bb275e04ac4892e0fe7abe90a2d","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.Vector4Node, AmplifyShaderEditor","id":145,"pos":[-6912,1152],"params":["Inherit","False","Property","_CutoutRGBASelect","Cutout RGBA Select","20","0","Create","True","0","0","0","False","0","False","Object","-1","","0,1,0,0","0,1,0,0","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":19,"pos":[-7936,768],"params":["Inherit","False","Constant","_Vector0","Vector 0","8","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","0,0","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":20,"pos":[-9344,512],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":21,"pos":[-9088,640],"params":["Inherit","False","Property","_UVPan","UV Pan","8","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","0,0","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":22,"pos":[-7680,896],"params":["Inherit","False","Property","_UVDLerp","UV D Lerp","18","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0.02","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.FunctionNode, AmplifyShaderEditor","id":23,"pos":[-8192,896],"params":["Inherit","False","ConstantBiasScale","-1","","3","63208df05c83e8e49a48ffbdce2e43a0","0","3","3","FLOAT2","0,0","False","1","FLOAT","-0.25","False","2","FLOAT","2","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.TexCoordVertexDataNode, AmplifyShaderEditor","id":28,"pos":[-5632,1408],"params":["Inherit","False","0","4","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.DotProductOpNode, AmplifyShaderEditor","id":143,"pos":[-6912,1024],"params":["Inherit","False","2","0","COLOR","0,0,0,0","False","1","FLOAT4","0,0,0,0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":148,"pos":[-6528,1536],"params":["Inherit","False","Property","_CutoutEroSSSmoothness","Cutout Ero SS Smoothness","22","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0.1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.LerpOp, AmplifyShaderEditor","id":24,"pos":[-7680,768],"params":["Inherit","False","3","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.PannerNode, AmplifyShaderEditor","id":25,"pos":[-9088,512],"params":["Inherit","False","3","0","FLOAT2","0,0","False","2","FLOAT2","0,0","False","1","FLOAT","1","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":155,"pos":[-5431.663,1684.976],"params":["Inherit","False","randoff","-1","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":144,"pos":[-6656,1024],"params":["Inherit","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":149,"pos":[-6528,1408],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":153,"pos":[-6912,1408],"params":["Inherit","False","Property","_CutoutEro","Cutout Ero","21","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0.1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":26,"pos":[-7680,512],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":156,"pos":[-7526.249,369.8944],"params":["Inherit","False","155","randoff","1","0","OBJECT","","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SmoothstepOpNode, AmplifyShaderEditor","id":150,"pos":[-6400,1024],"params":["Inherit","False","3","0","FLOAT","0","False","1","FLOAT","0","False","2","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":154,"pos":[-7552,512],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":27,"pos":[-7296,512],"params":["Inherit","True","Property","_MainTexture","Main Texture","7","0","Create","True","0","0","0","False","3","Space(33)","Header(Main Texture)","Space(13)","False","","-1","7ee4bd8c5c91e724394a8723ddeed8cc","7ee4bd8c5c91e724394a8723ddeed8cc","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":147,"pos":[-6144,1024],"params":["Inherit","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":146,"pos":[-6400,512],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":72,"pos":[-5120,1664],"params":["Inherit","False","Property","_EroSSSmoothness","Ero SS Smoothness","6","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0.1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":71,"pos":[-5120,1536],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":151,"pos":[-6144,512],"params":["Inherit","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":127,"pos":[-3012.778,1123.87],"params":["Inherit","False","789.5215","694","Depth Fade","6","132","131","130","129","128","141","","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.SmoothstepOpNode, AmplifyShaderEditor","id":70,"pos":[-4992,1152],"params":["Inherit","False","3","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","2","COLOR","1,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.VertexColorNode, AmplifyShaderEditor","id":37,"pos":[-3712,0],"params":["Inherit","False","0","5","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":38,"pos":[-4480,1152],"params":["Inherit","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":128,"pos":[-2964.778,1699.87],"params":["Inherit","False","Property","_DepthFade","Depth Fade","25","0","Create","True","0","0","0","False","3","Space(33)","Header(Depth Fade)","Space(13)","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":126,"pos":[-2124.778,1123.87],"params":["Inherit","False","484","675","Cam Depth Fade","6","138","137","136","135","134","133","Cam Depth Fade","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":41,"pos":[-3456,512],"params":["Inherit","True","2","2","0","FLOAT","0","False","1","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.DepthFade, AmplifyShaderEditor","id":129,"pos":[-2964.778,1571.87],"params":["Inherit","False","True","True","False","2","1","FLOAT3","0,0,0","False","0","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":130,"pos":[-2708.778,1571.87],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":133,"pos":[-2068.778,1683.87],"params":["Inherit","False","Property","_CameraDepthFadeOffset","Camera Depth Fade Offset","24","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":134,"pos":[-2068.778,1555.87],"params":["Inherit","False","Property","_CameraDepthFadeLength","Camera Depth Fade Length","23","0","Create","True","0","0","0","False","3","Space(33)","Header(Camera Depth Fade)","Space(13)","False","Object","-1","","3","3","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":141,"pos":[-2909.494,1243.599],"params":["Inherit","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":131,"pos":[-2580.778,1171.87],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.CameraDepthFade, AmplifyShaderEditor","id":135,"pos":[-2068.778,1427.87],"params":["Inherit","False","3","2","FLOAT3","0,0,0","False","0","FLOAT","1","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":132,"pos":[-2372.778,1171.87],"params":["Inherit","False","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":136,"pos":[-1812.778,1427.87],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":137,"pos":[-2068.778,1171.87],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":138,"pos":[-1940.778,1171.87],"params":["Inherit","False","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":49,"pos":[459.26,31.68577],"params":["Inherit","False","1238","166","Auto Register Variables","5","54","53","52","51","50","Lush was here! <3","0.4872068,0.2971698,1,1","0","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":139,"pos":[-1540.165,1205.167],"params":["Inherit","False","OP","-1","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":50,"pos":[507.2599,79.68589],"params":["Inherit","False","Property","_Cull1","Cull","26","0","Create","True","0","0","0","True","3","Space(13)","Header(AR)","Space(13)","False","Object","-1","","2","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":51,"pos":[763.2599,79.68589],"params":["Inherit","False","Property","_Src1","Src","27","0","Create","True","0","0","0","True","0","False","Object","-1","","5","5","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":52,"pos":[1019.26,79.68589],"params":["Inherit","False","Property","_Dst1","Dst","28","0","Create","True","0","0","0","True","0","False","Object","-1","","10","10","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":53,"pos":[1531.26,79.68589],"params":["Inherit","False","Property","_ZTest1","ZTest","30","0","Create","True","0","0","0","True","0","False","Object","-1","","2","2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":54,"pos":[1275.26,79.68589],"params":["Inherit","False","Property","_ZWrite1","ZWrite","29","0","Create","True","0","0","0","True","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":64,"pos":[-4480,512],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":65,"pos":[-4736,512],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.PannerNode, AmplifyShaderEditor","id":67,"pos":[-4224,512],"params":["Inherit","False","3","0","FLOAT2","0,0","False","2","FLOAT2","0,0","False","1","FLOAT","1","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":68,"pos":[-4480,384],"params":["Inherit","False","Property","_LUTOffset","LUT Offset","3","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":69,"pos":[-4224,384],"params":["Inherit","False","Property","_LUTPan","LUT Pan","4","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.LerpOp, AmplifyShaderEditor","id":73,"pos":[-5120,512],"params":["Inherit","False","3","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","2","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":66,"pos":[-4736,384],"params":["Inherit","False","Property","_LUTRange","LUT Range","2","0","Create","True","0","0","0","False","0","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":74,"pos":[-5120,384],"params":["Inherit","False","Property","_LUTErosion","LUT Erosion","5","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SmoothstepOpNode, AmplifyShaderEditor","id":75,"pos":[-4992,896],"params":["Inherit","False","3","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","2","COLOR","1,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":77,"pos":[-4736,896],"params":["Inherit","False","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":46,"pos":[-3456,0],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":95,"pos":[-1920,128],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":62,"pos":[-1920,256],"params":["Inherit","False","Property","_EmissiveMult","Emissive Mult","0","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":140,"pos":[-232,232],"params":["Inherit","False","139","OP","1","0","OBJECT","","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleSubtractOpNode, AmplifyShaderEditor","id":87,"pos":[-8320,640],"params":["Inherit","False","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":88,"pos":[-8608,704],"params":["Inherit","False","Constant","_Float0","Float 0","28","0","Create","True","0","0","0","False","0","False","Object","-1","","0.5","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":89,"pos":[-7824,640],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":90,"pos":[-8064,640],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":63,"pos":[-3968,512],"params":["Inherit","True","Property","_LUT","LUT","1","0","Create","True","0","0","0","False","3","Space(33)","Header(LUT Texture)","Space(13)","False","","-1","None","None","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":76,"pos":[-4992,1024],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":168,"pos":[0,0],"params":["Float","False","False","-1","3","AmplifyShaderEditor.MaterialInspector","0","1","New Amplify Shader","0770190933193b94aaa3065e307002fa","True","ExtraPrePass","0","0","ExtraPrePass","6","False","True","1","1","False","","0","False","","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","False","False","False","True","1","RenderType=Opaque=RenderType","True","3","True","12","all","0","False","True","1","1","False","","0","False","","0","1","False","","0","False","","False","False","False","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","True","3","False","","True","True","0","False","","0","False","","False","True","1","LightMode=ForwardBase","False","False","0","","0","0","Standard","0","False","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":169,"pos":[0,0],"params":["Float","False","True","-1","3","AmplifyShaderEditor.MaterialInspector","0","7","Vefects/SH_Vefects_BIRP_Wind_Dust_Specs_01_Unlit","0770190933193b94aaa3065e307002fa","True","Unlit","0","1","Unlit","8","True","True","1","1","True","_Src1","0","True","_Dst1","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","True","True","0","True","_Cull1","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","True","True","1","True","_ZWrite1","False","False","False","True","2","RenderType=Transparent=RenderType","Queue=Transparent=Queue=0","True","3","True","12","all","0","True","True","1","5","True","_Src1","10","True","_Dst1","1","1","False","","10","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","False","True","True","0","True","_Cull1","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","True","True","2","True","_ZWrite1","True","3","True","_ZTest1","True","True","0","False","","0","False","","False","True","1","LightMode=ForwardBase","False","False","0","","0","0","Standard","10","Surface","1","639221188989975064","  Keep Alpha","0","0","  Blend","0","0","Alpha Clipping","0","0","  Use Shadow Threshold","0","0","Cast Shadows","1","0","Write Depth","0","0","  Conservative","0","0","Extra Pre Pass","0","0","Vertex Position","1","0","0","3","False","True","True","False","","False","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":170,"pos":[0,0],"params":["Float","False","False","-1","3","AmplifyShaderEditor.MaterialInspector","0","1","New Amplify Shader","0770190933193b94aaa3065e307002fa","True","ShadowCaster","0","2","ShadowCaster","0","False","True","1","1","False","","0","False","","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","False","False","False","True","1","RenderType=Opaque=RenderType","True","3","True","12","all","0","False","False","False","False","False","False","False","False","False","False","False","False","True","0","False","","False","False","False","False","False","False","False","False","False","False","False","False","False","True","1","False","","True","3","False","","False","False","True","1","LightMode=ShadowCaster","False","False","0","","0","0","Standard","0","False","0"]}
{"wire":[112,0,11,0]}
{"wire":[112,1,82,0]}
{"wire":[13,0,10,0]}
{"wire":[13,1,112,0]}
{"wire":[110,0,12,0]}
{"wire":[110,1,83,0]}
{"wire":[14,0,13,0]}
{"wire":[14,2,110,0]}
{"wire":[15,0,84,0]}
{"wire":[15,1,14,0]}
{"wire":[111,0,15,5]}
{"wire":[111,1,86,0]}
{"wire":[17,0,111,0]}
{"wire":[20,0,18,0]}
{"wire":[20,1,16,0]}
{"wire":[23,3,17,0]}
{"wire":[23,1,91,0]}
{"wire":[23,2,92,0]}
{"wire":[143,0,142,0]}
{"wire":[143,1,145,0]}
{"wire":[24,0,19,0]}
{"wire":[24,1,23,0]}
{"wire":[24,2,22,0]}
{"wire":[25,0,20,0]}
{"wire":[25,2,21,0]}
{"wire":[155,0,28,4]}
{"wire":[144,0,143,0]}
{"wire":[149,0,153,0]}
{"wire":[149,1,148,0]}
{"wire":[26,0,25,0]}
{"wire":[26,1,24,0]}
{"wire":[150,0,144,0]}
{"wire":[150,1,153,0]}
{"wire":[150,2,149,0]}
{"wire":[154,0,26,0]}
{"wire":[154,1,156,0]}
{"wire":[27,1,154,0]}
{"wire":[147,0,150,0]}
{"wire":[146,0,27,0]}
{"wire":[146,1,147,0]}
{"wire":[71,0,28,3]}
{"wire":[71,1,72,0]}
{"wire":[151,0,146,0]}
{"wire":[70,0,151,0]}
{"wire":[70,1,28,3]}
{"wire":[70,2,71,0]}
{"wire":[38,0,70,0]}
{"wire":[41,0,37,4]}
{"wire":[41,1,38,0]}
{"wire":[129,0,128,0]}
{"wire":[130,0,129,0]}
{"wire":[141,0,41,0]}
{"wire":[131,0,141,0]}
{"wire":[131,1,130,0]}
{"wire":[135,0,134,0]}
{"wire":[135,1,133,0]}
{"wire":[132,0,131,0]}
{"wire":[136,0,135,0]}
{"wire":[137,0,132,0]}
{"wire":[137,1,136,0]}
{"wire":[138,0,137,0]}
{"wire":[139,0,138,0]}
{"wire":[64,0,65,0]}
{"wire":[64,1,68,0]}
{"wire":[65,0,73,0]}
{"wire":[65,1,66,0]}
{"wire":[67,0,64,0]}
{"wire":[67,2,69,0]}
{"wire":[73,0,151,0]}
{"wire":[73,1,77,0]}
{"wire":[73,2,74,0]}
{"wire":[75,0,151,0]}
{"wire":[75,1,28,3]}
{"wire":[75,2,76,0]}
{"wire":[77,0,75,0]}
{"wire":[46,0,37,0]}
{"wire":[46,1,63,0]}
{"wire":[95,0,46,0]}
{"wire":[95,1,62,0]}
{"wire":[87,0,25,0]}
{"wire":[87,1,88,0]}
{"wire":[89,0,90,0]}
{"wire":[89,1,88,0]}
{"wire":[90,0,87,0]}
{"wire":[90,1,24,0]}
{"wire":[63,1,67,0]}
{"wire":[76,0,28,3]}
{"wire":[169,0,95,0]}
{"wire":[169,7,140,0]}
ASEEND*/
//CHKSM=2E1CFA655E710CD4CC13DD7E7A5E063E7E5D5E81