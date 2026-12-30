class_name Player
extends CharacterBody2D
## Alp. Ortak hareket ve dövüş yardımcıları burada, davranışlar StateMachine altındaki durumlarda.

signal died
signal weapon_changed(weapon: WeaponData)
signal borrowed_dropped ## Ödünç silah elden bırakıldı
signal armor_changed(armor: ArmorData)
signal talismans_changed
signal spells_changed
signal spirit_refused(talisman: TalismanData) ## Takı ruhu bedene kapatıyor
signal spell_refused(spell: SpellData) ## Tin yetmiyor
signal spell_silenced(by: Node) ## Yakındaki biri (Aldaçı) büyüyü susturuyor
signal spell_waiting(spell: SpellData) ## Büyünün beklemesi bitmedi
signal spell_ready(id: String) ## Bekleme bitti
signal spell_unset ## Büyü öğrenilmiş ama hiçbir yuvaya konmamış
signal spell_locked ## Davul bulunmadan büyü yapılmaz
signal wheel_requested ## Büyü değiştirme tuşu basılı tutuldu
signal arrows_changed(count: int)
signal quick_used(slot: int, is_used: bool) ## Kemerin yuvası kullanıldı ya da kullanılamadı
signal red_struck(lesson: String) ## İlk kez kızıl bir vuruş yedi: ders altyazıda
signal horse_call_refused(reason: String) ## At çağrılamadı: neden altyazıda
signal unity_changed(active: bool) ## Kut bedenle birleşti ya da ayrıldı
signal unity_refused(reason: String)
signal blinded(duration: float) ## Kuzgun gözünü oydu: ekran kenarı kararır

const CAMERA_REST := Vector2(0, -48)
const ARROWS := "ok" ## data/items/ok.tres
const TELEPORT_STEP := 48.0 ## Bir karede bundan uzağa giden alp ışınlanmıştır, px
const STATE_SOUNDS: Dictionary[StringName, StringName] = {
	&"Jump": &"jump",
	&"Roll": &"roll",
	&"Heal": &"drink",
	&"Spirit": &"spirit_leave",
}
## Gamepad'de kemer: blok basılıyken yön tuşları. Eylemlerin kendi işi o sırada yapılmaz.
const PAD_BELT: Array[StringName] = [&"dpad_up", &"dpad_right", &"dpad_down", &"dpad_left"]
const QUICK: Array[StringName] = [&"quick_1", &"quick_2", &"quick_3", &"quick_4"]
const STEP_ANIMATIONS: Array[StringName] = [&"Run", &"Sprint", &"Ride_move"]

@export var stats: PlayerStats
@export var weapon: WeaponData ## Kuşanılan; başta ilk silah
@export var weapons: Array[WeaponData] = [] ## Oyundaki bütün silahlar. İlki baştan vardır, kalanlar bulunur
@export var armors: Array[ArmorData] = [] ## Oyundaki bütün zırhlar. İlki baştan giyilidir, kalanlar bulunur
@export var talismans: Array[TalismanData] = [] ## Oyundaki bütün takılar; bulunanlar iki yuvaya takılır
@export var spells: Array[SpellData] = [] ## Oyundaki bütün kam yetenekleri; öğrenilenler iki yuvaya takılır

var armor: ArmorData ## Giyilen zırh
var horse: Horse ## Binilen at; yoksa yaya

var facing := 1
## Takla i-frame'i sırasında true olur.
var is_invulnerable := false
## Heybe açıkken oyuncu tuşlara tepki vermez; oyun ise durmaz.
var input_locked := false
var guided := 0.0 ## Tuşlar kilitliyken bölümün alp'i yürüttüğü yön
## Kut bedenle bir: alp gök rengi yanar, ruhu ayrılmaz, Tin sürekli azalır (`unite`).
var is_flung := false ## Fırlatıldı: yere değene kadar savrulur (`fling`)
var is_united := false
var roll_age := 0.0 ## Taklanın başından beri geçen süre
var wind := 0.0 ## Bu karede esen yelin sürüklediği hız (Kara Kuş'un kasırgası); her karede yeniden verilir
var swallowed_by: Node2D = null ## Yutpa'nın karnındaysa: beden yalnızca ruhunu çıkarabilir
## Ağır saldırının şarj oranı, 0–1.
var charge := 0.0
var aim := Vector2.RIGHT ## Okun gideceği yön (read_aim)
var is_launched := false ## En ağır vuruş alp'i yerden kopardı; değince çarpar
## Hurt durumunun süresi; normal vuruş ve blok kırılması farklıdır.
var stagger_duration := 0.0

var step_sound := &"step_earth" ## Bölüm, zemine göre değiştirir

## Son basılan zemin. Ölünce Kut buraya düşer ki boşlukta kalmasın.
var last_ground_position := Vector2.ZERO
var fall_scale := 1.0 ## Bölümün verdiği düşüş payı (`Level.fall_scale`)
var _peak_y := 0.0 ## Havadaki en yüksek nokta; iniş buradan ölçülür
var _tracked_at := Vector2.ZERO

## Eylem adı → erken basılan tuşun geçerli kalacağı süre.
var _buffers: Dictionary[StringName, float] = {}
var _last_state := &""
var _base_health := 0.0
var _base_stamina := 0.0
var _base_tin := 0.0
var _sight_tween: Tween
var _ambient := Color.WHITE
## Kutu henüz bedeninden kopmadı (Gözcü Sırtı): ruh çıkmaz, alp eski hâliyle görünür.
var is_kut_bound := false:
	set(value):
		is_kut_bound = value
		if is_node_ready():
			AlpSheets.take(armor.sheet_for(weapon, value)) # Öbür hâli bir kare bile görünmesin
			_show_weapon()
var borrowed: WeaponData ## Savaş içinde kapılan silah (kızgın şiş); yuvalara ve kayda girmez
var slung: WeaponData ## Sırta asılan ödünç silah (Kırık Yay): F yeniden eline verir
var _keeps_borrowed := false
var _sheet := "" ## Yüklenmesi beklenen çizim; gelene kadar eskisi görünür
var _expected: WeaponData ## Az sonra ele alınabilecek ödünç silah
var _tried_weapon: WeaponData ## Heybe'de seçili satır
var _tried_armor: ArmorData
var _in_spirit_sight := false
var _coyote_left := 0.0
var _air_attack_used := false
var _fall_speed := 0.0 ## Son havada kalışın düşme hızı; inişin ağırlığı
var _roll_cooldown_left := 0.0
var _hurt_protection_left := 0.0
var _footing_left := 0.0 ## Bu sürede savrulan alp dalın ucundan düşmez (`AttackData.spares_footing`)
var ride_pace := 1.0 ## Atın gitmek istediği hızın payı: ürken at ağırlaşır
var ride_guard_bonus := 0 ## Bölümün verdiği pay (gün batımı): her binişte ilk vuruş yalnızca yaralar
var _ride_guard_used := 0 ## Son dinlenmeden beri atlıyken düşmeden savuşturulan vuruşlar
var _parry_left := 0.0
var _parry_cooldown_left := 0.0
var _roll_armed := false
var _just_unpaused := false
var _turned_ago := INF ## Son dönüşten beri geçen süre, sn
var _switch_held := -1.0 ## Büyü değiştirme tuşunun basılı süresi; -1 basılı değil
var _roll_held := 0.0
var _sprint_exhausted := false
var spell_waits := {} ## Büyü kimliği → yeniden yapılabilmesine kalan süre, sn
var _slow_left := 0.0 ## Üzüt değdikçe alp ağırlaşır

