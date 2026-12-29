extends Node3D

const TEX := "res://textures/"
const W := 3.2
const H := 3.0
const Z0 := 2.0
const Z1 := -12.0

var cam: Camera3D
var torch: SpotLight3D
var t := 0.0

func _ready() -> void:
    _setup_environment()
    _build_corridor()
    _build_props()
    _setup_camera()
    print("SCENE READY: corridor built, children=", get_child_count())

func _mat(base: String, uv: Vector3) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    var c = load(TEX + base + "_color.jpg")
    if c != null:
        m.albedo_texture = c
    var n = load(TEX + base + "_normal.png")
    if n != null:
        m.normal_enabled = true
        m.normal_texture = n
        m.normal_scale = 1.0
    var o = load(TEX + base + "_orm.png")
    if o != null:
        m.ao_enabled = true
        m.ao_texture = o
        m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
        m.roughness_texture = o
        m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
        m.metallic_texture = o
        m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
    m.uv1_scale = uv
    m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
    return m

func _quad(size: Vector2, basis: Basis, pos: Vector3, mat: Material) -> void:
    var q := QuadMesh.new()
    q.size = size
    var mi := MeshInstance3D.new()
    mi.mesh = q
    mi.material_override = mat
    mi.transform = Transform3D(basis, pos)
    add_child(mi)

func _build_corridor() -> void:
    var L := Z0 - Z1
    var cz := (Z0 + Z1) * 0.5
    var wt := 1.6
    _quad(Vector2(W, L), Basis(Vector3.RIGHT, -PI / 2.0), Vector3(0, 0, cz), _mat("paving", Vector3(W / 1.8, L / 1.8, 1)))
    _quad(Vector2(W, L), Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, H, cz), _mat("concrete", Vector3(W / 2.5, L / 2.5, 1)))
    _quad(Vector2(L, H), Basis(Vector3.UP, PI / 2.0), Vector3(-W / 2.0, H / 2.0, cz), _mat("brick", Vector3(L / wt, H / wt, 1)))
    _quad(Vector2(L, H), Basis(Vector3.UP, -PI / 2.0), Vector3(W / 2.0, H / 2.0, cz), _mat("brick", Vector3(L / wt, H / wt, 1)))
    _quad(Vector2(W, H), Basis(), Vector3(0, H / 2.0, Z1), _mat("rust", Vector3(W / 2.0, H / 2.0, 1)))
    _quad(Vector2(W, H), Basis(Vector3.UP, PI), Vector3(0, H / 2.0, Z0), _mat("concrete", Vector3(W / 2.5, H / 2.5, 1)))
    for z in [-1.0, -5.0, -9.0]:
        _lamp(z)
    _door_slit()

func _lamp(z: float) -> void:
    var b := BoxMesh.new()
    b.size = Vector3(0.52, 0.06, 0.52)
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.95, 0.9, 0.8)
    m.emission_enabled = true
    m.emission = Color(1.0, 0.84, 0.6)
    m.emission_energy_multiplier = 4.0
    var mi := MeshInstance3D.new()
    mi.mesh = b
    mi.material_override = m
    mi.position = Vector3(0, H - 0.04, z)
    add_child(mi)
    var l := OmniLight3D.new()
    l.light_color = Color(1.0, 0.8, 0.58)
    l.light_energy = 0.9
    l.omni_range = 7.5
    l.position = Vector3(0, H - 0.15, z)
    add_child(l)

func _door_slit() -> void:
    var b := BoxMesh.new()
    b.size = Vector3(0.035, 2.0, 0.02)
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(1.0, 0.95, 0.85)
    m.emission_enabled = true
    m.emission = Color(1.0, 0.9, 0.7)
    m.emission_energy_multiplier = 8.0
    var mi := MeshInstance3D.new()
    mi.mesh = b
    mi.material_override = m
    mi.position = Vector3(0.72, 1.05, Z1 + 0.02)
    add_child(mi)
    var l := OmniLight3D.new()
    l.light_color = Color(1.0, 0.9, 0.72)
    l.light_energy = 1.6
    l.omni_range = 4.5
    l.position = Vector3(0.72, 1.05, Z1 + 0.25)
    add_child(l)

