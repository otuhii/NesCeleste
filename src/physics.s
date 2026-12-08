.include "collision_logic.s"



update_physics:
    jsr update_player_physics
    ; will combine some falling surroudings and stuff too
    rts




update_player_physics:
    jsr update_grounded_flags
    jsr set_player_jump_availability_flag
    lda dash_elapsed_frames;beacuse dash has priority ocer everything in physics its what needs to be checked first
    cmp #$10;check if dash timer has hit the limit
    bcc @dash_timer_valid;if it is valid
    lda #$00;if it is not calid anymore put 0 into dash timer
    sta dash_elapsed_frames
    lda physics_flags;reset the dash flag so we can dash again
    and #%11111110
    sta physics_flags

    @dash_timer_valid:
    lda dash_elapsed_frames;if dash timer is not zero then it is active
    bne @dash_active
    jsr update_player_velocity;hapens when dash is not active so we can update velocity based on input

    @dash_active:
    jsr update_player_dash
    lda dash_elapsed_frames
    bne @skip_jump;we check if we are dashing with timer and if we are we need to skip jump and gravity
    @normal_physics:
    jsr toggle_gravity_apply_flag;it changes if the gravity dtuff is going to be calculated this frame or not
    jsr player_try_jump
    jsr player_apply_jump_acc
    jsr player_apply_gravity

    @skip_jump:;after we are done with dash and if we need to skip it we continue with normal physics
    

    jsr jump_elapsed_frames_increment
    jsr move_player_horizontal
    jsr resolve_horizontal_env_collisions ;using nametable index check from collision table in rom_data, 
                                            ;2 bit per cell for fell possible variants of the cell

    jsr update_wall_memory

    jsr player_apply_wall_movement

    jsr move_player_vertical
    jsr resolve_vertical_env_collisions
    
    jsr check_player_objects_collisions ;using aabb
    jsr update_dash_availability ;if we are on ground we can dash again so we set the flag to 1

    rts



read_controller_dash:
    lda current_frame_controller
    and #BUTTON_B_MASK
    beq @done; if button is not pressed we are done

    lda current_frame_controller
    and #$f0;;we want to check if the dpad was pressed
    beq @done;if it was not pressed we are done

    jsr calculate_dash_direction
    @done:
        rts

calculate_dash_direction:
    lda physics_flags
    and #%00000010
    beq @done 

    @checkDPadDirections:
    ; --- Check UP (Bit 3: $08) ---
    lda current_frame_controller
    and #BUTTON_UP_MASK
    beq @checkDown       ; Skip if Up is not pressed
    lda #DASH_VELOCITY_NEGATIVE
    sta player + PLAYER_VELOCITY_Y        ; Load target variable
    lda physics_flags
    ora #%00000001
    sta physics_flags ;set the flag to dashing while not idle

    @checkDown:
    ; --- Check DOWN (Bit 2: $04) ---
    lda current_frame_controller
    and #BUTTON_DOWN_MASK
    beq @checkLeft       ; Skip if Down is not pressed
    lda #DASH_VELOCITY_POSITIVE
    sta player + PLAYER_VELOCITY_Y        ; Load target variable
    lda physics_flags
    ora #%00000001
    sta physics_flags

    @checkLeft:
    ; --- Check LEFT (Bit 1: $02) ---
    lda current_frame_controller
    and #BUTTON_LEFT_MASK
    beq @checkRight      ; Skip if Left is not pressed
    lda #DASH_VELOCITY_NEGATIVE
    sta player + PLAYER_VELOCITY_X
    lda physics_flags
    ora #%00000001
    sta physics_flags
    jsr adjust_dash_diagonal_velocity_left ; Adjust diagonal velocity for left dash

    @checkRight:
    ; --- Check RIGHT (Bit 0: $01) ---
    lda current_frame_controller
    and #BUTTON_RIGHT_MASK
    beq @turn_off_dash_availability_flag        ; Skip if Right is not pressed
    lda #DASH_VELOCITY_POSITIVE
    sta player + PLAYER_VELOCITY_X
    lda physics_flags
    ora #%00000001
    sta physics_flags
    jsr adjust_dash_diagonal_velocity_right ; Adjust diagonal velocity for right dash

    @turn_off_dash_availability_flag:
    ;lda physics_flags
    ;and #%11111101 ; Clear the second bit to indicate dash is not available
    ;sta physics_flags

    @done:
    rts



update_player_dash:
    lda dash_elapsed_frames
    bne @continue_dash; we are in middle of dash