@onready var state_machine: StateMachine = $StateMachine
@onready var visual: PlayerVisual = $Visual
@onready var health: HealthComponent = $Health
@onready var stamina: StaminaComponent = $Stamina
## Yayın kalan oku: heybede sarf eşyası olarak durur, kayda geçer, bezirgandan alınır (OT-24).
var arrows: int:
	get:
		return GameManager.goods_count(ARROWS)
	set(value):
		GameManager.goods[ARROWS] = value
		GameManager.goods_changed.emit()
		arrows_changed.emit(value)
@onready var flask: FlaskComponent = $Flask
@onready var tin: TinComponent = $Tin
@onready var boons := Boons.new()
@onready var poison := Poison.new()
@onready var spirit: Spirit = $Spirit
@onready var sight: CanvasModulate = $SpiritSight
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var camera: Camera2D = $Camera2D
var spirit_follow := 1.0 ## Kameranın dışarıdaki ruhu izleme payı; ara sahne beden de görünsün diye kısar
@onready var camera_rest := CAMERA_REST ## Kameranın bedene göre yeri


func _ready() -> void:
	_base_health = health.max_health
	_base_stamina = stamina.max_stamina
	_base_tin = tin.max_tin
	add_child(boons)
	boons.setup(health, stamina, hitbox)
	add_child(poison)
	poison.drained_out.connect(_succumb)
	hurtbox.handler = _receive_hit
	hitbox.hit_resolved.connect(_on_hit_resolved)
	GameManager.weapon_upgraded.connect(_apply_attributes.unbind(1))
	state_machine.state_changed.connect(visual.play)
	state_machine.state_changed.connect(_play_state_sound)
	state_machine.state_changed.connect(_react_to_state)
	visual.sprite.frame_changed.connect(_play_step)
	_fill_slots()
	weapon = slot_weapon(GameManager.active_slot)
	if weapon == null:
		GameManager.active_slot = 0
		weapon = slot_weapon(0)
	armor = armors[0]
	for owned in owned_armors():
		if owned.id == GameManager.armor_id:
			armor = owned
	_show_weapon()
	state_machine.start()
	GameFeel.warm_up.call_deferred(get_parent(), weapon.light_combo[0])


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_just_unpaused = true


func _physics_process(delta: float) -> void:
	_slow_left = maxf(_slow_left - delta, 0.0)
	_turned_ago += delta
	# Menüyü kapatan basış (gamepad B) aynı karede oyuna da geçmesin.
	if not _just_unpaused and not input_locked:
		_read_input(delta)
	elif input_locked:
		_release_input()
	_just_unpaused = false
	if GameFeel.is_frozen():
		return
	_update_timers(delta)
	_fall_speed = maxf(velocity.y, 0.0) if not is_on_floor() else _fall_speed
	state_machine.physics_update(delta)
	if swallowed_by != null:
		velocity.x = 0.0
		global_position.x = swallowed_by.global_position.x
	_try_switch_weapon()
	_try_switch_spell()
	_try_call_horse()
	_keep_unity(delta)
	_move()
	_track_fall()
	visual.set_facing(facing)
	visual.set_motion(velocity.x * facing)
	visual.set_status(is_invulnerable, charge)
	_show_sheet(hitbox.phase != Hitbox.Phase.IDLE)
	visual.show_attack(hitbox)


## Düşmanın bedeninden yürüyerek, koşarak ya da saldırarak geçilmez: yol gövdesinin kenarında biter.
## Takla geçer (Kalkanlı Gölge kendi kuralıyla savurur); at ezip geçer. Üstünden zıplanır, iç içe kalan dışarı yürür.
func _stop_at_enemies() -> void:
	if is_zero_approx(velocity.x) or horse != null or swallowed_by != null or is_flung or state_machine.current.name == &"Roll":
		return
	var step := velocity.x * get_physics_process_delta_time()
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if not enemy.blocks_body():
			continue
		var size := enemy.body_size()
		var rise := enemy.global_position.y - global_position.y
		if rise > size.y * 0.5 or rise < -body_size().y:
			continue
		var gap := enemy.global_position.x - global_position.x
		if gap * step <= 0.0:
			continue
		var room := maxf(absf(gap) - (size.x + body_size().x) * 0.5, 0.0)
		if absf(step) > room:
			step = signf(step) * room
			velocity.x = step / get_physics_process_delta_time()


func body_size() -> Vector2:
	return ($CollisionShape2D.shape as RectangleShape2D).size


## Yel, alp'in kendi hızına eklenir; kalkanın ardına çömelen az sürüklenir, ruhsuz beden ve atlı sürüklenmez.
func _move() -> void:
	var push := wind
	wind = 0.0
	_stop_at_enemies()
	_hold_footing(get_physics_process_delta_time())
	if push == 0.0 or horse != null or swallowed_by != null or is_spirit_out() or is_dead():
		move_and_slide()
		return
	if state_machine.current.name == &"Block":
		push *= stats.wind_block_ratio
	velocity.x += push
	move_and_slide()
	velocity.x = 0.0 if is_on_wall() else velocity.x - push


## Yüksekten inişi ölçer. Işınlanma (diriliş, geçit) düşüş sayılmaz.
func _track_fall() -> void:
	if swallowed_by != null or global_position.distance_to(_tracked_at) > TELEPORT_STEP:
		_peak_y = global_position.y
	_tracked_at = global_position
	_peak_y = minf(_peak_y, global_position.y)
	if not is_on_floor():
		return
	var height := (global_position.y - _peak_y) * fall_scale * (stats.ride_fall_scale if horse != null else 1.0)
	_peak_y = global_position.y
	var ratio := stats.fall_damage(height)
	if ratio > 0.0 and not is_dead():
		_land_hard(ratio)


## Düşüşü buradan sayar: bir şey alp'i havada tuttu (CanKuyusu).
func soften_fall() -> void:
	_peak_y = global_position.y


## Sert iniş: zırh, takla ve dokunulmazlık korumaz. Atlıysa alp attan da düşer.
func _land_hard(ratio: float) -> void:
	if horse != null:
		AudioManager.play_at(&"horse_neigh", global_position)
		dismount()
	health.take_damage(health.max_health * ratio)
	velocity = Vector2.ZERO
	stagger_duration = stats.fall_stagger
	visual.hurt_pose = &"Hurt_heavy"
	AudioManager.play_at(&"body_fall", global_position)
	AudioManager.play_at(&"hurt", global_position)
	GameFeel.shake(2.0 + 4.0 * ratio)
	GameFeel.spawn_dust(get_parent(), global_position, 1.0 + ratio)
	state_machine.transition_to(&"Dead" if is_dead() else &"Hurt")


func is_dead() -> bool:
	return health.is_empty()


func move_input() -> float:
	if input_locked:
		return guided
	return 0.0 if (swallowed_by != null and state_machine.current.name != &"Spirit") else Input.get_axis(&"move_left", &"move_right")


func apply_gravity(delta: float) -> void:
	var gravity := stats.rise_gravity() if velocity.y < 0.0 else stats.fall_gravity()
	velocity.y = minf(velocity.y + gravity * delta, stats.max_fall_speed)


