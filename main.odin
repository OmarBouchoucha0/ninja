package main

import "core:fmt"
import rl "vendor:raylib"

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

NinjaAnimations :: struct {
	idle: Animation,
}

EntityType :: enum {
	REMOVED,
	PLAYER,
}

Entity :: struct {
	pos:        rl.Vector2,
	hitbox:     rl.Vector2,
	type:       EntityType,
	state:      NinjaState,
	animations: NinjaAnimations,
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

load_ninja_idle_animations :: proc(ninja: ^Entity) {
	idle_frame_count := 8
	ninja.animations.idle.animationState.frameCount = idle_frame_count
	ninja.animations.idle.animationState.duration = 100
	idle: [20]rl.Texture2D
	for i in 0 ..< idle_frame_count {
		path := fmt.ctprintf(
			"/home/omar/Work/ninja/assets/Pixel_DarkNinja_32px/frames/Idle/%02d.png",
			i + 1,
		)
		idle[i] = rl.LoadTexture(path)
	}
	ninja.animations.idle.textures = idle
}

load_ninja_animations :: proc(ninja: ^Entity) {
	load_ninja_idle_animations(ninja)
}

update_animation_state :: proc(dt: f32, animation_state: ^AnimationState) {
	animation_state.timer += dt
	if (animation_state.timer >= animation_state.duration) {
		animation_state.timer -= animation_state.duration
		animation_state.frame += 1
		animation_state.frame %= animation_state.frameCount
	}
}

play_ninja_animations :: proc(dt: f32, ninja: ^Entity) {
	update_animation_state(dt, &ninja.animations.idle.animationState)
	ninja.texture = ninja.animations.idle.textures[ninja.animations.idle.animationState.frame]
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

main :: proc() {
	rl.InitWindow(800, 600, "ninja")
	defer rl.CloseWindow()

	entities: [MAX_ENTITIES]Entity
	ninja: Entity
	ninja.pos.x = 200
	ninja.pos.y = 200
	ninja.hitbox.x = 64
	ninja.hitbox.y = 64
	load_ninja_animations(&ninja)
	add_entity(&entities, ninja)

	dt: f32
	for !rl.WindowShouldClose() {
		dt = rl.GetFrameTime()

		play_ninja_animations(dt, &entities[PLAYER_ID])
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		draw_entities(entities)
		rl.EndDrawing()
	}
}