@try_start:;we are trying to start a dash
    lda physics_flags
    and #%00000010
    beq @done ;if we are not allowed to dash we are done
    lda current_frame_controller
    and #BUTTON_B_MASK
    beq @done; if button is not pressed we are done

    lda previous_frame_controller
    and #BUTTON_B_MASK
    bne @done;if button was pressed in previous frame we are done, we only want to start dash on first frame of button press

    lda #$01
    sta dash_elapsed_frames;westart the dash so we set the timer to 1
    jsr dash_sfx
    jsr read_controller_dash;we check if we are dashing with direction and then put the velocity in 
    lda physics_flags
    and #%00000001
    bne @set_dash_unavailable_flag;if we are dashing while not idle then we dont apply the dash based on facing direction
    jmp @apply_idle_dash

@continue_dash:
    inc dash_elapsed_frames
    jmp @done

@apply_idle_dash:;we need to check which direction we are facing and dash in that direction
    lda physics_flags
    and #%00000001
    bne @done
    lda physics_flags
    and #%00000010
    beq @done ;if we are not allowed to dash we are done
    lda player + PLAYER_FLAGS
    and #%00000001
    bne @left_dash

    ;this is the right dash
    lda #DASH_VELOCITY_POSITIVE
    jmp @store_dash_velocity

@left_dash:;there is only one other direction now so we can just assume it is left if it is not right
    lda #DASH_VELOCITY_NEGATIVE

@store_dash_velocity:;then we put it in player velocity x so it will be calculated later in code
    sta player + PLAYER_VELOCITY_X
    lda #$00;we need to reset y velocity to 0 so we dont fall while dashing
    sta player + PLAYER_VELOCITY_Y

@set_dash_unavailable_flag:
    lda physics_flags
    and #%11111101 ; Clear the second bit to indicate dash is not available
    sta physics_flags
    rts
@done:
    rts





update_player_velocity:
    ;maybe shouldve name it like update_player_horizontal_velocity
    lda wall_jump_lock
    beq @read_input

    dec wall_jump_lock
    rts

    @read_input:
        lda current_frame_controller
        and #BUTTON_LEFT_MASK
        bne @left

        lda current_frame_controller
        and #BUTTON_RIGHT_MASK
        bne @right

        lda #$00
        sta walk_elapsed_frames
        jmp @store_velocity

        @left: 
            jsr set_player_starting_walk_frames
            jsr calculate_starting_walk_frames
            lda #$Fe ;-1 in two's complement
            jmp @store_velocity
        @right:
            jsr set_player_starting_walk_frames
            jsr calculate_starting_walk_frames
            lda #$02

        @store_velocity:
            sta player+PLAYER_VELOCITY_X

    rts



player_try_jump:
    lda current_frame_controller
    and #BUTTON_A_MASK
    beq @done

    lda previous_frame_controller
    and #BUTTON_A_MASK
    bne @done

    lda physics_flags
    and #%00001000
    beq @done ;if we are not allowed to jump we are done
    
    lda wall_memory_frames
    bne @wall_jump

    jmp @jump 

    @wall_jump:
        lda last_wall_side

        cmp #WALL_RIGHT
        beq @right_wall_jump_presets

        cmp #WALL_LEFT
        beq @left_wall_jump_presets

        jmp @done
        
        @right_wall_jump_presets:
            lda current_frame_controller
            and #BUTTON_LEFT_MASK
            beq @small_left_jump

            ;strong jump left
            lda #$fd ;-3
            sta player + PLAYER_VELOCITY_X

            lda #WALL_JUMP_LOCK_DUR
            sta wall_jump_lock
            jmp @jump

            @small_left_jump:
                lda #$ff; -1
                sta player + PLAYER_VELOCITY_X

                lda #(WALL_JUMP_LOCK_DUR/2)
                sta wall_jump_lock
                jmp @jump

        @left_wall_jump_presets:
            lda current_frame_controller
            and #BUTTON_RIGHT_MASK
            beq @small_right_jump

            lda #3
            sta player + PLAYER_VELOCITY_X

            lda #WALL_JUMP_LOCK_DUR
            sta wall_jump_lock

            jmp @jump

            @small_right_jump:
                lda #1
                sta player + PLAYER_VELOCITY_X

                lda #(WALL_JUMP_LOCK_DUR/2)
                sta wall_jump_lock

                jmp @jump

    @jump:
        jsr jump_sfx

        lda #JUMP_VELOCITY
        sta player + PLAYER_VELOCITY_Y

        lda #1
        sta jump_elapsed_frames
        sta wall_memory_frames

        lda player + PLAYER_FLAGS
        and #%11111101
        sta player + PLAYER_FLAGS

        ;we set the jump availability flage to false beacuse we just jumped
        lda physics_flags
        and #%11110111
        sta physics_flags
    @done:
        rts


