update_player_state:
    ;simple either staying or walking, no jump crouch and other physics shit
    lda player + PLAYER_CURRENT_STATE
    sta player + PLAYER_PREVIOUS_STATE


    lda player_wall_contact
    bne @crouching

    lda player + PLAYER_VELOCITY_Y
    bmi @jumping ; load 7 most signifiicat bit to negative register, 
                 ;so basically suitable for two's complement neg value check
    bne @falling

    lda player + PLAYER_VELOCITY_X
    bne @running

    @idle:
        lda #STATE_IDLE
        jmp @store
    @jumping:
        lda #STATE_JUMPING
        jmp @store
    @falling:
        lda #STATE_FALLING
        jmp @store
    @crouching:
        lda #STATE_CROUCHING
        jmp @store
    @running:
        lda #STATE_RUNNING
    @store:
        sta player + PLAYER_CURRENT_STATE
        rts



update_player_state_info:
    lda player + PLAYER_CURRENT_STATE
    cmp player + PLAYER_PREVIOUS_STATE
    beq @done


    ; State changed, restart the animation
    lda #$00
    sta player + PLAYER_FRAME
    sta player + PLAYER_ANIM_TIMER
    sta player + PLAYER_ANIM_DURATION
    sta player + PLAYER_MAX_FRAME_COUNT

    lda player + PLAYER_CURRENT_STATE

    cmp #STATE_RUNNING
    beq @running
    cmp #STATE_DASHING
    beq @dashing
    cmp #STATE_CROUCHING
    beq @crouching

    @staying:
        lda idle_frame_count
        sta player + PLAYER_MAX_FRAME_COUNT
        lda idle_frame_duration
        sta player + PLAYER_ANIM_DURATION
        rts
    @running:
        lda run_frame_count
        sta player + PLAYER_MAX_FRAME_COUNT
        lda run_frame_duration
        sta player + PLAYER_ANIM_DURATION
        rts
    @dashing:
        ;;some pallete update and stuff        
        rts
    @crouching:
        lda crouch_frame_count
        sta player + PLAYER_MAX_FRAME_COUNT
        lda crouch_frame_duration
        sta player + PLAYER_ANIM_DURATION
        rts
    @done:
        rts