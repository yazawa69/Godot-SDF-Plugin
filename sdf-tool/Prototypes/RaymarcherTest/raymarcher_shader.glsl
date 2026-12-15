#[compute]
#version 450
#extension GL_EXT_debug_printf : enable

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(rgba16f, set = 0, binding = 0) uniform image2D color_image;

layout(set = 0, binding = 1) restrict buffer SDFParams { // deprecated
    vec3 translation;   float _pad0;
    vec3 rotation;      float _pad1;
    vec3 scaling;       float _pad2;
    vec4 color;
} sdf_params;

layout(set = 0, binding = 2) restrict buffer CameraData {
    mat4 toWorld;
    mat4 invProj;
} cam_data;

layout(set = 0, binding = 3) restrict buffer DirectionalLight {
    vec3 dir; float _pad0;
    vec3 col; float _pad1;
    float intensity;
} dir_light;

layout(set = 0, binding = 4) uniform sampler2D depth_sampler;

layout(push_constant, std430) uniform Params {
	vec2 raster_size;
	vec2 reserved;
} params;

// sdf struct ----
struct Node{
    vec3 pos;
    uint shape;
    vec3 scale;
    uint op;
    vec4 color;
    float k;
};

layout(set = 1, binding = 0, std430) restrict buffer NodeData {
    Node n[];
}node_data;
// -----------

// SDF PRIMITIVES -----
float sdSphere(vec3 p, float r) { 
    return length(p) -r*.5; // .5 to keep godot units
} 
float sdBox(vec3 p, vec3 b) { 
    vec3 q = abs(p) - b*.5; // .5 to keep godot units
    return length(max(q,0.0)) + min(max(q.x,max(q.y,q.z)),0.0);
}
float sdTorus(vec3 p, vec2 t) {
    vec2 q = vec2(length(p.xz)-t.x*.75,p.y); // .75 to keep godot units
    return length(q)-t.y*.25; // and here .25 to keep godot units
}
// --------------------

// SDF OPERATORS ------
float smin(float a, float b, float k) { // quadratic polynomial
    float h = clamp( 0.5+0.5*(b-a)/k, 0.0, 1.0 );
    return mix( b, a, h ) - k*h*(1.0-h);
}
float smax(float a, float b, float k) {
    float h = clamp( 0.5 - 0.5*(b-a)/k, 0.0, 1.0 );
    return mix( b, a, h ) + k*h*(1.0-h);
}
float smoothSubtraction(float a, float b, float k) {
    float h = clamp( 0.5 - 0.5*(b+a)/k, 0.0, 1.0 );
    return mix( b, -a, h ) + k*h*(1.0-h);
}
// --------------------

vec2 map(in vec3 pos) {
    float col_id = 0.0;
    float d = 1e10;
    for (int i=0; i<2; i++) {
        float d_temp = 1e10;
        switch(node_data.n[i].shape) {
            case 0: d_temp = sdSphere(pos-node_data.n[i].pos, node_data.n[i].scale.x); break;
            case 1: d_temp = sdBox(pos-node_data.n[i].pos, node_data.n[i].scale); break;
            case 2: d_temp = sdTorus(pos-node_data.n[i].pos, node_data.n[i].scale.xy); break;
            default: break;
        }
        switch(node_data.n[i].op) {
            case 0: d = min(d, d_temp); break;
            case 1: d = max(d, d_temp); break;
            case 2: d = max(-d, d_temp); break;
            case 3: d = smin(d, d_temp, node_data.n[i].k); break;
            case 4: d = smax(d, d_temp, node_data.n[i].k); break;
            case 5: d = smoothSubtraction(d, d_temp, node_data.n[i].k); break;
            default: break;
        }
        col_id = smoothstep(0, node_data.n[i].k, d_temp-d);
    }

    return vec2(d, col_id);
}

vec3 calcNormals(in vec3 pos) { // maybe only use one sided differentiation for performance gains
    const float eps = 0.0001;
    const vec2 h = vec2(eps, 0);
    return normalize(vec3(map(pos+h.xyy).x-map(pos-h.xyy).x,
                          map(pos+h.yxy).x-map(pos-h.yxy).x,
                          map(pos+h.yyx).x-map(pos-h.yyx).x
                         ));
}

void main() {
	ivec2 invID = ivec2(gl_GlobalInvocationID.xy);
	ivec2 size = ivec2(params.raster_size);
	
    // Prevent reading/writing out of bounds.
	if (invID.x >= size.x || invID.y >= size.y) {
		return;
	}

	// Read from the color buffer
	vec4 color = imageLoad(color_image, invID);

    // ---------- RAYMARCHING ----------
    // constructing uv coords
    vec2 uv = (vec2(invID) + 0.5) * 2.0 - vec2(size);
    uv /= float(size.y);
    uv.y = -uv.y;

    // init
    float tmax = 50.0; // far plane clip distance
    vec2 ndc = (vec2(invID) + 0.5) / vec2(size) * 2.0 - 1.0;
    vec4 view_dir = cam_data.invProj * vec4(ndc, 1.0, 1.0);
    vec3 rd_view = normalize(view_dir.xyz/view_dir.w); // view-space ray direction (also used below for depth)
    vec3 rd = normalize((cam_data.toWorld*vec4(rd_view, 0.0)).xyz);
    vec3 ro = cam_data.toWorld[3].xyz;

    // sample depth
    float depth = texelFetch(depth_sampler, invID, 0).r;
    float linear_depth = 0.0; // depth buffer
    float scene_t = 1e9; // ray distance
    if (depth > 0.0) {
        vec4 view_depth = cam_data.invProj*vec4(ndc, depth, 1.0);
        linear_depth = -(view_depth.z/view_depth.w);
        scene_t = linear_depth / max(-rd_view.z, 1e-4);
        tmax = min(tmax, scene_t);
    }
    
    // raymarch loop
    float t = 0.0;
    float blend = -1.0;
    float d_ebug = 1e10;
    for (int i=0; i<80; i++) {
        vec3 pos = ro + rd * t; // parametrized line
        vec2 d = map(pos);
        d_ebug = d.x;
        blend = d.y;
        if (d.x<.0001) break;
        t += d.x;
        if (t>tmax) break;
    }
    if (gl_GlobalInvocationID.xy == uvec2(1000, 900)){
        debugPrintfEXT("d_ebug = %f", d_ebug);
    }

    // coloring
    vec4 col = vec4(0.0, 0.0, 0.0, 0.0);
    //TODO: use hit flag instead of t<tmax, because at grazing angles we get black outlines
    if (t<tmax) {
        vec3 pos = ro + rd * t;
        vec3 normal = calcNormals(pos);

        float light_diff = clamp(dot(dir_light.dir, normal), 0.0, 1.0);
        float sky_diff = clamp(0.25 + 0.5 * dot(normal, vec3(0.0, 1.0, 0.0)), 0.0, 1.0);

        col = mix(node_data.n[1].color, node_data.n[0].color, blend);
        vec4 col2 = col;
        col.rgb *= dir_light.col * light_diff;
        col.rgb += vec3(0.0, 0.0, 0.01) * sky_diff;
        col.rgb += .15*col2.rgb;
        col.rgb *= dir_light.intensity;
    }

    // color output
    //color = vec4(vec3(linear_depth / 20.0), 1.0); // output depth buffer
    //color = vec4(vec3(scene_t / 20.0), 1.0); // output ray distance
	color = vec4(mix(color.rgb, col.rgb, col.a), 1.0);
    // ---------------------------------

	// Write back to the color buffer
	imageStore(color_image, invID, color);
}