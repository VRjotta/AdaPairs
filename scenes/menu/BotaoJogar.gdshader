shader_type canvas_item;

// Curvatura: valores positivos curvam para cima (∩), negativos para baixo (∪)
uniform float curvature : hint_range(-2.0, 2.0) = 0.6;
// Ajuste de escala vertical para compensar compressões
uniform float vertical_scale : hint_range(0.5, 2.0) = 1.0;

void fragment() {
    vec2 uv = UV;
    
    // Distância normalizada a partir do centro horizontal (-0.5 a 0.5)
    float centered_x = uv.x - 0.5;
    
    // Deforma o eixo Y com base em uma parábola centrada
    uv.y += (centered_x * centered_x) * curvature;
    uv.y = (uv.y - 0.5) * vertical_scale + 0.5;
    
    // Descarta pixels fora da área válida para evitar repetição da borda
    if (uv.y < 0.0 || uv.y > 1.0 || uv.x < 0.0 || uv.x > 1.0) {
        COLOR = vec4(0.0);
    } else {
        COLOR = texture(TEXTURE, uv);
    }
}
