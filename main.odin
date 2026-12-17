package main

import "core:fmt"
import rl "vendor:raylib"

Input :: enum {
	RIGHT,
	LEFT,
	JUMP,
	ATTACK,
}

NinjaState :: enum {
	IDLE,
	ATTACK,
	DEFEND,
	HURT,
	JUMP,
	MOVE,
	INVISIBILITY,
	TELEPORT,
}

AnimationState :: struct {
	frameCount: int,
	frame:      int,
	duration:   f32,
	timer:      f32,
}

Animation :: struct {
	textures:       [20]rl.Texture2D, // NOTE: 20 here is just an estimate onn the max number of frames needed
	animationState: AnimationState,
}


EntityType :: enum {
	REMOVED,
	PLAYER,
}

Entity :: struct {
	pos:        rl.Vector2,
	velocity:   rl.Vector2,
	hitbox:     rl.Vector2,
	type:       EntityType,
	state:      NinjaState,
	prevState:  NinjaState,
	grounded:   bool,
	animations: [NinjaState]Animation,
	texture:    rl.Texture2D,
}

MAX_ENTITIES :: 1000
PLAYER_ID :: 1
LAST_ENTITY_ID := PLAYER_ID
SHOW_HITBOX := true

add_entity :: proc(entities: ^[MAX_ENTITIES]Entity, entity: Entity) {
	for i := 1; i < LAST_ENTITY_ID; i += 1 {
		if entities[i].type == .REMOVED {
			entities[i] = entity
			return
		}
	}
	assert(LAST_ENTITY_ID < MAX_ENTITIES, "max entites reached")
	entities[LAST_ENTITY_ID] = entity
	LAST_ENTITY_ID += 1
}

remove_entity :: proc(entities: ^[MAX_ENTITIES]Entity, id: int) {
	assert(id > 0 && id <= LAST_ENTITY_ID, "removing an entity from out of bounds")
	entities[id].type = .REMOVED
}

input :: proc(dt: f32, entities: ^[MAX_ENTITIES]Entity) {
	ninja := &entities[PLAYER_ID]

	ninja.state = .IDLE
	if (rl.IsKeyDown(.A)) {
		ninja.pos.x -= dt * ninja.velocity.x
		ninja.state = .MOVE
	}
	if (rl.IsKeyDown(.D)) {
		ninja.pos.x += dt * ninja.velocity.x
		ninja.state = .MOVE
	}
}

load_ninja_animation :: proc(
	formatted_path: string,
	ninja: ^Entity,
	type: NinjaState,
	frame_count: int,
	duration: f32,
) {
	ninja.animations[type].animationState.frameCount = frame_count
	ninja.animations[type].animationState.duration = duration
	textures: [20]rl.Texture2D
	for i in 0 ..< frame_count {
		path := fmt.ctprintf(formatted_path, i + 1)
		textures[i] = rl.LoadTexture(path)
	}
	ninja.animations[type].textures = textures
}

load_ninja_animations :: proc(ninja: ^Entity) {
	load_ninja_animation(
		"/home/omar/Work/ninja/assets/Pixel_DarkNinja_32px/frames/Idle/%02d.png",
		ninja,
		.IDLE,
		8,
		0.075,
	)

	load_ninja_animation(
		"/home/omar/Work/ninja/assets/Pixel_DarkNinja_32px/frames/Move/%02d.png",
		ninja,
		.MOVE,
		8,
		0.075,
	)
}

update_animation_state :: proc(dt: f32, animation_state: ^AnimationState) {
	animation_state.timer += dt
	if (animation_state.timer >= animation_state.duration) {
		animation_state.timer -= animation_state.duration
		animation_state.frame += 1
		animation_state.frame %= animation_state.frameCount
	}
}

reset_animation_state :: proc(animation_state: ^AnimationState) {
	animation_state.frame = 0
	animation_state.timer = 0
}

reset_all_animation_states :: proc(entity: ^Entity) {
	for &anim in entity.animations {
		reset_animation_state(&anim.animationState)
	}
}

play_ninja_animations :: proc(dt: f32, ninja: ^Entity) {

	animation := ninja.animations[ninja.state].animationState
	reset_all_animation_states(ninja)
	ninja.animations[ninja.state].animationState = animation
	update_animation_state(dt, &ninja.animations[ninja.state].animationState)
	ninja.texture =
		ninja.animations[ninja.state].textures[ninja.animations[ninja.state].animationState.frame]
}

animations :: proc(dt: f32, entities: ^[MAX_ENTITIES]Entity) {
	play_ninja_animations(dt, &entities[PLAYER_ID])
}

draw_entities :: proc(entities: [MAX_ENTITIES]Entity) {
	for i := 1; i < LAST_ENTITY_ID; i += 1 {
		if SHOW_HITBOX {
			rect: rl.Rectangle = {
				x      = entities[i].pos.x,
				y      = entities[i].pos.y,
				width  = entities[i].hitbox.x,
				height = entities[i].hitbox.y,
			}
			rl.DrawRectangleLinesEx(rect, 2, rl.RED)
		}
		rl.DrawTextureV(entities[i].texture, entities[i].pos, rl.WHITE)
	}
}

draw :: proc(dt: f32, entities: ^[MAX_ENTITIES]Entity) {
	animations(dt, entities)
	draw_entities(entities^)

	rl.DrawFPS(2, 2)
}

main :: proc() {
	rl.InitWindow(800, 600, "ninja")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	entities: [MAX_ENTITIES]Entity
	ninja: Entity
	ninja.pos.x = 200
	ninja.pos.y = 200
	ninja.velocity.x = 200
	ninja.hitbox.x = 64
	ninja.hitbox.y = 64
	load_ninja_animations(&ninja)
	add_entity(&entities, ninja)

	dt: f32
	for !rl.WindowShouldClose() {
		dt = rl.GetFrameTime()
		input(dt, &entities)
		rl.BeginDrawing()
		rl.ClearBackground(rl.LIGHTGRAY)
		draw(dt, &entities)
		rl.EndDrawing()
	}
}