## Alp bu süre boyunca ağır yürür (üzüt değince).
func slow(duration: float) -> void:
	_slow_left = maxf(_slow_left, duration)


func slow_left() -> float:
	return _slow_left


func is_slowed() -> bool:
	return _slow_left > 0.0


func apply_ground_movement(delta: float, speed := stats.move_speed) -> void:
	if is_slowed():
		speed *= stats.slow_scale
	var direction := move_input()
	var rate := stats.ground_friction if is_zero_approx(direction) else stats.ground_acceleration
	velocity.x = move_toward(velocity.x, direction * speed, rate * delta)
	face_input()


func apply_air_movement(delta: float) -> void:
	var direction := move_input()
	var speed := stats.move_speed * (stats.slow_scale if is_slowed() else 1.0)
	# Koşarak zıplayınca hız havada korunur.
	if direction * velocity.x > 0.0:
		speed = maxf(speed, absf(velocity.x))
	velocity.x = move_toward(velocity.x, direction * speed, stats.air_acceleration * delta)
	face_input()


## Girdi almayan durumlar (saldırı, yaralanma, ölüm) için yavaşlama.
func apply_friction(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, stats.action_friction * delta)


func face_input() -> void:
	var direction := move_input()
	if not is_zero_approx(direction):
		var side := 1 if direction > 0.0 else -1
		if side != facing:
			_turned_ago = 0.0
		facing = side


## Taklanın yönü. Baktığı yönün tersine (ya da tuşa basınca daha yeni dönmüşken) atılan takla geri takladır:
## alp yüzünü önündekinden çevirmez.
func roll_side() -> int:
	var direction := move_input()
	if is_zero_approx(direction):
		return facing
	var side := 1 if direction > 0.0 else -1
	if side == facing and _turned_ago <= stats.back_roll_window:
		facing = -side
	return side


# try_* işlevleri: istek varsa ve izin varsa isteği tüketip true döner.

func try_jump() -> bool:
	if not _is_buffered(&"jump") or _coyote_left <= 0.0:
		return false
	_buffers.erase(&"jump")
	_coyote_left = 0.0
	return stamina.try_spend(stats.jump_stamina_cost)


## Aşağı + zıpla: ayağın altı bütünüyle tek yönlü platformsa içinden aşağı iner. Sağlam zeminde olağan zıplamadır.
func try_drop() -> bool:
	if not is_on_floor() or not is_held(&"move_down") or not _is_buffered(&"jump") or not _stands_on_platform():
		return false
	_buffers.erase(&"jump")
	_coyote_left = 0.0
	position.y += stats.drop_nudge
	velocity.y = maxf(velocity.y, 0.0)
	return true


func _stands_on_platform() -> bool:
	var body: CollisionShape2D = $CollisionShape2D
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = body.shape
	query.transform = body.global_transform.translated(Vector2(0.0, stats.drop_nudge))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	var below := get_world_2d().direct_space_state.intersect_shape(query)
	return not below.is_empty() and below.all(_is_one_way)


func _is_one_way(hit: Dictionary) -> bool:
	if hit.collider is TileMapLayer:
		# Karoların çarpışması öbek öbek birleşir; ayağın değdiği karolara tek tek bakılır.
		var tiles: TileMapLayer = hit.collider
		var foot := tiles.to_local(global_position + Vector2(0.0, stats.drop_nudge))
		var half := body_size().x * 0.5 - 0.5
		for x in range(tiles.local_to_map(foot - Vector2(half, 0.0)).x, tiles.local_to_map(foot + Vector2(half, 0.0)).x + 1):
			var data := tiles.get_cell_tile_data(Vector2i(x, tiles.local_to_map(foot).y))
			if data != null and data.get_collision_polygons_count(0) > 0 and not data.is_collision_polygon_one_way(0, 0):
				return false
		return true
	var owner_id: int = hit.collider.shape_find_owner(hit.shape)
	return hit.collider.is_shape_owner_one_way_collision_enabled(owner_id)


func try_roll() -> bool:
	if not _is_buffered(&"roll") or _roll_cooldown_left > 0.0 or not is_on_floor():
		return false
	_buffers.erase(&"roll")
	return stamina.try_spend(stats.roll_stamina_cost * stats.weight_roll_cost[armor.weight])


func is_spirit_out() -> bool:
	return state_machine.current != null and state_machine.current.name == &"Spirit"


func blind(duration: float) -> void:
	blinded.emit(duration)


## Yayla birlikte gelen ilk sadak; sonrası bezirgandan.
func _fill_quiver(found: WeaponData) -> void:
	if found.light_combo[0].projectile != null and not GameManager.goods.has(ARROWS):
		arrows = stats.arrow_capacity


## Nişan: yön tuşları ya da sol çubuk, 45 derecelik adımlarla. Yön yoksa baktığı yere; yalnızca yukarı dümdüz yukarıdır,
## aşağı her zaman çaprazdır. Atlıyken alp atın gittiği yöne bakar, yalnızca yükseklik seçilir.
func read_aim() -> void:
	var wish := Vector2(move_input(), 0.0 if input_locked or swallowed_by != null else Input.get_axis(&"move_up", &"move_down"))
	if horse == null and absf(wish.x) > 0.3:
		facing = 1 if wish.x > 0.0 else -1
	var angle := 0.0
	if wish.length() > 0.3:
		angle = clampf(snappedf(atan2(-wish.y, absf(wish.x)), PI * 0.25), -PI * 0.25, PI * 0.5)
	aim = Vector2(cos(angle) * facing, -sin(angle))
	visual.set_aim(angle, horse != null, not is_on_floor())


## Yayın oku sayılıdır, ağaçta dolmaz. Ok kalmamışsa kiriş boş çınlar.
func release_arrow(attack: AttackData) -> void:
	if arrows <= 0:
		AudioManager.play_at(&"ui_back", global_position)
		return
	arrows -= 1
	var arrow: Projectile = attack.projectile.instantiate()
	arrow.position = position + Vector2(0, attack.offset.y) + aim * attack.offset.x
	arrow.speed *= lerpf(1.0, stats.drawn_arrow_speed, charge)
	get_parent().add_child(arrow)
	arrow.power = hitbox.power * hitbox.damage_multiplier
	arrow.launch(attack, aim)


func try_attack(action: StringName, attack: AttackData) -> bool:
	if not _is_buffered(action) or not is_on_floor():
		return false
	_buffers.erase(action)
	return stamina.try_spend(attack.stamina_cost)


func try_air_attack() -> bool:
	if _air_attack_used or not _is_buffered(&"light_attack"):
		return false
	_buffers.erase(&"light_attack")
	_air_attack_used = stamina.try_spend(weapon.air_attack.stamina_cost)
	return _air_attack_used


## Yakında kutu koparılmış düşman varsa ona döner.
func try_execute() -> bool:
	if not _is_buffered(&"light_attack") or not is_on_floor():
		return false
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		var offset := enemy.global_position - global_position
		if enemy.is_ripped and absf(offset.x) <= stats.execute_range and absf(offset.y) <= stats.execute_height:
			_buffers.erase(&"light_attack")
			if not is_zero_approx(offset.x):
				facing = 1 if offset.x > 0.0 else -1
			return true
	return false


func try_heal() -> bool:
	if not _is_buffered(&"heal") or not is_on_floor():
		return false
	_buffers.erase(&"heal")
	return flask.charges > 0 and health.current < health.max_health


