.include "player_visuals.s"
.include "player_states.s"
.include "death_particles.s"


initialize_player:
; setting up position to spawn point
    lda game_info + SPAWN_POSITION_X 
    sta player + PLAYER_LOW_X ;only spawning player in the first nametable/collision table
    lda game_info + SPAWN_POSITION_HIGH_X
    sta player + PLAYER_HIGH_X
    lda game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y


    ;reseting player stuff
    lda #STATE_IDLE
    sta player + PLAYER_CURRENT_STATE
    lda #$ff
    sta player + PLAYER_PREVIOUS_STATE ;putting garbage(ff) into the previous state
                                        ; so we can use update_player_state_info and it wont skip the initialization
                                        ;because state comparisons wont succeed for sure
    lda #$00
    sta player + PLAYER_FRAME
    sta player + PLAYER_VELOCITY_X
    sta player + PLAYER_VELOCITY_Y
    sta player + PLAYER_FLAGS
    sta player + PLAYER_ANIM_TIMER
    sta dash_elapsed_frames; reseting the dash timer 


    ;setting up aabb values
    ;technically i could just use aabb values as assembly time constants and it would save space
    ;i dont know why i decided not to do that
    lda #PLAYER_AABB_LOCAL_OFFSET_X
    sta player + PLAYER_AABB_MIN_X
    lda #PLAYER_AABB_LOCAL_OFFSET_Y
    sta player + PLAYER_AABB_MIN_Y

    lda #(PLAYER_AABB_WIDTH + PLAYER_AABB_LOCAL_OFFSET_X)
    sta player + PLAYER_AABB_MAX_X
    lda #(PLAYER_AABB_HEIGHT + PLAYER_AABB_LOCAL_OFFSET_Y)
    sta player + PLAYER_AABB_MAX_Y

    ;;;;;;

    ;intiial set up
    jsr update_player_state_info
    jsr select_player_animation
    jsr select_player_hair_animation
    jsr draw_player

    rts



player_dead:
    lda player + PLAYER_FLAGS
    ora #%00000100 ;TODO: add constant for every player flag and physics flag
    sta player + PLAYER_FLAGS

    jsr death_sfx

    jsr spawn_death_orbs

    jsr hide_player_oam

    jsr start_general_shake

    @done:
        rts





update_player_dead:
    jsr update_death_orbs

    lda death_orb_timer
    bne @done

    ;otherwise our dead animation was played and we can revive player
    lda game_info + SPAWN_POSITION_HIGH_X

    ;if the player is spawning on the right side of the screen, the camera_x is set to 255
    ;if the player is spawning in the left side then it is set to 0
    beq:+
        lda #255
        sta scroll + SCROLL_X_COPY
        jmp @skip
    :
    lda #0
    sta scroll + SCROLL_X_COPY


    @skip:
        jsr initialize_player
        jsr initialize_shards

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

    lda pause_menu + PAUSE_MENU_IO 
    and #1
    beq @skip_flicker
        lda same_scanline 
        and #1
        beq @skip_flicker
            lda flicker 
            and #1
            bne @skip_flicker
                jsr hide_player_oam
                jmp @done
    @skip_flicker:
    jsr update_player_oam_positions
    jsr update_player_hair_oam_positions

    jsr update_player_oam_attributes

    jsr update_player_oam_tiles
    jsr update_hair_oam_tiles

    @done:
    rts

is_on_same_scanline:
    lda #0 
    sta same_scanline ; stores 0 at same_scanline at the start so that default is the player not overlaping with text
    lda pause_menu + PAUSE_MENU_IO 
    and #1 ; checks if the menu is on or off
    beq:+ ; if its off, skips straight to the end
        lda #RESUME_TEXT_Y_POS ; loads the position of resume text
        sec 
        sbc #EXTRA_TEXT_BUFFER ; minuses the position by the predetermined buffer to give extra room in case player head is above text, but legs are bellow
        cmp player + PLAYER_Y ; carry clear when a < m, meaning if a < m = resume_y < player_y, it goes to end (its anoying that y grows downwards on nes, took me a while to figure out)
        bcs @end
            lda #TITLE_TEXT_Y_POS ; loads the pos of title text, which is the bottom text
            clc 
            adc #EXTRA_TEXT_BUFFER ; adds the extra buffer to it, since y grows downwards, it basically adds an extra buffer bellow the text
            cmp player + PLAYER_Y ; compares the values
            bcc @end ; if carry clear, it ends, if set, stores #1 to same scanline
                lda #1
                sta same_scanline 
    :
    @end:
        rts
