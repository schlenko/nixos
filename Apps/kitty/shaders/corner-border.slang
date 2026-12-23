#language slang 2026
import kitty_custom_shader_types;

static const float SOFTNESS = 1.5;   // 1 = even fade, higher = lighter towards the center
static const float BG_OPACITY = 0.5; // must match background_opacity in kitty.conf
static const float3 BORDER = float3(0.0, 0.0, 0.0); // black

public float4
fragment_main(float4 color, KittyTextures t, KittyCustomShaderData d) {
    float2 edge = min(t.pos, 1.0 - t.pos) * 2.0; // 0 at the sides, 1 at the center
    float x = saturate(min(edge.x, edge.y));
    float fade = pow(1.0 - x, SOFTNESS);

    // 0 on plain background, 1 on solid text
    float text = saturate((color.a - BG_OPACITY) / (1.0 - BG_OPACITY));

    return lerp(color, float4(BORDER, 1.0), fade * (1.0 - text));
}