## Büyünün Tin bedeli: takı (Geyik Boynuzu Tokmak) ve zırh (Kam Elbisesi) düşürür.
func spell_cost(item: SpellData) -> float:
	return item.tin_cost * (1.0 - minf(gear_total(&"spell_cost_cut"), 0.9))


## Büyü yalnızca bedendeyken, yerde ve dururken; Tin yetmiyorsa başlamaz.
func try_cast() -> bool:
	if not is_on_floor() or not consume(&"spell"):
		return false
	if owned_spells().is_empty():
		return false
	if not GameManager.knows_drum():
		spell_locked.emit()
		return false
	var chosen := spell
	if chosen == null:
		spell_unset.emit()
		return false
	if spell_waits.has(chosen.id):
		spell_waiting.emit(chosen)
		return false
	if tin.current < spell_cost(chosen):
		spell_refused.emit(chosen)
		return false
	for silencer: Node in get_tree().get_nodes_in_group(&"spell_silencers"):
		if silencer.silences(global_position):
			spell_silenced.emit(silencer)
			return false
	return true


func try_spirit() -> bool:
	if not is_on_floor() or not consume(&"spirit"):
		return false
	if is_kut_bound:
		return false
	if is_united:
		unity_refused.emit("Kutun bedeninle bir: ruh ayrılmaz.")
		return false
	for talisman in worn_talismans():
		if talisman.seals_spirit:
			spirit_refused.emit(talisman)
			return false
	return tin.can_leave()


func knows_unity() -> bool:
	return GameManager.has_flag(GameManager.UNITY)


## Kut ile bedeni birleştirir ya da ayırır. Yalnızca görünüşü değişir; Tin azalır, ruh çıkamaz.
func unite(active: bool) -> void:
	if active == is_united:
		return
	is_united = active
	tin.is_draining = active
	visual.set_unity(active)
	AudioManager.play_at(&"unity_on" if active else &"unity_off", global_position)
	if active:
		visual.flash()
		GameFeel.burst(get_parent(), spirit.home(), visual.unity_color)
	unity_changed.emit(active)


func _keep_unity(delta: float) -> void:
	if consume(&"unity") and knows_unity() and not is_dead() and swallowed_by == null and not is_spirit_out():
		if is_united:
			unite(false)
		elif tin.current < stats.unity_minimum:
			unity_refused.emit("Birlik için Tin yetmiyor.")
		else:
			unite(true)
	if not is_united:
		return
	tin.drain(stats.unity_drain * delta)
	if tin.is_empty() or is_dead():
		unite(false)


## Erken basılmış tuş varsa onu kullanır.
func consume(action: StringName) -> bool:
	if not _is_buffered(action):
		return false
	_buffers.erase(action)
	return true


## Ruh gözü: dünya gök rengine bürünür, yalnızca ruhun gördükleri belirir.
func set_spirit_sight(active: bool) -> void:
	get_tree().call_group(&"spirit_sight", &"show_spirit", active)
	_in_spirit_sight = active
	_fade_sight(stats.sight_color if active else _ambient, stats.sight_fade)


## Bölümün ışık almayan yerlerinin rengi.
func set_ambient(color: Color, duration: float) -> void:
	_ambient = color
	if not _in_spirit_sight:
		_fade_sight(color, duration)


## Bulunan ata tılsımlarına göre Tin'i yeniden hesaplar ve doldurur.
func refresh_tin() -> void:
	tin.max_tin = _base_tin + GameManager.count_flags(GameManager.TIN_RELIC) * stats.tin_per_relic
	tin.reset()


func owned_talismans() -> Array[TalismanData]:
	return talismans.filter(func(item: TalismanData) -> bool: return item.is_owned())


func worn_talismans() -> Array[TalismanData]:
	return talismans.filter(func(item: TalismanData) -> bool: return item.id in GameManager.talisman_slots)


func owned_spells() -> Array[SpellData]:
	return spells.filter(func(item: SpellData) -> bool: return item.is_owned())


func slot_spell(slot: int) -> SpellData:
	for item in spells:
		if item.id == GameManager.spell_slots[slot] and item.is_owned():
			return item
	return null


## Seçili yuvadaki büyü; o yuva boşsa sıradaki dolu yuvanınki.
var spell: SpellData:
	get:
		for i in GameManager.SPELL_SLOTS:
			var chosen := slot_spell((GameManager.active_spell + i) % GameManager.SPELL_SLOTS)
			if chosen != null:
				return chosen
		return null


## Büyüyü boş yuvaya takar. Yuvalar doluysa ya da zaten takılıysa false döner.
func put_spell(item: SpellData) -> bool:
	var empty := GameManager.spell_slots.find("")
	if empty == -1 or item.id in GameManager.spell_slots:
		return false
	GameManager.spell_slots[empty] = item.id
	spells_changed.emit()
	return true


## Çemberden seçilen büyü: takılıysa yuvası seçilir, değilse seçili yuvaya girer.
func choose_spell(item: SpellData) -> void:
	var slot := GameManager.spell_slots.find(item.id)
	if slot == -1:
		slot = GameManager.spell_slots.find(spell.id) if spell != null else GameManager.active_spell
		GameManager.spell_slots[slot] = item.id
	GameManager.active_spell = slot
	spells_changed.emit()


func take_spell(item: SpellData) -> void:
	var slot := GameManager.spell_slots.find(item.id)
	if slot != -1:
		GameManager.spell_slots[slot] = ""
		spells_changed.emit()


## Takıyı boş yuvaya takar. Yuvalar doluysa ya da zaten takılıysa false döner.
func put_on(talisman: TalismanData) -> bool:
	var empty := GameManager.talisman_slots.find("")
	if empty == -1 or talisman.id in GameManager.talisman_slots:
		return false
	GameManager.talisman_slots[empty] = talisman.id
	talismans_changed.emit()
	return true


func take_off(talisman: TalismanData) -> void:
	var slot := GameManager.talisman_slots.find(talisman.id)
	if slot != -1:
		GameManager.talisman_slots[slot] = ""
		talismans_changed.emit()


## Takılı takıların bir sayısının toplamı.
func talisman_total(property: StringName) -> float:
	var total := 0.0
	for talisman in worn_talismans():
		total += talisman.get(property)
	return total


## Takıların ve giyili zırhın aynı adlı etkisinin toplamı.
func gear_total(property: StringName) -> float:
	return talisman_total(property) + (armor.get(property) if armor != null else 0.0)


## Takıların gelen vuruştan geçirdiği oran: silah ve ok vuruşuna, ruhsuz bedene ayrı korur.
func talisman_ratio(hit: HitInfo, is_empty_body: bool) -> float:
	var ratio := 1.0
	if hit.attack != null and (hit.attack.can_be_blocked or hit.attack.projectile != null):
		ratio *= 1.0 - minf(talisman_total(&"weapon_defense"), 0.9)
	if is_empty_body:
		ratio *= 1.0 - minf(talisman_total(&"empty_body_defense"), 0.9)
	if hit.attack != null and hit.attack.is_spirit:
		ratio *= 1.0 - minf(talisman_total(&"spirit_foe_defense"), 0.9)
	return ratio


## Kritik ve bitirici vuruş çarpanı: silahınki ve takılarınki.
func critical_multiplier() -> float:
	return weapon.critical_multiplier + talisman_total(&"critical_bonus")


