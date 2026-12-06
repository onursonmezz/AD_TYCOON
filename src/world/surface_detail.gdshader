shader_type spatial;
// K-180: kodla yapılmış (palet dokulu) modellere malzeme dokusu. Renk paletten gelir (her parça bir renk karesine
// eşli); karenin malzemesi (ahşap, metal, kumaş…) üç yönden (triplanar) modelin kendi ekseninde döşenen gri dokuyla
// rengi hafifçe açıp koyulaştırır. Ayarlar data/look.json "surface_detail", kurulum SurfaceDetail.

uniform sampler2D palette : source_color, filter_nearest;
uniform sampler2DArray detail : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int layer_of[64];        // renk karesi → doku katmanı (-1: düz renk)
uniform float tile_of[16];       // bir tekrarın metre boyu
uniform float contrast_of[16];   // bir standart sapmalık desen rengi ne kadar değiştirsin
uniform float mean_of[16];
uniform float spread_of[16];     // dokunun parlaklık standart sapması
uniform float roughness_of[16];
uniform float base_roughness = 0.9;
uniform float blend_sharpness = 4.0;
uniform float shade = 1.0;       // yaprak kartı iç katmanı gibi koyulaştırma

varying vec3 obj_pos;
varying vec3 obj_normal;

void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	obj_pos = VERTEX * sc;
	obj_normal = NORMAL;
}

void fragment() {
	vec3 base = texture(palette, UV).rgb * shade;
	ivec2 cell = clamp(ivec2(floor(UV * 16.0)), ivec2(0), ivec2(15));
	int idx = cell.y * 16 + cell.x;
	int layer = idx < 64 ? layer_of[idx] : -1;
	float rough = base_roughness;
	if (layer >= 0) {
		vec3 w = pow(abs(normalize(obj_normal)), vec3(blend_sharpness));
		w /= max(w.x + w.y + w.z, 0.0001);
		vec3 p = obj_pos / tile_of[layer];
		float l = 0.0;
		float fl = float(layer);
		if (w.x > 0.02) { l += texture(detail, vec3(p.zy, fl)).r * w.x; }
		if (w.y > 0.02) { l += texture(detail, vec3(p.xz, fl)).r * w.y; }
		if (w.z > 0.02) { l += texture(detail, vec3(p.xy, fl)).r * w.z; }
		l /= max(dot(w, vec3(w.x > 0.02 ? 1.0 : 0.0, w.y > 0.02 ? 1.0 : 0.0, w.z > 0.02 ? 1.0 : 0.0)), 0.0001);
		float d = 1.0 + (l - mean_of[layer]) / max(spread_of[layer], 0.001) * contrast_of[layer];
		base *= clamp(d, 0.6, 1.4);
		rough = roughness_of[layer];
	}
	ALBEDO = base;
	ROUGHNESS = rough;
}