;a was not pressed, now pressed - starting new jump and initializing timer
;a was pressed, and still holding - apply accelaration
;a released during jump - stop applying accelaration
;jump elapsed frame reaaches max point - stop applying accelaration
player_apply_jump_acc:
    lda physics_flags
    and #%00000100
    beq @done 

    lda jump_elapsed_frames
    beq @done ;

    lda jump_elapsed_frames
    cmp #MAX_JUMP_ACC_FRAME
    beq @stop_acc

    lda current_frame_controller
    and #BUTTON_A_MASK
    beq @stop_acc


    lda player + PLAYER_VELOCITY_Y
    clc
    adc #JUMP_ACCELARATION
    sta player + PLAYER_VELOCITY_Y

    jmp @done

    @stop_acc:
        lda #0
        sta jump_elapsed_frames

    @done:
        rts



player_apply_gravity:
    ;first checking if the speed is the dashing downward speed
    ;if it is change it to max fall speed
    lda physics_flags
    and #%000000100
    beq @done 

    lda player + PLAYER_VELOCITY_Y
    cmp #$03
    beq @change_dashing_speed_to_falling_speed 

    lda player + PLAYER_VELOCITY_Y
    cmp #DASH_VELOCITY_POSITIVE
    beq @change_dashing_speed_to_falling_speed 

    ;normal gravity application
    lda player + PLAYER_VELOCITY_Y
    cmp #MAX_FALL_SPEED
    beq @done

    clc 
    adc #GRAVITY
    sta player + PLAYER_VELOCITY_Y
    rts

    @change_dashing_speed_to_falling_speed:
        lda #MAX_FALL_SPEED
        sta player + PLAYER_VELOCITY_Y

    @done:
        rts



move_player_horizontal:
    lda wall_jump_lock
    bne @normal_case

    ;we need to check if we are idle dashing then we shouldnt be able to skip calculations
    lda player + PLAYER_VELOCITY_X
    cmp #DASH_VELOCITY_NEGATIVE;dashing velocity left
    beq @normal_case

    lda player + PLAYER_VELOCITY_X
    cmp #DASH_VELOCITY_POSITIVE;dashing velocity right
    beq @normal_case

    ;skips the movement calculation if frame counter is even
    lda walk_elapsed_frames
    and #%00000001
    bne @skip

    @normal_case:
    lda player + PLAYER_LOW_X
    clc
    adc player + PLAYER_VELOCITY_X
    sta player + PLAYER_LOW_X
    
    lda player + PLAYER_VELOCITY_X ; if a velocity would be negative we need to account for moving backwards
                                    ;if position is 0100 and velocity is FF(-1) we dont want to have 01FF but we want to have 00FF
    bmi @negative
    @positive:
        lda player + PLAYER_HIGH_X
        adc #$00
        jmp @done
    @negative:
        lda player + PLAYER_HIGH_X
        adc #$ff ;if carry is 1 we would get 0
                ;if carry is 0 we would get -1(ff)
    @done:
        sta player + PLAYER_HIGH_X
        rts

    @skip:
        rts

move_player_vertical:
    clc
    lda player + PLAYER_Y
    adc player + PLAYER_VELOCITY_Y
    sta player + PLAYER_Y

    rts

adjust_dash_diagonal_velocity_left:;checks if we already are dashing in vertical to change it to diagnal left
    lda player + PLAYER_VELOCITY_Y
    cmp #$00;if the y velocity is 0 then we are not dashing in vertical so we dont need to change it
    beq @done

    cmp #DASH_VELOCITY_NEGATIVE;upward dash velocity
    beq @up

    cmp #DASH_VELOCITY_POSITIVE;downward dash velocity
    beq @down

    lda #$00
    sta player + PLAYER_VELOCITY_Y
    rts

    @up:
        lda #$fe
        sta player + PLAYER_VELOCITY_Y
        lda #$fe
        sta player + PLAYER_VELOCITY_X
        rts

    @down:
        lda #$02
        sta player + PLAYER_VELOCITY_Y
        lda #$fe
        sta player + PLAYER_VELOCITY_X
        rts

    @done:
        rts