func owned_armors() -> Array[ArmorData]:
	return armors.filter(func(item: ArmorData) -> bool: return item == armors[0] or item.is_owned())


## Zırhı giyer; alp'in çizimi zırha ve silaha göre değişir.
func wear(new_armor: ArmorData) -> void:
	armor = new_armor
	GameManager.armor_id = armor.id
	_show_weapon()
	armor_changed.emit(armor)


func rip_cost() -> float:
	return stats.rip_cost * armor.rip_cost_scale


## Zırhın gelen vuruştan geçirdiği oran; ok ve fırlatılanlara ayrıca korur.
func armor_ratio(hit: HitInfo) -> float:
	var ratio := 1.0 - armor.defense
	if hit.attack != null and hit.attack.projectile != null:
		ratio *= 1.0 - armor.projectile_defense
	return ratio


func roll_speed() -> float:
	return stats.roll_speed * stats.weight_roll_speed[armor.weight]


func owned_weapons() -> Array[WeaponData]:
	return weapons.filter(func(item: WeaponData) -> bool:
		return item == weapons[0] or GameManager.has_flag(GameManager.WEAPON + item.id))


## Yuvadaki silah; yuva boşsa null.
func slot_weapon(slot: int) -> WeaponData:
	for item in owned_weapons():
		if item.id == GameManager.weapon_slots[slot]:
			return item
	return null


## Yerden kapılan silahı eline alır; bırakınca yuvadakine döner. `keeps`: bırakılan yere düşmez, sırtta kalır.
func borrow(item: WeaponData, keeps := false) -> void:
	borrowed = item
	slung = null
	_keeps_borrowed = keeps
	_wield(item)
	AudioManager.play_at(&"equip", global_position)


func drop_borrowed() -> void:
	if borrowed == null:
		return
	slung = borrowed if _keeps_borrowed else null
	borrowed = null
	_wield(slot_weapon(GameManager.active_slot))
	borrowed_dropped.emit()


## Ödünç silah kırıldı: eldeyse yuvadakine dönülür, sırttaysa yok olur.
func lose_borrowed(item: WeaponData) -> void:
	_keeps_borrowed = false
	if borrowed == item:
		drop_borrowed()
	elif slung == item:
		slung = null
		weapon_changed.emit(weapon)


## Silahı kuşanılan yuvaya koyar. Öbür yuvadaysa yerlerini değiştirir.
## Heybe'den seçilen silah ele alınır. Öbür yuva boşsa oraya girer, eldeki yerinde kalır: F ikisi arasında geçer.
func equip(new_weapon: WeaponData) -> void:
	var slots := GameManager.weapon_slots
	if new_weapon.id not in slots and slots.has(""):
		GameManager.active_slot = slots.find("")
	var other := 1 - GameManager.active_slot
	if slots[other] == new_weapon.id:
		slots[other] = slots[GameManager.active_slot]
	slots[GameManager.active_slot] = new_weapon.id
	drop_borrowed()
	_wield(new_weapon)


## Bulunan silah heybeye girer, kuşanılmaz; yayın sadağı dolar.
func stow_weapon(new_weapon: WeaponData) -> void:
	_fill_quiver(new_weapon)
	weapon_changed.emit(weapon)


## Tuş basılı mı; heybe açıkken hiçbir tuş basılı sayılmaz.
func is_held(action: StringName) -> bool:
	return not input_locked and swallowed_by == null and Input.is_action_pressed(action)


func wants_sprint() -> bool:
	return (
		_roll_held >= stats.sprint_hold_time
		and not _sprint_exhausted
		and not is_zero_approx(move_input())
	)


func wants_block() -> bool:
	return is_held(&"block") and not stamina.is_empty()


func start_roll_cooldown() -> void:
	_roll_cooldown_left = stats.roll_cooldown


## Ata biner: at alp'i izler, alp "Ride" durumunda eyerde oturur.
func mount_horse(new_horse: Horse, arriving := false) -> void:
	if horse != null or (not arriving and not can_interact()):
		return
	horse = new_horse
	if arriving: # Bölge geçişi: at alp'in altına gelir
		horse.global_position = global_position
	global_position.x = horse.global_position.x
	velocity = Vector2.ZERO
	_buffers.erase(&"interact")
	horse.mount(self)
	if ride_guard_bonus > 0:
		_ride_guard_used = 0
	state_machine.transition_to(&"Ride")
	AudioManager.play_at(&"equip", global_position)


## Attan iner; at olduğu yerde kalır.
func dismount() -> void:
	var old := horse
	horse = null
	if old != null:
		old.dismount()


## Atlıyken vurulan alp yere düşer, uzun sendeler; at şahlanır ama yanında kalır.
func _fall_from_horse(hit: HitInfo) -> Hurtbox.Result:
	AudioManager.play_at(&"horse_neigh", global_position)
	var old := horse
	dismount()
	old.startle()
	wound(hit.damage * armor_ratio(hit) * talisman_ratio(hit, false))
	visual.take_hit(hit)
	AudioManager.play_at(&"hurt", global_position)
	facing = -hit.direction
	visual.hurt_pose = &"Hurt_launch"
	velocity = Vector2(hit.direction * stats.ride_fall_knockback, -120.0)
	_hurt_protection_left = stats.hurt_protection
	stagger_duration = stats.ride_fall_duration
	state_machine.transition_to(&"Dead" if is_dead() else &"Hurt")
	return Hurtbox.Result.HIT


## Yele Bağı: atlıyken kaç vuruşta daha düşülmez. Dinlenince dolar.
func ride_guard_left() -> int:
	return maxi(int(talisman_total(&"ride_guard")) + ride_guard_bonus - _ride_guard_used, 0)


## Yele Bağı tutar: alp yaralanır ve sendeler ama eyerde kalır.
func _brace_on_horse(hit: HitInfo) -> Hurtbox.Result:
	wound(hit.damage * armor_ratio(hit) * talisman_ratio(hit, false))
	if is_dead():
		return _fall_from_horse(hit)
	_ride_guard_used += 1
	visual.take_hit(hit)
	AudioManager.play_at(&"hurt", global_position)
	velocity.x *= 0.4
	_hurt_protection_left = stats.hurt_protection
	return Hurtbox.Result.HIT


func can_interact() -> bool:
	return is_on_floor() and state_machine.current.name in [&"Idle", &"Run"]


## Kemerdeki eşyayı kullanır: yerdeyken, dururken, yürürken, kalkan ardında ya da at üstünde.
func use_quick(slot: int) -> bool:
	var item := ConsumableData.find(GameManager.quick_slots[slot])
	var can_use := is_on_floor() and state_machine.current.name in [&"Idle", &"Run", &"Block", &"Ride"]
	var is_used := item != null and can_use and item.use(self)
	if not is_used:
		AudioManager.play(&"ui_back")
	quick_used.emit(slot, is_used)
	return is_used


func _read_belt() -> void:
	var on_pad := UI.device == UI.Device.PAD and Input.is_action_pressed(&"block")
	for slot in QUICK.size():
		if Input.is_action_just_pressed(QUICK[slot]) or (on_pad and Input.is_action_just_pressed(PAD_BELT[slot])):
			if on_pad: # Blokla basılan yön tuşu kemerindir; o tuşun kendi eylemi düşer
				_buffers.clear()
				_switch_held = -1.0
			use_quick(slot)


