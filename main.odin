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
	TotalframeCount: int,
	frameDuration:   f32,
	frameNumber:     int,
}

Animation :: struct {
	Textures:       [dynamic]rl.Texture2D,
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

MAX_ENTITIES :: 10000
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
	ninja.animations.idle.animationState.TotalFrameCount = 8
	ninja.animations.idle.animationState.frameDuration = 100
	idle: [ninja.animations.idle.animationState.TotalFrameCount]rl.Texture2D
	for i in 0 ..< 8 {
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

play_ninja_animations :: proc(dt: float, ninja: ^Entity) {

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
	ninja.hitbox.x = 50
	ninja.hitbox.y = 50
	load_ninja_animations(&ninja)
	add_entity(&entities, ninja)

	dt: f32
	for !rl.WindowShouldClose() {
		dt = rl.GetFrameTime()
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		draw_entities(entities)
		rl.EndDrawing()
	}
}