adjust_dash_diagonal_velocity_right:;checks if we already are dashing in vertical to change it to diagnal right
    lda player + PLAYER_VELOCITY_Y
    cmp #$00;if the y velocity is 0 then we are not dashing in vertical so we dont need to change it
    beq @done

    cmp #DASH_VELOCITY_NEGATIVE;upward dash velocity
    beq @up

    cmp #DASH_VELOCITY_POSITIVE;downward dash velocity
    beq @down

    lda #$00
    sta player + PLAYER_VELOCITY_Y
    rts

    @up:
        lda #$fe
        sta player + PLAYER_VELOCITY_Y
        lda #$02
        sta player + PLAYER_VELOCITY_X
        rts

    @down:
        lda #$02
        sta player + PLAYER_VELOCITY_Y
        lda #$02
        sta player + PLAYER_VELOCITY_X
        rts

    @done:
        rts

update_dash_availability:
    lda player + PLAYER_FLAGS
    and #%00000010
    beq @done;if we are not on ground we dont need to set the dash flag

    lda physics_flags
    ora #%00000010
    sta physics_flags ;we can dash again so we set the flag to 1

    @done:
        rts


toggle_gravity_apply_flag:
    lda physics_flags
    and #%00000100
    beq @set_flag
    
    lda physics_flags
    and #%11111011
    sta physics_flags
    rts

    @set_flag:
        lda physics_flags
        ora #%00000100
        sta physics_flags
        rts



player_apply_wall_movement:
    lda wall_jump_lock
    bne @done

    lda player_wall_contact
    beq @done


    lda current_frame_controller
    and #BUTTON_UP_MASK
    bne @climb_up

    lda #1
    sta player + PLAYER_VELOCITY_Y
    jmp @done

    @climb_up:
        ;add also frame counter that player moves so you cannot climb forever
        lda #$ff
        sta player + PLAYER_VELOCITY_Y
        jmp @done

    @done:
        rts

set_player_jump_availability_flag:
    ;beacuse being grounded is calculated by gravity and it resets every frame and gravity is being applied every other frame
    ;we set the jump flage when it notices we are grounded and then remove it on jump
    lda current_frame_controller
    and #BUTTON_B_MASK
    bne @set_flag_off ;

    lda player_wall_contact
    bne @set_flag

    lda player + PLAYER_FLAGS
    and #%00000010
    beq @done ;if we are not on the ground we dont need to set the jump flag

    @set_flag:
        lda physics_flags
        ora #%00001000
        sta physics_flags
        
        rts

    @set_flag_off:
        lda physics_flags
        and #%11110111
        sta physics_flags
    @done:
        rts

set_player_starting_walk_frames:
    lda player +PLAYER_VELOCITY_X
    bne @done ;if we are not moving we dont need to set the starting walk

    lda #$01
    sta walk_elapsed_frames

    @done:
        rts

calculate_starting_walk_frames:
    lda walk_elapsed_frames
    beq @done ;if we are not walking we dont need to calculate the starting walk frames

    inc walk_elapsed_frames
    
    lda walk_elapsed_frames
    cmp #MAX_STARTING_WALK_FRAMES
    bcc @done ;if we are still in the starting walk frames we dont need to reset it

    lda #$00
    sta walk_elapsed_frames

    @done:
        rts
update_wall_memory:
    lda player_wall_contact
    beq @no_wall

    sta last_wall_side

    lda #WALL_MEMORY_DURATION
    sta wall_memory_frames
    rts

    @no_wall:
        lda wall_memory_frames
        beq @done

        dec wall_memory_frames
    @done:
        rts
update_grounded_flags:
    ;beacuse the grounded flag from player is not true in all frames so
    ;i check if it is false for two frams back to back then it means we are falling 
    ;if we are falling we cannot jump then
    ;i use the two last bits and add a value to the flags so it is used as a counter
    lda physics_flags
    and #%10000000
    bne @switch_jump_availability_flag_off

    lda player + PLAYER_FLAGS
    and #%00000010
    beq @not_grounded

    lda physics_flags
    and #%00111111
    sta physics_flags
    rts

    @not_grounded:
        lda physics_flags
        clc
        adc #%01000000
        sta physics_flags
        rts

    @switch_jump_availability_flag_off:
        lda physics_flags
        and #%00110111
        sta physics_flags
        rts

jump_elapsed_frames_increment:
    lda physics_flags
    and #%00000100
    beq @done 

    lda jump_elapsed_frames
    beq @done ;

    lda jump_elapsed_frames
    cmp #MAX_JUMP_ACC_FRAME
    beq @stop_acc

    inc jump_elapsed_frames

    rts

    @stop_acc:
        lda #0
        sta jump_elapsed_frames
    @done:
        rts