## Yutpa yutar: beden görünmez, karnın içinde kalır. null verilince dışarı tükürülür.
## shown: beden görünür kalır (devin avucunda); yerini tutan çizer.
func swallow(by: Node2D, shown := false) -> void:
	unite(false)
	swallowed_by = by
	visual.visible = by == null or shown
	visual.sprite.position = Vector2.ZERO
	visual.sprite.rotation = 0.0
	velocity = Vector2.ZERO
	if by == null:
		is_invulnerable = false


func die() -> void:
	if swallowed_by != null:
		swallow(null)
	# Cana bakılmaz: eriyen, gagalanan ya da yanan beden buraya canı zaten bitmişken gelir (OT-32).
	if state_machine.current.name == &"Dead":
		return
	if horse != null:
		dismount()
	health.take_damage(health.current)
	state_machine.transition_to(&"Dead")


## Kutsal ağaçta dinlenince ve dirilince çağrılır.
func restore() -> void:
	_apply_attributes()
	health.reset()
	stamina.reset()
	flask.refill()
	boons.clear()
	poison.cure()
	spell_waits.clear()
	unite(false)
	refresh_tin()
	_ride_guard_used = 0


func respawn(at: Vector2) -> void:
	if horse != null:
		dismount()
	global_position = at
	last_ground_position = at
	velocity = Vector2.ZERO
	restore()
	_buffers.clear()
	_hurt_protection_left = 0.0
	state_machine.transition_to(&"Idle")
	camera.reset_smoothing()


func _apply_attributes() -> void:
	var progression := GameManager.PROGRESSION
	var levels := GameManager.levels
	health.max_health = _base_health + levels[GameManager.VITALITY] * progression.health_per_level
	stamina.max_stamina = _base_stamina + levels[GameManager.ENDURANCE] * progression.stamina_per_level
	hitbox.power = (1.0 + levels[GameManager.STRENGTH] * progression.damage_per_level) * weapon_power()


## Demircinin kademesi: her kademe hasarı biraz artırır.
func weapon_power() -> float:
	return 1.0 + (GameManager.weapon_level(weapon.id) * stats.upgrade_damage if weapon != null else 0.0)


## Vuruşun zehri kana karışır; takı (Arbağ) hem gücünü hem süresini düşürür.
## Düşmanın ve tuzağın verdiği hasar; zorluk payını burada alır. Düşüş ve ölüm buradan geçmez.
func wound(amount: float) -> void:
	health.take_damage(amount * GameManager.rules().damage_taken)


func _take_poison(hit: HitInfo) -> void:
	if hit.attack == null or is_dead():
		return
	var resist := 1.0 - minf(talisman_total(&"poison_resist"), 1.0)
	poison.infect(hit.attack.poison * resist * GameManager.rules().damage_taken, hit.attack.poison_time * lerpf(1.0, resist, 0.5))


## Zehir son canı götürdü.
func _succumb() -> void:
	if horse != null:
		dismount()
	if swallowed_by != null:
		swallow(null)
	state_machine.transition_to(&"Dead")


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead() or _hurt_protection_left > 0.0 or (is_invulnerable and not _outrun(hit)):
		return Hurtbox.Result.IGNORED
	if state_machine.current.name == &"Block" and hit.direction != facing and hit.attack.can_be_blocked:
		return _block_hit(hit)
	if horse == null and hit.attack.warning() == AttackData.Warning.ROLL and hit.attack.glint_offset != Vector2.ZERO and not GameManager.has_flag("ders:kizil"):
		GameManager.set_flag("ders:kizil")
		red_struck.emit("Kızıl parlayan vuruşu kalkan tutmaz. {roll}: Takla at")
	if horse != null:
		return _brace_on_horse(hit) if ride_guard_left() > 0 else _fall_from_horse(hit)
	var is_empty_body := state_machine.current.name == &"Spirit"
	var guarded := boons.is_guarded() and not is_empty_body
	wound(hit.damage * (stats.body_hit_multiplier if is_empty_body else 1.0) * armor_ratio(hit) * talisman_ratio(hit, is_empty_body)
			* (1.0 - boons.guard_ratio if guarded else 1.0))
	_take_poison(hit)
	if is_empty_body:
		tin.drain(stats.body_hit_tin)
	if guarded and not is_dead():
		visual.take_hit(hit)
		AudioManager.play_at(&"block_1", global_position)
		boons.spend_guard(hit.direction)
		_hurt_protection_left = stats.hurt_protection
		return Hurtbox.Result.HIT
	visual.take_hit(hit)
	AudioManager.play_at(&"hurt", global_position)
	_reel(hit.direction, hit.attack.force, hit.attack.spares_footing)
	velocity.x = hit.direction * hit.attack.knockback
	_footing_left = 0.6 if hit.attack.spares_footing else 0.0
	_hurt_protection_left = stats.hurt_protection
	stagger_duration = stats.hurt_duration
	state_machine.transition_to(&"Dead" if is_dead() else &"Hurt")
	return Hurtbox.Result.HIT


## Savrulmanın kademesi: hafifte sarsılır, ağırda vurana dönüp ayakları kayar, en ağırda yerden kopar. Süre hepsinde aynıdır.
func _reel(direction: int, force: AttackData.Force, keeps_ground := false) -> void:
	is_launched = false
	if force == AttackData.Force.LIGHT or state_machine.current.name == &"Spirit":
		visual.hurt_pose = &"Hurt" if direction != facing else &"Hurt_back"
		return
	facing = -direction
	visual.hurt_pose = &"Hurt_heavy" if force == AttackData.Force.HEAVY else &"Hurt_launch"
	if force == AttackData.Force.LAUNCH and is_on_floor() and not keeps_ground and not is_dead():
		velocity.y = -stats.launch_hop
		is_launched = true


## Dar dalda savrulan alp ucuna gelince durur; havadaysa olağan düşer.
func _hold_footing(delta: float) -> void:
	if _footing_left <= 0.0 or not is_on_floor() or is_zero_approx(velocity.x):
		return
	if state_machine.current.name not in [&"Hurt", &"Block"]:
		return
	var from := global_position + Vector2(signf(velocity.x) * 5.0 + velocity.x * delta, -4)
	if get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 12), collision_mask)).is_empty():
		velocity.x = 0.0


## Taklanın dokunulmazlığı çok hızlı vuruşa geç mi kaldı?
func _outrun(hit: HitInfo) -> bool:
	return (hit.attack != null and hit.attack.outruns_roll and state_machine.current.name == &"Roll"
			and roll_age > stats.iframe_start + (hit.attack.roll_window if hit.attack.roll_window > 0.0 else stats.tight_iframe))


## Yaralamadan savurur (kalkanla itilme): takla dâhil ne yapıyorsa kesilir.
func shove(direction: int, speed: float, duration: float) -> void:
	if is_dead() or horse != null:
		return
	stagger_duration = duration
	_reel(direction, AttackData.Force.HEAVY)
	state_machine.transition_to(&"Hurt")
	velocity = Vector2(direction * speed, -speed * 0.35)


