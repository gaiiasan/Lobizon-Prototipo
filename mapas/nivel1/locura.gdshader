shader_type canvas_item;

uniform vec2 jugador1 = vec2(0.5, 0.5);
uniform vec2 jugador2 = vec2(0.5, 0.5);

uniform float radio_base = 0.12;
uniform float margen = 0.08;
uniform float suavidad = 0.08;
uniform float oscuridad = 0.85;

void fragment() {
	vec2 uv = SCREEN_UV;

	float distancia_jugadores = distance(jugador1, jugador2);

	float radio = radio_base + distancia_jugadores * 0.5 + margen;

	float distancia1 = distance(uv, jugador1);
	float distancia2 = distance(uv, jugador2);

	float luz1 = smoothstep(radio, radio + suavidad, distancia1);
	float luz2 = smoothstep(radio, radio + suavidad, distancia2);

	float sombra = min(luz1, luz2);

	COLOR = vec4(0.0, 0.0, 0.0, sombra * oscuridad);
}