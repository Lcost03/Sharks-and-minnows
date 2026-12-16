// Made with Amplify Shader Editor v1.9.9.12
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "Vefects/SH_Vefects_BIRP_VFX_Wind_Flows_01_Unlit"
{
	Properties
	{
		_EmissionMultiply( "Emission Multiply", Float ) = 1
		_TextureColorMult( "Texture Color Mult", Float ) = 0
		_TextureColorRealMult( "Texture Color Real Mult", Float ) = 0
		[Space(33)][Header(Opacity Texture)][Space(13)] _OpacityTexture( "Opacity Texture", 2D ) = "white" {}
		_OpacityTextureChannel( "Opacity Texture Channel", Vector ) = ( 0, 1, 0, 0 )
		_OpacityTextureUVS( "Opacity Texture UV S", Vector ) = ( 1, 1, 0, 0 )
		[Space(33)][Header(Cutout)][Space(13)] _CutoutTexture( "Cutout Texture", 2D ) = "white" {}
		_CutoutTextureChannel( "Cutout Texture Channel", Vector ) = ( 0, 1, 0, 0 )
		_CutoutTextureUVS( "Cutout Texture UV S", Vector ) = ( 1, 1, 0, 0 )
		_CutoutTextureUVP( "Cutout Texture UV P", Vector ) = ( 0, 0, 0, 0 )
		[Space(33)][Header(Distortion)][Space(13)] _DistortionTexture( "Distortion Texture", 2D ) = "white" {}
		_DistortionTextureChannel( "Distortion Texture Channel", Vector ) = ( 0, 1, 0, 0 )
		_DistortionTextureUVP( "Distortion Texture UV P", Vector ) = ( 0, 0, 0, 0 )
		_DistortionTextureUVS( "Distortion Texture UV S", Vector ) = ( 1, 1, 0, 0 )
		_DistortionLerp( "Distortion Lerp", Float ) = 0
		_ErosionSmoothness( "Erosion Smoothness", Float ) = 1
		_ErosionCutoutSmoothness( "Erosion Cutout Smoothness", Float ) = 1
		[Space(33)][Header(Fresnel)][Space(13)] _FrScale( "Fr Scale", Float ) = 1
		_FrPower( "Fr Power", Float ) = 1
		_FrBias( "Fr Bias", Float ) = 0
		[Space(33)][Header(Depth Fade)][Space(13)] _DepthFade( "Depth Fade", Float ) = 1
		[Space(33)][Header(Camera Depth Fade)][Space(13)] _CameraDepthFadeLength( "Camera Depth Fade Length", Float ) = 3
		_CameraDepthFadeOffset( "Camera Depth Fade Offset", Float ) = 0
		[Space(13)][Header(AR)][Space(13)] _Cull( "Cull", Float ) = 2
		_Src( "Src", Float ) = 5
		_Dst( "Dst", Float ) = 10
		_ZWrite( "Z Write", Float ) = 0
		_ZTest( "Z Test", Float ) = 2

	}

	SubShader
	{
		

		

		Tags { "RenderType"="Transparent" "Queue"="Transparent" }

	LOD 0

		ZWrite [_ZWrite]
		Cull [_Cull]
		AlphaToMask Off
		ColorMask RGBA
		Blend One Zero, One Zero
		BlendOp Add, Add

		

		Blend [_Src] [_Dst], One Zero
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

			Cull [_Cull]
			ZWrite [_ZWrite]
			ZTest [_ZTest]
			Offset 0 , 0
			ColorMask RGBA
			Blend [_Src] [_Dst], One OneMinusSrcAlpha
			BlendOp Add, Add

			

			CGPROGRAM
				#define ASE_SURFACE_TRANSPARENT
				#define ASE_VERSION 19912

				#pragma vertex vert
				#pragma fragment frag
				#pragma multi_compile_instancing
				#include "UnityCG.cginc"

				#include "UnityShaderVariables.cginc"
				#define ASE_NEEDS_FRAG_COLOR
				#define ASE_NEEDS_TEXTURE_COORDINATES1
				#define ASE_NEEDS_FRAG_TEXTURE_COORDINATES1
				#define ASE_NEEDS_TEXTURE_COORDINATES0
				#define ASE_NEEDS_FRAG_TEXTURE_COORDINATES0
				#define ASE_NEEDS_VERT_NORMAL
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
					float4 ase_texcoord1 : TEXCOORD1;
					float4 ase_texcoord : TEXCOORD0;
					UNITY_VERTEX_INPUT_INSTANCE_ID
				};

				struct v2f
				{
					ASE_SV_POSITION_QUALIFIERS float4 pos : SV_POSITION;
					float4 ase_color : COLOR;
					float4 ase_texcoord : TEXCOORD0;
					float4 ase_texcoord1 : TEXCOORD1;
					float4 ase_texcoord2 : TEXCOORD2;
					float4 ase_texcoord3 : TEXCOORD3;
					UNITY_VERTEX_INPUT_INSTANCE_ID
					UNITY_VERTEX_OUTPUT_STEREO
				};

				uniform float _ZWrite;
				uniform float _ZTest;
				uniform float _Cull;
				uniform float _Src;
				uniform float _Dst;
				uniform float _ErosionSmoothness;
				uniform sampler2D _OpacityTexture;
				uniform float2 _OpacityTextureUVS;
				uniform sampler2D _DistortionTexture;
				uniform float2 _DistortionTextureUVP;
				uniform float2 _DistortionTextureUVS;
				uniform float4 _DistortionTextureChannel;
				uniform float _DistortionLerp;
				uniform float4 _OpacityTextureChannel;
				uniform float _TextureColorRealMult;
				uniform float _TextureColorMult;
				uniform float _EmissionMultiply;
				uniform float _FrBias;
				uniform float _FrScale;
				uniform float _FrPower;
				uniform float _ErosionCutoutSmoothness;
				uniform sampler2D _CutoutTexture;
				uniform float2 _CutoutTextureUVP;
				uniform float2 _CutoutTextureUVS;
				uniform float4 _CutoutTextureChannel;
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

					float3 ase_positionWS = mul( unity_ObjectToWorld, float4( ( v.vertex ).xyz, 1 ) ).xyz;
					o.ase_texcoord2.xyz = ase_positionWS;
					float3 ase_normalWS = UnityObjectToWorldNormal( v.normal );
					o.ase_texcoord3.xyz = ase_normalWS;
					float3 objectToViewPos = UnityObjectToViewPos( v.vertex.xyz );
					float eyeDepth = -objectToViewPos.z;
					o.ase_texcoord2.w = eyeDepth;
					
					o.ase_color = v.ase_color;
					o.ase_texcoord = v.ase_texcoord1;
					o.ase_texcoord1 = v.ase_texcoord;
					
					//setting value to unused interpolator channels and avoid initialization warnings
					o.ase_texcoord3.w = 0;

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

					float eros156 = IN.ase_texcoord.z;
					float2 texCoord40 = IN.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
					float manupan161 = IN.ase_texcoord1.w;
					float2 appendResult120 = (float2(0.0 , manupan161));
					float randoff157 = IN.ase_texcoord.w;
					float2 texCoord28 = IN.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner32 = ( 1.0 * _Time.y * _DistortionTextureUVP + ( texCoord28 * _DistortionTextureUVS ));
					float dotResult35 = dot( tex2D( _DistortionTexture, panner32 ) , _DistortionTextureChannel );
					float2 temp_cast_1 = (saturate( dotResult35 )).xx;
					float2 lerpResult39 = lerp( float2( 0,0 ) , temp_cast_1 , _DistortionLerp);
					float4 tex2DNode44 = tex2D( _OpacityTexture, ( ( ( ( texCoord40 * _OpacityTextureUVS ) + appendResult120 ) + randoff157 ) + lerpResult39 ) );
					float dotResult48 = dot( tex2DNode44 , _OpacityTextureChannel );
					float smoothstepResult67 = smoothstep( eros156 , ( eros156 + _ErosionSmoothness ) , saturate( dotResult48 ));
					float temp_output_77_0 = saturate( smoothstepResult67 );
					float4 temp_cast_3 = (temp_output_77_0).xxxx;
					float4 lerpResult66 = lerp( temp_cast_3 , tex2DNode44 , _TextureColorRealMult);
					float4 lerpResult63 = lerp( IN.ase_color , ( IN.ase_color * lerpResult66 ) , _TextureColorMult);
					float4 em174 = ( lerpResult63 * _EmissionMultiply );
					
					float3 ase_positionWS = IN.ase_texcoord2.xyz;
					float3 ase_viewVectorWS = ( ( unity_OrthoParams.w == 0 ) ? _WorldSpaceCameraPos - ase_positionWS : UNITY_MATRIX_V[ 2 ].xyz );
					float3 ase_viewDirWS = normalize( ase_viewVectorWS );
					float3 ase_normalWS = IN.ase_texcoord3.xyz;
					float fresnelNdotV131 = dot( ase_normalWS, ase_viewDirWS );
					float fresnelNode131 = ( _FrBias + _FrScale * pow( max( 1.0 - fresnelNdotV131 , 0.0001 ), _FrPower ) );
					float2 texCoord43 = IN.ase_texcoord1.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner49 = ( 1.0 * _Time.y * _CutoutTextureUVP + ( texCoord43 * _CutoutTextureUVS ));
					float dotResult55 = dot( tex2D( _CutoutTexture, panner49 ) , _CutoutTextureChannel );
					float smoothstepResult105 = smoothstep( 0.0 , ( 0.0 + _ErosionCutoutSmoothness ) , saturate( dotResult55 ));
					float screenDepth87 = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE( _CameraDepthTexture, ScreenPosNorm.xy ));
					float distanceDepth87 = saturate( ( screenDepth87 - LinearEyeDepth( ScreenPosNorm.z ) ) / ( _DepthFade ) );
					float eyeDepth = IN.ase_texcoord2.w;
					float cameraDepthFade148 = (( eyeDepth -_ProjectionParams.y - _CameraDepthFadeOffset ) / _CameraDepthFadeLength);
					float OP146 = saturate( ( saturate( ( 1.0 - saturate( fresnelNode131 ) ) ) * saturate( ( saturate( ( saturate( ( saturate( ( temp_output_77_0 * IN.ase_color.a ) ) * saturate( smoothstepResult105 ) ) ) * saturate( distanceDepth87 ) ) ) * saturate( cameraDepthFade148 ) ) ) ) );
					

					float3 Color = em174.rgb;
					float Alpha = OP146;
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
				#define ASE_NEEDS_VERT_NORMAL
				#define ASE_NEEDS_TEXTURE_COORDINATES1
				#define ASE_NEEDS_FRAG_TEXTURE_COORDINATES1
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
					float4 ase_texcoord1 : TEXCOORD1;
					float4 ase_texcoord : TEXCOORD0;
					float4 ase_color : COLOR;
					UNITY_VERTEX_INPUT_INSTANCE_ID
				};

				struct v2f
				{
					ASE_SV_POSITION_QUALIFIERS UNITY_POSITION( pos );
					V2F_SHADOW_CASTER_NOPOS
					float4 ase_texcoord1 : TEXCOORD1;
					float4 ase_texcoord2 : TEXCOORD2;
					float4 ase_texcoord3 : TEXCOORD3;
					float4 ase_texcoord4 : TEXCOORD4;
					float4 ase_color : COLOR;
					float4 ase_texcoord5 : TEXCOORD5;
					UNITY_VERTEX_INPUT_INSTANCE_ID
					UNITY_VERTEX_OUTPUT_STEREO
				};

				#ifdef UNITY_STANDARD_USE_DITHER_MASK
					sampler3D _DitherMaskLOD;
				#endif

				uniform float _ZWrite;
				uniform float _ZTest;
				uniform float _Cull;
				uniform float _Src;
				uniform float _Dst;
				uniform float _FrBias;
				uniform float _FrScale;
				uniform float _FrPower;
				uniform float _ErosionSmoothness;
				uniform sampler2D _OpacityTexture;
				uniform float2 _OpacityTextureUVS;
				uniform sampler2D _DistortionTexture;
				uniform float2 _DistortionTextureUVP;
				uniform float2 _DistortionTextureUVS;
				uniform float4 _DistortionTextureChannel;
				uniform float _DistortionLerp;
				uniform float4 _OpacityTextureChannel;
				uniform float _ErosionCutoutSmoothness;
				uniform sampler2D _CutoutTexture;
				uniform float2 _CutoutTextureUVP;
				uniform float2 _CutoutTextureUVS;
				uniform float4 _CutoutTextureChannel;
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

					float3 ase_positionWS = mul( unity_ObjectToWorld, float4( ( v.vertex ).xyz, 1 ) ).xyz;
					o.ase_texcoord1.xyz = ase_positionWS;
					float3 ase_normalWS = UnityObjectToWorldNormal( v.normal );
					o.ase_texcoord2.xyz = ase_normalWS;
					float4 ase_positionCS = UnityObjectToClipPos( v.vertex );
					float4 screenPos = ComputeScreenPos( ase_positionCS );
					o.ase_texcoord5 = screenPos;
					float3 objectToViewPos = UnityObjectToViewPos( v.vertex.xyz );
					float eyeDepth = -objectToViewPos.z;
					o.ase_texcoord1.w = eyeDepth;
					
					o.ase_texcoord3 = v.ase_texcoord1;
					o.ase_texcoord4 = v.ase_texcoord;
					o.ase_color = v.ase_color;
					
					//setting value to unused interpolator channels and avoid initialization warnings
					o.ase_texcoord2.w = 0;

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

					float3 ase_positionWS = IN.ase_texcoord1.xyz;
					float3 ase_viewVectorWS = ( ( unity_OrthoParams.w == 0 ) ? _WorldSpaceCameraPos - ase_positionWS : UNITY_MATRIX_V[ 2 ].xyz );
					float3 ase_viewDirWS = normalize( ase_viewVectorWS );
					float3 ase_normalWS = IN.ase_texcoord2.xyz;
					float fresnelNdotV131 = dot( ase_normalWS, ase_viewDirWS );
					float fresnelNode131 = ( _FrBias + _FrScale * pow( max( 1.0 - fresnelNdotV131 , 0.0001 ), _FrPower ) );
					float eros156 = IN.ase_texcoord3.z;
					float2 texCoord40 = IN.ase_texcoord4.xy * float2( 1,1 ) + float2( 0,0 );
					float manupan161 = IN.ase_texcoord4.w;
					float2 appendResult120 = (float2(0.0 , manupan161));
					float randoff157 = IN.ase_texcoord3.w;
					float2 texCoord28 = IN.ase_texcoord4.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner32 = ( 1.0 * _Time.y * _DistortionTextureUVP + ( texCoord28 * _DistortionTextureUVS ));
					float dotResult35 = dot( tex2D( _DistortionTexture, panner32 ) , _DistortionTextureChannel );
					float2 temp_cast_1 = (saturate( dotResult35 )).xx;
					float2 lerpResult39 = lerp( float2( 0,0 ) , temp_cast_1 , _DistortionLerp);
					float4 tex2DNode44 = tex2D( _OpacityTexture, ( ( ( ( texCoord40 * _OpacityTextureUVS ) + appendResult120 ) + randoff157 ) + lerpResult39 ) );
					float dotResult48 = dot( tex2DNode44 , _OpacityTextureChannel );
					float smoothstepResult67 = smoothstep( eros156 , ( eros156 + _ErosionSmoothness ) , saturate( dotResult48 ));
					float temp_output_77_0 = saturate( smoothstepResult67 );
					float2 texCoord43 = IN.ase_texcoord4.xy * float2( 1,1 ) + float2( 0,0 );
					float2 panner49 = ( 1.0 * _Time.y * _CutoutTextureUVP + ( texCoord43 * _CutoutTextureUVS ));
					float dotResult55 = dot( tex2D( _CutoutTexture, panner49 ) , _CutoutTextureChannel );
					float smoothstepResult105 = smoothstep( 0.0 , ( 0.0 + _ErosionCutoutSmoothness ) , saturate( dotResult55 ));
					float4 screenPos = IN.ase_texcoord5;
					float4 ase_positionSSNorm = screenPos / screenPos.w;
					ase_positionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_positionSSNorm.z : ase_positionSSNorm.z * 0.5 + 0.5;
					float screenDepth87 = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE( _CameraDepthTexture, ase_positionSSNorm.xy ));
					float distanceDepth87 = saturate( ( screenDepth87 - LinearEyeDepth( ase_positionSSNorm.z ) ) / ( _DepthFade ) );
					float eyeDepth = IN.ase_texcoord1.w;
					float cameraDepthFade148 = (( eyeDepth -_ProjectionParams.y - _CameraDepthFadeOffset ) / _CameraDepthFadeLength);
					float OP146 = saturate( ( saturate( ( 1.0 - saturate( fresnelNode131 ) ) ) * saturate( ( saturate( ( saturate( ( saturate( ( temp_output_77_0 * IN.ase_color.a ) ) * saturate( smoothstepResult105 ) ) ) * saturate( distanceDepth87 ) ) ) * saturate( cameraDepthFade148 ) ) ) ) );
					

					float Alpha = OP146;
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
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":163,"pos":[-8626,-1202],"params":["Inherit","False","548","547","Custom","5","72","116","161","156","157","Custom","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.TextureCoordinatesNode, AmplifyShaderEditor","id":28,"pos":[-9728,640],"params":["Inherit","False","0","-1","2","3","2","SAMPLER2D","","False","0","FLOAT2","1,1","False","1","FLOAT2","0,0","False","5","FLOAT2","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":29,"pos":[-9472,768],"params":["Inherit","False","Property","_DistortionTextureUVS","Distortion Texture UV S","13","0","Create","True","0","0","0","False","0","False","Object","-1","","1,1","1,1","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":31,"pos":[-9216,768],"params":["Inherit","False","Property","_DistortionTextureUVP","Distortion Texture UV P","12","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","-0.1,-0.3","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":30,"pos":[-9472,640],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.TexCoordVertexDataNode, AmplifyShaderEditor","id":116,"pos":[-8576,-1152],"params":["Inherit","False","0","4","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.PannerNode, AmplifyShaderEditor","id":32,"pos":[-9216,640],"params":["Inherit","False","3","0","FLOAT2","0,0","False","2","FLOAT2","0,0","False","1","FLOAT","1","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":161,"pos":[-8320,-1152],"params":["Inherit","False","manupan","-1","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.Vector4Node, AmplifyShaderEditor","id":34,"pos":[-8576,768],"params":["Inherit","False","Property","_DistortionTextureChannel","Distortion Texture Channel","11","0","Create","True","0","0","0","False","0","False","Object","-1","","0,1,0,0","0,1,0,0","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":33,"pos":[-8960,640],"params":["Inherit","True","Property","_DistortionTexture","Distortion Texture","10","0","Create","True","0","0","0","False","3","Space(33)","Header(Distortion)","Space(13)","False","","-1","30a37b5a1ec94a54589643f0932dfd5f","30a37b5a1ec94a54589643f0932dfd5f","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.TextureCoordinatesNode, AmplifyShaderEditor","id":40,"pos":[-8960,0],"params":["Inherit","False","0","-1","2","3","2","SAMPLER2D","","False","0","FLOAT2","1,1","False","1","FLOAT2","0,0","False","5","FLOAT2","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":94,"pos":[-8704,128],"params":["Inherit","False","Property","_OpacityTextureUVS","Opacity Texture UV S","5","0","Create","True","0","0","0","False","0","False","Object","-1","","1,1","1,1","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":162,"pos":[-8192,56],"params":["Inherit","False","161","manupan","1","0","OBJECT","","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.TexCoordVertexDataNode, AmplifyShaderEditor","id":72,"pos":[-8576,-896],"params":["Inherit","False","1","4","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.DotProductOpNode, AmplifyShaderEditor","id":35,"pos":[-8576,640],"params":["Inherit","False","2","0","COLOR","0,0,0,0","False","1","FLOAT4","0,0,0,0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":96,"pos":[-8704,0],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.DynamicAppendNode, AmplifyShaderEditor","id":120,"pos":[-8192,128],"params":["Inherit","False","FLOAT2","4","0","FLOAT","0","False","1","FLOAT","0","False","2","FLOAT","0","False","3","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":157,"pos":[-8320,-768],"params":["Inherit","False","randoff","-1","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":37,"pos":[-7808,512],"params":["Inherit","False","Property","_DistortionLerp","Distortion Lerp","14","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0.5","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":38,"pos":[-8192,256],"params":["Inherit","False","Constant","_Vector0","Vector 0","14","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","0,0","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":36,"pos":[-8320,640],"params":["Inherit","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":114,"pos":[-7936,0],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":159,"pos":[-7808,-136],"params":["Inherit","False","157","randoff","1","0","OBJECT","","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.LerpOp, AmplifyShaderEditor","id":39,"pos":[-7808,256],"params":["Inherit","False","3","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":160,"pos":[-7808,0],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT","0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":42,"pos":[-7552,1152],"params":["Inherit","False","Property","_CutoutTextureUVS","Cutout Texture UV S","8","0","Create","True","0","0","0","False","0","False","Object","-1","","1,1","1,1","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.TextureCoordinatesNode, AmplifyShaderEditor","id":43,"pos":[-7808,1024],"params":["Inherit","False","0","-1","2","3","2","SAMPLER2D","","False","0","FLOAT2","1,1","False","1","FLOAT2","0,0","False","5","FLOAT2","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":41,"pos":[-7552,0],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":47,"pos":[-7552,1024],"params":["Inherit","False","2","2","0","FLOAT2","0,0","False","1","FLOAT2","0,0","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.Vector2Node, AmplifyShaderEditor","id":46,"pos":[-7296,1152],"params":["Inherit","False","Property","_CutoutTextureUVP","Cutout Texture UV P","9","0","Create","True","0","0","0","False","0","False","Object","-1","","0,0","0,0","0","3","FLOAT2","0","FLOAT","1","FLOAT","2"]}
{"type":"AmplifyShaderEditor.Vector4Node, AmplifyShaderEditor","id":45,"pos":[-6528,128],"params":["Inherit","False","Property","_OpacityTextureChannel","Opacity Texture Channel","4","0","Create","True","0","0","0","False","0","False","Object","-1","","0,1,0,0","0,1,0,0","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":44,"pos":[-7296,0],"params":["Inherit","True","Property","_OpacityTexture","Opacity Texture","3","0","Create","True","0","0","0","False","3","Space(33)","Header(Opacity Texture)","Space(13)","False","","-1","254de4e2a5a56664bbe689eca0f56ea2","254de4e2a5a56664bbe689eca0f56ea2","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.PannerNode, AmplifyShaderEditor","id":49,"pos":[-7296,1024],"params":["Inherit","False","3","0","FLOAT2","0,0","False","2","FLOAT2","0,0","False","1","FLOAT","1","False","1","FLOAT2","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":68,"pos":[-6528,768],"params":["Inherit","False","Property","_ErosionSmoothness","Erosion Smoothness","15","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0.2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.DotProductOpNode, AmplifyShaderEditor","id":48,"pos":[-6528,0],"params":["Inherit","False","2","0","COLOR","0,0,0,0","False","1","FLOAT4","0,0,0,0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":156,"pos":[-8320,-896],"params":["Inherit","False","eros","-1","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.Vector4Node, AmplifyShaderEditor","id":50,"pos":[-6528,1152],"params":["Inherit","False","Property","_CutoutTextureChannel","Cutout Texture Channel","7","0","Create","True","0","0","0","False","0","False","Object","-1","","0,1,0,0","0,0,1,0","0","5","FLOAT4","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":69,"pos":[-6272,640],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":51,"pos":[-6144,0],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":158,"pos":[-6516.592,425.076],"params":["Inherit","False","156","eros","1","0","OBJECT","","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SamplerNode, AmplifyShaderEditor","id":52,"pos":[-6912,1024],"params":["Inherit","True","Property","_CutoutTexture","Cutout Texture","6","0","Create","True","0","0","0","False","3","Space(33)","Header(Cutout)","Space(13)","False","","-1","da24a957fa453a349945780b37f8371b","da24a957fa453a349945780b37f8371b","True","0","False","white","Auto","False","Object","-1","Auto","Texture2D","False","8","0","SAMPLER2D","","False","1","FLOAT2","0,0","False","2","FLOAT","0","False","3","FLOAT2","0,0","False","4","FLOAT2","0,0","False","5","FLOAT","1","False","6","FLOAT","0","False","7","SAMPLERSTATE","","False","6","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4","FLOAT3","5"]}
{"type":"AmplifyShaderEditor.DotProductOpNode, AmplifyShaderEditor","id":55,"pos":[-6528,1024],"params":["Inherit","False","2","0","COLOR","0,0,0,0","False","1","FLOAT4","0,0,0,0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SmoothstepOpNode, AmplifyShaderEditor","id":67,"pos":[-6144,512],"params":["Inherit","True","3","0","FLOAT","0","False","1","FLOAT","0","False","2","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":108,"pos":[-6144,1536],"params":["Inherit","False","Property","_ErosionCutoutSmoothness","Erosion Cutout Smoothness","16","0","Create","True","0","0","0","False","0","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleAddOpNode, AmplifyShaderEditor","id":104,"pos":[-5888,1152],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":107,"pos":[-6272,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":77,"pos":[-5888,512],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.VertexColorNode, AmplifyShaderEditor","id":53,"pos":[-6144,-384],"params":["Inherit","False","0","5","COLOR","0","FLOAT","1","FLOAT","2","FLOAT","3","FLOAT","4"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":84,"pos":[-4272,720],"params":["Inherit","False","789.5215","694","Depth Fade","6","91","90","89","87","92","61","","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.SmoothstepOpNode, AmplifyShaderEditor","id":105,"pos":[-5760,1024],"params":["Inherit","True","3","0","FLOAT","0","False","1","FLOAT","0","False","2","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":54,"pos":[-5248,0],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":113,"pos":[-5504,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":57,"pos":[-5120,0],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":91,"pos":[-4224,1296],"params":["Inherit","False","Property","_DepthFade","Depth Fade","20","0","Create","True","0","0","0","False","3","Space(33)","Header(Depth Fade)","Space(13)","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":155,"pos":[-2864,720],"params":["Inherit","False","1252","675","Fresnel Fade","9","132","135","136","134","131","142","137","138","133","Fresnel Fade","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":152,"pos":[-3384,720],"params":["Inherit","False","484","675","Cam Depth Fade","6","151","150","148","149","144","145","Cam Depth Fade","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":58,"pos":[-4624,256],"params":["Inherit","True","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.DepthFade, AmplifyShaderEditor","id":87,"pos":[-4224,1168],"params":["Inherit","False","True","True","False","2","1","FLOAT3","0,0,0","False","0","FLOAT","1","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":89,"pos":[-3968,1168],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":151,"pos":[-3328,1280],"params":["Inherit","False","Property","_CameraDepthFadeOffset","Camera Depth Fade Offset","22","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":150,"pos":[-3328,1152],"params":["Inherit","False","Property","_CameraDepthFadeLength","Camera Depth Fade Length","21","0","Create","True","0","0","0","False","3","Space(33)","Header(Camera Depth Fade)","Space(13)","False","Object","-1","","3","3","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":135,"pos":[-2816,1280],"params":["Inherit","False","Property","_FrPower","Fr Power","18","0","Create","True","0","0","0","False","0","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":136,"pos":[-2816,1024],"params":["Inherit","False","Property","_FrBias","Fr Bias","19","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":134,"pos":[-2816,1152],"params":["Inherit","False","Property","_FrScale","Fr Scale","17","0","Create","True","0","0","0","False","3","Space(33)","Header(Fresnel)","Space(13)","False","Object","-1","","1","1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":61,"pos":[-4224,768],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":90,"pos":[-3840,768],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.CameraDepthFade, AmplifyShaderEditor","id":148,"pos":[-3328,1024],"params":["Inherit","False","3","2","FLOAT3","0,0,0","False","0","FLOAT","1","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.FresnelNode, AmplifyShaderEditor","id":131,"pos":[-2688,1024],"params":["Inherit","False","Standard","WorldNormal","ViewDir","True","True","5","0","FLOAT3","0,0,1","False","4","FLOAT3","0,0,0","False","1","FLOAT","0","False","2","FLOAT","1","False","3","FLOAT","5","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":92,"pos":[-3632,768],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":149,"pos":[-3072,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":142,"pos":[-2432,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":144,"pos":[-3328,768],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.OneMinusNode, AmplifyShaderEditor","id":137,"pos":[-2304,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":145,"pos":[-3200,768],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":138,"pos":[-2048,1024],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":133,"pos":[-1920,768],"params":["Inherit","False","2","2","0","FLOAT","0","False","1","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SaturateNode, AmplifyShaderEditor","id":132,"pos":[-1792,768],"params":["Inherit","False","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.CommentaryNode, AmplifyShaderEditor","id":10,"pos":[846,-50],"params":["Inherit","False","1238","166","Auto Register Variables","5","5","8","9","7","6","Ge Lush was here! <3","0,0,0,1","0","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":146,"pos":[-1560,752],"params":["Inherit","False","OP","-1","True","1","0","FLOAT","0","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":6,"pos":[1664,0],"params":["Inherit","False","Property","_ZWrite","Z Write","26","0","Create","True","0","0","0","True","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":7,"pos":[1920,0],"params":["Inherit","False","Property","_ZTest","Z Test","27","0","Create","True","0","0","0","True","0","False","Object","-1","","2","2","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":5,"pos":[896,0],"params":["Inherit","False","Property","_Cull","Cull","23","0","Create","True","0","0","0","True","3","Space(13)","Header(AR)","Space(13)","False","Object","-1","","2","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":8,"pos":[1152,0],"params":["Inherit","False","Property","_Src","Src","24","0","Create","True","0","0","0","True","0","False","Object","-1","","5","5","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":9,"pos":[1408,0],"params":["Inherit","False","Property","_Dst","Dst","25","0","Create","True","0","0","0","True","0","False","Object","-1","","10","10","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":147,"pos":[-256,0],"params":["Inherit","False","146","OP","1","0","OBJECT","","False","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":62,"pos":[-5888,256],"params":["Inherit","False","Property","_TextureColorRealMult","Texture Color Real Mult","2","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":60,"pos":[-5504,-256],"params":["Inherit","False","Property","_TextureColorMult","Texture Color Mult","1","0","Create","True","0","0","0","False","0","False","Object","-1","","0","0","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":59,"pos":[-5760,-256],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.LerpOp, AmplifyShaderEditor","id":66,"pos":[-5888,128],"params":["Inherit","False","3","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","2","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.LerpOp, AmplifyShaderEditor","id":63,"pos":[-5504,-384],"params":["Inherit","False","3","0","COLOR","0,0,0,0","False","1","COLOR","0,0,0,0","False","2","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.SimpleMultiplyOpNode, AmplifyShaderEditor","id":65,"pos":[-4480,-256],"params":["Inherit","False","2","2","0","COLOR","0,0,0,0","False","1","FLOAT","0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RangedFloatNode, AmplifyShaderEditor","id":64,"pos":[-4480,-128],"params":["Inherit","False","Property","_EmissionMultiply","Emission Multiply","0","0","Create","True","0","0","0","False","0","False","Object","-1","","1","0.1","0","0","0","1","FLOAT","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":174,"pos":[-4224,-256],"params":["Inherit","False","em","-1","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.RegisterLocalVarNode, AmplifyShaderEditor","id":176,"pos":[-4224,-384],"params":["Inherit","False","col","-1","True","1","0","COLOR","0,0,0,0","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":178,"pos":[-256,-256],"params":["Inherit","False","174","em","1","0","OBJECT","","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.GetLocalVarNode, AmplifyShaderEditor","id":177,"pos":[-256,-384],"params":["Inherit","False","176","col","1","0","OBJECT","","False","1","COLOR","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":180,"pos":[384,-384],"params":["Float","False","False","-1","3","AmplifyShaderEditor.MaterialInspector","0","1","New Amplify Shader","0770190933193b94aaa3065e307002fa","True","ExtraPrePass","0","0","ExtraPrePass","6","False","True","1","1","False","","0","False","","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","False","False","False","True","1","RenderType=Opaque=RenderType","True","3","True","12","all","0","False","True","1","1","False","","0","False","","0","1","False","","0","False","","False","False","False","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","True","3","False","","True","True","0","False","","0","False","","False","True","1","LightMode=ForwardBase","False","False","0","","0","0","Standard","0","False","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":181,"pos":[384,-384],"params":["Float","False","True","-1","3","AmplifyShaderEditor.MaterialInspector","0","7","Vefects/SH_Vefects_BIRP_VFX_Wind_Flows_01_Unlit","0770190933193b94aaa3065e307002fa","True","Unlit","0","1","Unlit","8","True","True","1","1","True","_Src","0","True","_Dst","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","True","True","0","True","_Cull","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","True","True","1","True","_ZWrite","False","False","False","True","2","RenderType=Transparent=RenderType","Queue=Transparent=Queue=0","True","3","True","12","all","0","True","True","1","5","True","_Src","10","True","_Dst","1","1","False","","10","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","False","True","True","0","True","_Cull","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","True","True","2","True","_ZWrite","True","3","True","_ZTest","True","True","0","False","","0","False","","False","True","1","LightMode=ForwardBase","False","False","0","","0","0","Standard","10","Surface","1","639221188505963346","  Keep Alpha","0","0","  Blend","0","0","Alpha Clipping","0","0","  Use Shadow Threshold","0","0","Cast Shadows","1","0","Write Depth","0","0","  Conservative","0","0","Extra Pre Pass","0","0","Vertex Position","1","0","0","3","False","True","True","False","","False","0"]}
{"type":"AmplifyShaderEditor.TemplateMultiPassMasterNode, AmplifyShaderEditor","id":182,"pos":[384,-384],"params":["Float","False","False","-1","3","AmplifyShaderEditor.MaterialInspector","0","1","New Amplify Shader","0770190933193b94aaa3065e307002fa","True","ShadowCaster","0","2","ShadowCaster","0","False","True","1","1","False","","0","False","","1","1","False","","0","False","","True","1","False","","1","False","","False","False","False","False","False","False","False","False","False","True","0","False","","False","True","0","False","","False","True","True","True","True","True","0","False","","False","False","False","False","False","False","False","True","False","0","False","","255","False","","255","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","0","False","","False","True","1","False","","False","False","False","True","1","RenderType=Opaque=RenderType","True","3","True","12","all","0","False","False","False","False","False","False","False","False","False","False","False","False","True","0","False","","False","False","False","False","False","False","False","False","False","False","False","False","False","True","1","False","","True","3","False","","False","False","True","1","LightMode=ShadowCaster","False","False","0","","0","0","Standard","0","False","0"]}
{"wire":[30,0,28,0]}
{"wire":[30,1,29,0]}
{"wire":[32,0,30,0]}
{"wire":[32,2,31,0]}
{"wire":[161,0,116,4]}
{"wire":[33,1,32,0]}
{"wire":[35,0,33,0]}
{"wire":[35,1,34,0]}
{"wire":[96,0,40,0]}
{"wire":[96,1,94,0]}
{"wire":[120,1,162,0]}
{"wire":[157,0,72,4]}
{"wire":[36,0,35,0]}
{"wire":[114,0,96,0]}
{"wire":[114,1,120,0]}
{"wire":[39,0,38,0]}
{"wire":[39,1,36,0]}
{"wire":[39,2,37,0]}
{"wire":[160,0,114,0]}
{"wire":[160,1,159,0]}
{"wire":[41,0,160,0]}
{"wire":[41,1,39,0]}
{"wire":[47,0,43,0]}
{"wire":[47,1,42,0]}
{"wire":[44,1,41,0]}
{"wire":[49,0,47,0]}
{"wire":[49,2,46,0]}
{"wire":[48,0,44,0]}
{"wire":[48,1,45,0]}
{"wire":[156,0,72,3]}
{"wire":[69,0,158,0]}
{"wire":[69,1,68,0]}
{"wire":[51,0,48,0]}
{"wire":[52,1,49,0]}
{"wire":[55,0,52,0]}
{"wire":[55,1,50,0]}
{"wire":[67,0,51,0]}
{"wire":[67,1,158,0]}
{"wire":[67,2,69,0]}
{"wire":[104,1,108,0]}
{"wire":[107,0,55,0]}
{"wire":[77,0,67,0]}
{"wire":[105,0,107,0]}
{"wire":[105,2,104,0]}
{"wire":[54,0,77,0]}
{"wire":[54,1,53,4]}
{"wire":[113,0,105,0]}
{"wire":[57,0,54,0]}
{"wire":[58,0,57,0]}
{"wire":[58,1,113,0]}
{"wire":[87,0,91,0]}
{"wire":[89,0,87,0]}
{"wire":[61,0,58,0]}
{"wire":[90,0,61,0]}
{"wire":[90,1,89,0]}
{"wire":[148,0,150,0]}
{"wire":[148,1,151,0]}
{"wire":[131,1,136,0]}
{"wire":[131,2,134,0]}
{"wire":[131,3,135,0]}
{"wire":[92,0,90,0]}
{"wire":[149,0,148,0]}
{"wire":[142,0,131,0]}
{"wire":[144,0,92,0]}
{"wire":[144,1,149,0]}
{"wire":[137,0,142,0]}
{"wire":[145,0,144,0]}
{"wire":[138,0,137,0]}
{"wire":[133,0,138,0]}
{"wire":[133,1,145,0]}
{"wire":[132,0,133,0]}
{"wire":[146,0,132,0]}
{"wire":[59,0,53,0]}
{"wire":[59,1,66,0]}
{"wire":[66,0,77,0]}
{"wire":[66,1,44,0]}
{"wire":[66,2,62,0]}
{"wire":[63,0,53,0]}
{"wire":[63,1,59,0]}
{"wire":[63,2,60,0]}
{"wire":[65,0,63,0]}
{"wire":[65,1,64,0]}
{"wire":[174,0,65,0]}
{"wire":[176,0,63,0]}
{"wire":[181,0,178,0]}
{"wire":[181,7,147,0]}
ASEEND*/
//CHKSM=2CCBF258D2FB68177933A48BF8E5B376D0E377EC