## Bedeni verilen hızla fırlatır: yere değene ya da süre bitene kadar sürtünme de tuş da işlemez.
func fling(speed: Vector2, duration: float) -> void:
	if is_dead() or horse != null:
		return
	stagger_duration = duration
	is_launched = false
	visual.hurt_pose = &"Hurt_launch"
	if not is_zero_approx(speed.x):
		facing = -signi(int(speed.x))
	state_machine.transition_to(&"Hurt")
	is_flung = true
	velocity = speed


## Ara sahne sürerken ve hemen ardından yaralanmaz.
func shelter(duration: float) -> void:
	_hurt_protection_left = maxf(_hurt_protection_left, duration)


## Sahne geçildi: uzun koruma da biter, yalnızca kısa bir pay kalır.
func end_shelter() -> void:
	_hurt_protection_left = minf(_hurt_protection_left, 0.8)


## Ara sahne ruhla sürer: beden yaralanmaz, Tin azalmaz, ruh geri çağrılmaz. Bitince beden kısa süre daha korunur.
func keep_spirit_out(on: bool) -> void:
	_hurt_protection_left = INF if on else 1.0
	if state_machine.current.name == &"Spirit":
		state_machine.current.is_kept = on


func _block_hit(hit: HitInfo) -> Hurtbox.Result:
	if _parry_left > 0.0 and hit.attack.can_be_parried:
		_parry_cooldown_left = 0.0
		return Hurtbox.Result.PARRIED
	stamina.drain(hit.attack.block_stamina_cost)
	velocity.x = hit.direction * hit.attack.knockback
	_footing_left = 0.6 if hit.attack.spares_footing else 0.0
	if stamina.is_empty():
		stagger_duration = stats.guard_break_duration
		AudioManager.play_at(&"guard_break", global_position)
		visual.hurt_pose = &"Hurt_heavy"
		state_machine.transition_to(&"Hurt")
	return Hurtbox.Result.BLOCKED


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if result == Hurtbox.Result.BLOCKED:
		hitbox.interrupt()
		velocity.x = -facing * stats.recoil_speed
	elif result == Hurtbox.Result.HIT:
		if is_united:
			tin.gain(stats.unity_tin_per_hit)
			if state_machine.current.name == &"AirAttack" and is_zero_approx(hitbox.attack.plunge_speed):
				velocity.y = minf(velocity.y, -stats.air_hit_lift)
			return
		match state_machine.current.name:
			&"Execute":
				tin.gain(stats.execute_tin)
			&"AirAttack":
				if is_zero_approx(hitbox.attack.plunge_speed):
					velocity.y = minf(velocity.y, -stats.air_hit_lift)
				tin.gain(stats.tin_per_hit)
			_:
				tin.gain(stats.tin_per_hit)


func _wield(new_weapon: WeaponData) -> void:
	weapon = new_weapon
	_apply_attributes()
	_show_weapon()
	weapon_changed.emit(weapon)


## Yuvalarda olmayan ya da artık sahip olunmayan silahları düzeltir; bulunan silahı kuşanmak oyuncuya kalır.
func _fill_slots() -> void:
	var slots := GameManager.weapon_slots
	var owned := owned_weapons().map(func(item: WeaponData) -> String: return item.id)
	for i in 2:
		if slots[i] not in owned or (i == 1 and slots[1] == slots[0]):
			slots[i] = ""
	# Bulunan silah kendiliğinden yuvaya girmez; eli boş kalan ilk silahı, iki yuvasız eski kayıt ikisini alır.
	for i in 2:
		if slots[i].is_empty() and (GameManager.are_slots_unset or i == GameManager.active_slot):
			for id: String in owned:
				if id not in slots:
					slots[i] = id
					break
	GameManager.are_slots_unset = false
	if GameManager.is_belt_unset:
		GameManager.is_belt_unset = false
		for id: String in GameManager.goods.keys():
			var item := ConsumableData.find(id)
			if item != null and item.usable and item.is_owned():
				GameManager.add_quick(id)
	# Sahip olunmayan ya da iki kez takılı takı yuvadan çıkar; takılar kendiliğinden takılmaz.
	var worn := GameManager.talisman_slots
	var owned_talismans := owned_talismans().map(func(item: TalismanData) -> String: return item.id)
	for i in 2:
		if worn[i] not in owned_talismans or (i == 1 and worn[1] == worn[0]):
			worn[i] = ""


## Heybe açılınca basılı tuşlar bırakılmış sayılır, beklettiği basışlar da düşer.
func _release_input() -> void:
	_buffers.clear()
	_roll_held = 0.0
	_switch_held = -1.0
	_roll_armed = false
	_sprint_exhausted = false


func _show_weapon() -> void:
	_sheet = armor.sheet_for(weapon, is_kut_bound)
	if visual.sprite.sprite_frames == null: # Bölüm kurulurken arka plan yüklemesi beklenmez: motor o sırada yarım sahneyi çizer
		AlpSheets.take(_sheet)
	_keep_sheets()
	_show_sheet()
	visual.slash_color = weapon.slash_color
	visual.slash_thickness = weapon.slash_thickness


## Beklenen çizim hazırsa gösterir. Saldırı eski silahla başlamaz: `must` yüklemenin bitmesini bekler.
func _show_sheet(must := false) -> void:
	if _sheet.is_empty():
		return
	var frames := AlpSheets.take(_sheet) if must else AlpSheets.find(_sheet)
	if frames != null:
		_sheet = ""
		visual.set_frames(frames)


## Bellekte duracak çizimler: iki yuva, eldeki, beklenen ödünç silah ve Heybe'de seçili olan.
func _keep_sheets() -> void:
	var paths: Array[String] = []
	for item: WeaponData in [weapon, slot_weapon(0), slot_weapon(1), _expected]:
		if item != null:
			paths.append(armor.sheet_for(item))
			if is_kut_bound:
				paths.append(armor.sheet_for(item, true))
	if _tried_weapon != null:
		paths.append(armor.sheet_for(_tried_weapon, is_kut_bound))
	if _tried_armor != null:
		paths.append(_tried_armor.sheet_for(weapon, is_kut_bound))
	AlpSheets.keep(paths)


## Heybe'de seçilen silahın ya da zırhın çizimini arka planda hazırlar; başka eşyada bırakır.
func prepare_look(item: ItemData) -> void:
	var tried_weapon := item as WeaponData
	var tried_armor := item as ArmorData
	if tried_weapon != _tried_weapon or tried_armor != _tried_armor:
		_tried_weapon = tried_weapon
		_tried_armor = tried_armor
		_keep_sheets()


## Yerde ya da ocakta duran ödünç silahın çizimi önceden hazır olsun; artık alınamazsa null.
func expect_borrow(item: WeaponData) -> void:
	if item != _expected:
		_expected = item
		_keep_sheets()


## Silah yalnızca boştayken değişir; saldırı sırasında basılan tuş kısa süre bekler.
func _try_switch_weapon() -> void:
	if not can_interact() or not consume(&"switch_weapon"):
		return
	if borrowed != null:
		drop_borrowed()
		AudioManager.play_at(&"equip", global_position)
		return
	if slung != null:
		borrow(slung, true)
		return
	var other := slot_weapon(1 - GameManager.active_slot)
	if other != null:
		GameManager.active_slot = 1 - GameManager.active_slot
		_wield(other)
		AudioManager.play_at(&"equip", global_position)


## Burada ıslık çalınsa gelecek bir at var mı?
func can_call_horse() -> bool:
	return GameManager.has_flag(Horse.FLAG) and get_tree().get_nodes_in_group(&"horses").any(
			func(candidate: Horse) -> bool: return candidate.can_answer(self))


