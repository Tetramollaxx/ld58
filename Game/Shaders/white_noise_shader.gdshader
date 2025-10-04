shader_type canvas_item;

uniform float noise_scale : hint_range(1.0, 100.0) = 20.0;
uniform bool grayscale = true;
uniform float time_scale : hint_range(0.0, 5.0) = 1.0;

float random(vec2 st) {
    // Простой генератор псевдослучайных чисел
    return fract(sin(dot(st.xy, vec2(12.9898,78.233))) * 43758.5453123);
}

void fragment() {
    // Получаем координаты текущего пикселя
    vec2 uv = FRAGCOORD.xy / noise_scale;

    // Добавим время, чтобы шум менялся со временем
    uv += vec2(TIME * time_scale * 0.0001);

    float rnd = random(uv);

    // Получаем исходный цвет пикселя
    vec4 tex_color = texture(TEXTURE, UV);

    // Прозрачность спрайта
    float alpha = tex_color.a;

    // Шум в оттенках серого или в RGB
    vec3 noise_color;
    if (grayscale) {
        noise_color = vec3(rnd);
    } else {
        // Для цветного шума — просто меняем вход в random
        noise_color = vec3(
            random(uv + vec2(1.0, 0.0)),
            random(uv + vec2(0.0, 1.0)),
            random(uv + vec2(1.0, 1.0))
        );
    }

    // Устанавливаем цвет — только в пределах альфа-маски
    COLOR = vec4(noise_color, alpha);
}