func _crate(pos: Vector3, size: Vector3, mat: Material, rot_y_deg: float) -> void:
    var b := BoxMesh.new()
    b.size = size
    var mi := MeshInstance3D.new()
    mi.mesh = b
    mi.material_override = mat
    mi.position = pos + Vector3(0, size.y * 0.5, 0)
    mi.rotation_degrees = Vector3(0, rot_y_deg, 0)
    add_child(mi)

func _barrel(pos: Vector3, mat: Material) -> void:
    var c := CylinderMesh.new()
    c.top_radius = 0.3
    c.bottom_radius = 0.3
    c.height = 0.9
    c.radial_segments = 24
    var mi := MeshInstance3D.new()
    mi.mesh = c
    mi.material_override = mat
    mi.position = pos + Vector3(0, 0.45, 0)
    add_child(mi)

func _build_props() -> void:
    var wood := _mat("wood", Vector3(1.4, 1.4, 1.4))
    var rust := _mat("rust", Vector3(1.6, 1.6, 1.6))
    _crate(Vector3(0.95, 0.0, -1.7), Vector3(0.55, 0.55, 0.55), wood, 12.0)
    _crate(Vector3(0.72, 0.0, -2.5), Vector3(0.44, 0.44, 0.44), wood, -22.0)
    _crate(Vector3(-0.85, 0.0, -6.6), Vector3(0.62, 0.62, 0.62), wood, 31.0)
    _barrel(Vector3(0.95, 0.0, -9.2), rust)

func _setup_environment() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.012, 0.016, 0.022)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.42, 0.52, 0.68)
    env.ambient_light_energy = 0.16
    env.tonemap_mode = Environment.TONE_MAPPER_ACES
    env.tonemap_exposure = 1.15
    env.tonemap_white = 6.0
    env.glow_enabled = true
    env.glow_intensity = 0.5
    env.glow_strength = 1.0
    env.glow_bloom = 0.05
    env.glow_hdr_threshold = 1.0
    env.fog_enabled = true
    env.fog_light_color = Color(0.14, 0.18, 0.22)
    env.fog_light_energy = 0.7
    env.fog_density = 0.055
    env.fog_aerial_perspective = 0.3
    env.adjustment_enabled = true
    env.adjustment_contrast = 1.06
    env.adjustment_saturation = 1.04
    we.environment = env
    add_child(we)

func _setup_camera() -> void:
    cam = Camera3D.new()
    cam.position = Vector3(0, 1.62, 1.0)
    cam.fov = 72.0
    cam.near = 0.05
    cam.far = 60.0
    add_child(cam)
    cam.current = true
    torch = SpotLight3D.new()
    torch.light_color = Color(1.0, 0.86, 0.66)
    torch.light_energy = 7.0
    torch.spot_range = 20.0
    torch.spot_angle = 33.0
    torch.spot_angle_attenuation = 1.2
    torch.spot_attenuation = 1.1
    torch.shadow_enabled = true
    torch.shadow_bias = 0.02
    torch.position = Vector3(0.26, -0.16, -0.1)
    cam.add_child(torch)

func _process(delta: float) -> void:
    t += delta
    if cam != null:
        cam.position.y = 1.62 + sin(t * 1.6) * 0.012
        cam.rotation.z = sin(t * 0.9) * 0.006
        cam.rotation.y = sin(t * 0.45) * 0.045
    if torch != null:
        torch.light_energy = 7.0 + sin(t * 11.0) * 0.25 + sin(t * 6.3) * 0.15
        torch.rotation.x = sin(t * 0.7) * 0.02