## Islıkla atı çağırır: yalnızca at bulunmuşsa, yayayken ve atın girebildiği yerde (HorseZone).
func _try_call_horse() -> void:
	if not consume(&"call_horse"):
		return
	if horse != null or not is_on_floor() or is_dead():
		return
	if not GameManager.has_flag(Horse.FLAG):
		return
	AudioManager.play_at(&"horse_whistle", global_position)
	for candidate: Horse in get_tree().get_nodes_in_group(&"horses"):
		if candidate.can_answer(self):
			candidate.summon(self)
			return
	horse_call_refused.emit("At bu yola giremez.")


## Sıradaki dolu büyü yuvasına geçer; başka dolu yuva yoksa geçmez.
func _try_switch_spell() -> void:
	if not consume(&"switch_spell"):
		return
	if spell == null:
		return
	var from := GameManager.spell_slots.find(spell.id)
	for i in range(1, GameManager.SPELL_SLOTS):
		var slot := (from + i) % GameManager.SPELL_SLOTS
		if slot_spell(slot) != null:
			GameManager.active_spell = slot
			spells_changed.emit()
			AudioManager.play(&"ui_tab")
			return


func _fade_sight(color: Color, duration: float) -> void:
	if _sight_tween != null:
		_sight_tween.kill()
	_sight_tween = create_tween()
	_sight_tween.tween_property(sight, "color", color, duration)


func _play_state_sound(state: StringName) -> void:
	var landed := _last_state == &"Fall" and is_on_floor()
	_last_state = state
	AudioManager.play_at(&"land" if landed else STATE_SOUNDS.get(state, &""), global_position)


## Ağırlık hissi: kalkışta ve duruşta toz, zıplarken uzayıp inerken ezilme.
func _react_to_state(state: StringName) -> void:
	var was_airborne := _fall_speed > 0.0
	if is_on_floor() and was_airborne and state not in [&"Jump", &"Fall"]:
		var weight := clampf(_fall_speed / stats.max_fall_speed, 0.0, 1.0)
		visual.squash(stats.land_squash * weight)
		GameFeel.spawn_dust(get_parent(), global_position, 0.5 + weight)
	_fall_speed = 0.0
	match state:
		&"Jump":
			visual.squash(-stats.jump_stretch)
			GameFeel.puff(get_parent(), global_position, -facing, 4, 0.7)
		&"Roll":
			visual.squash(stats.land_squash * 0.5)
			GameFeel.puff(get_parent(), global_position, -facing, 8, 1.2)
		&"Sprint":
			GameFeel.puff(get_parent(), global_position, -facing, 6, 1.1)
		&"Run":
			if absf(velocity.x) < stats.move_speed * 0.4 and is_on_floor():
				GameFeel.puff(get_parent(), global_position, -facing, 3, 0.7)
		&"Idle":
			if absf(velocity.x) > stats.move_speed * 0.6 and is_on_floor():
				GameFeel.puff(get_parent(), global_position, signi(int(velocity.x)), 4, 0.8)


## Koşu döngüsünde ayaklar ilk karede ve tam ortada yere basar.
func _play_step() -> void:
	var sprite := visual.sprite
	if sprite.animation not in STEP_ANIMATIONS or not is_on_floor():
		return
	var beat := sprite.sprite_frames.get_frame_count(sprite.animation) / 2
	if horse != null and absf(velocity.x) >= stats.ride_speed * 0.5:
		beat *= 2 # Dörtnalın sesi üç vuruşluk bir adımdır, sonra at havadadır
	if sprite.frame % beat == 0:
		AudioManager.play_at(_hoof_sound() if horse != null else step_sound, global_position)


## Toynak sesi: hıza (adım ya da dörtnal) ve zemine (toprak ya da taş) göre.
func _hoof_sound() -> StringName:
	var walking := absf(velocity.x) < stats.ride_speed * 0.5
	var stone := step_sound == &"step_stone"
	var sound := &"hoof_walk" if walking else &"hoof"
	if stone:
		sound = &"hoof_walk_stone" if walking else &"hoof_stone"
	return sound


func _is_buffered(action: StringName) -> bool:
	# Yutulan beden kıpırdayamaz; ruh dışarı çıkabilir, ruhken tuşlar ruhundur
	if swallowed_by != null and action != &"spirit" and state_machine.current.name != &"Spirit":
		return false
	return _buffers.get(action, 0.0) > 0.0


func _update_timers(delta: float) -> void:
	_coyote_left = stats.coyote_time if is_on_floor() else _coyote_left - delta
	if is_on_floor():
		last_ground_position = global_position
		_air_attack_used = false
	_roll_cooldown_left -= delta
	_hurt_protection_left -= delta
	_footing_left -= delta
	for id: String in spell_waits.keys():
		spell_waits[id] -= delta
		if spell_waits[id] <= 0.0:
			spell_waits.erase(id)
			spell_ready.emit(id)
	_parry_left -= delta
	_parry_cooldown_left -= delta


func _read_input(delta: float) -> void:
	for action in _buffers:
		_buffers[action] -= delta
	for action: StringName in [&"jump", &"heal", &"spirit", &"interact", &"spell", &"call_horse", &"unity"]:
		if Input.is_action_just_pressed(action):
			_buffers[action] = stats.unity_buffer_time if action == &"unity" else stats.input_buffer_time
	for action: StringName in [&"light_attack", &"heavy_attack", &"switch_weapon"]:
		if Input.is_action_just_pressed(action):
			_buffers[action] = stats.attack_buffer_time
	if Input.is_action_just_pressed(&"block") and _parry_cooldown_left <= 0.0:
		_parry_left = stats.parry_window
		_parry_cooldown_left = stats.parry_cooldown
	_read_roll_button(delta)
	_read_switch_button(delta)
	_read_belt()


## Kısa basış sıradaki büyü (tuş bırakılınca), basılı tutma büyü çemberi.
func _read_switch_button(delta: float) -> void:
	if Input.is_action_just_pressed(&"switch_spell"):
		_switch_held = 0.0
	if _switch_held < 0.0:
		return
	if Input.is_action_just_released(&"switch_spell"):
		_switch_held = -1.0
		_buffers[&"switch_spell"] = stats.input_buffer_time
	elif Input.is_action_pressed(&"switch_spell"):
		_switch_held += delta
		if _switch_held >= stats.wheel_hold_time:
			_switch_held = -1.0
			if state_machine.current.name != &"Spirit" and GameManager.knows_drum() and not owned_spells().is_empty():
				wheel_requested.emit()


## Kısa basış takla (tuş bırakılınca), basılı tutma koşma.
func _read_roll_button(delta: float) -> void:
	# Menüde basılıp oyunda bırakılan tuş (gamepad B) takla attırmasın.
	if Input.is_action_just_pressed(&"roll"):
		_roll_armed = true
	if Input.is_action_just_released(&"roll"):
		if _roll_armed and _roll_held < stats.sprint_hold_time:
			_buffers[&"roll"] = stats.input_buffer_time
		_roll_armed = false
	if Input.is_action_pressed(&"roll"):
		_roll_held += delta
		_sprint_exhausted = _sprint_exhausted or stamina.is_empty()
	else:
		_roll_held = 0.0
		_sprint_exhausted = false
