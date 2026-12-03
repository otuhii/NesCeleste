.include "player_visuals.s"
.include "player_states.s"
.include "death_particles.s"


initialize_player:
; setting up position to spawn point
    lda game_info + SPAWN_POSITION_X 
    sta player + PLAYER_LOW_X ;only spawning player in the first nametable/collision table
    lda #$00
    sta player + PLAYER_HIGH_X
    lda game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y


    ;reseting player stuff
    lda #STATE_IDLE
    sta player + PLAYER_CURRENT_STATE
    lda #$ff
    sta player + PLAYER_PREVIOUS_STATE ; so we can use update_player_state_info and it wont skip the initialization
                                        ;because state comparisons wont succeed for sure
    lda #$00
    sta player + PLAYER_FRAME
    sta player + PLAYER_VELOCITY_X
    sta player + PLAYER_VELOCITY_Y
    sta player + PLAYER_FLAGS
    sta player + PLAYER_ANIM_TIMER
    sta dash_elapsed_frames; reseting the dash timer 


    ;setting up aabb values
    lda #PLAYER_AABB_LOCAL_OFFSET_X
    sta player + PLAYER_AABB_MIN_X
    lda #PLAYER_AABB_LOCAL_OFFSET_Y
    sta player + PLAYER_AABB_MIN_Y

    lda #(PLAYER_AABB_WIDTH + PLAYER_AABB_LOCAL_OFFSET_X)
    sta player + PLAYER_AABB_MAX_X
    lda #(PLAYER_AABB_HEIGHT + PLAYER_AABB_LOCAL_OFFSET_Y)
    sta player + PLAYER_AABB_MAX_Y

    ;;;;;;

    jsr update_player_state_info
    jsr select_player_animation
    jsr select_player_hair_animation
    jsr draw_player

    rts



player_dead:
    lda player + PLAYER_FLAGS
    and #%00000100 ;add constant for every player flag 
    bne @done

    lda player + PLAYER_FLAGS
    ora #%00000100
    sta player + PLAYER_FLAGS
    jsr death_sfx
    jsr spawn_death_orbs
    jsr hide_player_oam

    @done:
        rts





update_player_dead:
    jsr update_death_orbs

    lda death_orb_timer
    bne @done

    ;otherwise our dead animation was played and we can revive player
    lda #0
    sta scroll + SCROLL_X_COPY
    sta scroll + SCROLL_Y_COPY

    jsr initialize_player

    lda #0
    sta death_orb_timer

    jsr hide_death_orbs_oam

    @done:
        rts



update_player:
    jsr update_player_facing


    jsr update_player_state
    jsr update_player_state_info

    jsr advance_player_animation

    jsr select_player_animation
    jsr select_player_hair_animation

    rts


draw_player:
    ;oam contains this order [top left] [top right] [bottom left] [bottom right]
    jsr update_player_oam_positions
    jsr update_player_hair_oam_positions

    jsr update_player_oam_attributes

    jsr update_player_oam_tiles
    jsr update_hair_oam_tiles

    rts