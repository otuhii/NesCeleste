select_player_animation:
    ;storing address for player animation into zero page
    ;so later we can access those with post-indexed indirect (Zero-Page),
    ;y where y is the offset to the current frame * 4 so we can sample data from rom easily and create animations
    ;we have to load in this sequence low and then high byte because this type of indixing expects that
    lda player + PLAYER_CURRENT_STATE

    cmp #STATE_RUNNING
    beq @running
    cmp #STATE_DASHING
    beq @dashing
    cmp #STATE_JUMPING
    beq @jumping
    cmp #STATE_CROUCHING
    beq @crouching
    cmp #STATE_FALLING
    beq @falling

    @staying:
        lda #<idle_frames ; loading low byte of the address
        sta selected_animation
        lda #>idle_frames ;loading high byte of the address
        sta selected_animation+1

        lda #<idle_hair_offsets
        sta selected_hair_offsets
        lda #>idle_hair_offsets
        sta selected_hair_offsets+1

        rts
    @running:
        lda #<run_frames
        sta selected_animation
        lda #>run_frames
        sta selected_animation+1

        ;hair position offsets
        lda #<run_hair_offsets
        sta selected_hair_offsets
        lda #>run_hair_offsets
        sta selected_hair_offsets+1

        rts
    @dashing:
        lda #<dash_frames
        sta selected_animation
        lda #>dash_frames
        sta selected_animation+1

        ;defining some default 0 0 so states that should not have any 
        ;offset does not use some garbage ones from previous states
        lda #<default_hair_offsets
        sta selected_hair_offsets
        lda #>default_hair_offsets
        sta selected_hair_offsets+1

        rts
    @jumping:
        lda #<jump_frames
        sta selected_animation
        lda #>jump_frames   
        sta selected_animation+1

        ;defining some default 0 0 so states that should not have any 
        ;offset does not use some garbage ones from previous states
        lda #<default_hair_offsets
        sta selected_hair_offsets
        lda #>default_hair_offsets
        sta selected_hair_offsets+1

        rts
    @crouching:
        lda #<crouch_frames
        sta selected_animation
        lda #>crouch_frames
        sta selected_animation+1

        lda #<crouch_hair_offsets
        sta selected_hair_offsets
        lda #>crouch_hair_offsets
        sta selected_hair_offsets+1
        rts
    @falling:
        lda #<fall_frames
        sta selected_animation
        lda #>fall_frames
        sta selected_animation+1

        ;defining some default 0 0 so states that should not have any 
        ;offset does not use some garbage ones from previous states
        lda #<default_hair_offsets
        sta selected_hair_offsets
        lda #>default_hair_offsets
        sta selected_hair_offsets+1
        
        rts



select_player_hair_animation:
    lda player + PLAYER_CURRENT_STATE

    cmp #STATE_DASHING
    beq @dashing

    cmp #STATE_FALLING
    beq @falling

    cmp #STATE_RUNNING
    beq @running

    @idle: 
        lda #<idle_hair_frames
        sta selected_hair_animation
        lda #>idle_hair_frames
        sta selected_hair_animation+1
        rts
    @running:
    @dashing: ;not handled now
        lda #<dash_hair_frames
        sta selected_hair_animation
        lda #>dash_hair_frames
        sta selected_hair_animation+1
        rts

    @falling: ;not handled now
        lda #<fall_hair_frames
        sta selected_hair_animation
        lda #>fall_hair_frames
        sta selected_hair_animation+1
        rts



advance_player_animation:
    lda player + PLAYER_CURRENT_STATE

    cmp #STATE_IDLE
    beq @advance_frame
    cmp #STATE_RUNNING
    beq @advance_frame
    cmp #STATE_CROUCHING
    bne @done

    ;we are here from crouching part thhus crouching state
    lda player + PLAYER_VELOCITY_Y ;if we are not moving, do not advance
    bpl @done
    beq @done

    @advance_frame:
        inc player + PLAYER_ANIM_TIMER

        lda player + PLAYER_ANIM_TIMER
        cmp player + PLAYER_ANIM_DURATION
        bcc @done ; carry clear only when timer < duration and carry set when timer >= duration

        lda #$00
        sta player + PLAYER_ANIM_TIMER

        inc player + PLAYER_FRAME
        lda player + PLAYER_FRAME
        cmp player + PLAYER_MAX_FRAME_COUNT
        bcc @done
        ;if our frame is the last one we are resetting it to 0
        lda #$00
        sta player + PLAYER_FRAME

    @done:
        rts


update_player_facing:
    lda player + PLAYER_VELOCITY_X
    beq @done
    bmi @left

    @right:
        lda player + PLAYER_FLAGS
        and #%11111110
        sta player + PLAYER_FLAGS
        rts

    @left:
        lda player + PLAYER_FLAGS
        ora #%00000001
        sta player + PLAYER_FLAGS
    @done:
        rts 


;just sync the actual player position from player address zero page into oam
update_player_oam_positions:
    ;left column
    sec
    lda player + PLAYER_LOW_X
    sbc scroll + SCROLL_X_COPY
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 3
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 11 ;next tile that has the same x has to be 2 tiles away
                                            ;tl tr bl br, tl x == bl x thus it is 3 + 8 = 11 offset 
                                            ;and so on so on
    ;right column
    clc
    adc #$8
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 7
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 15

    ;top row
    lda player + PLAYER_Y
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 0
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 4

    ;bottom row
    clc
    adc #8
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 8
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 12

    rts



update_player_oam_attributes:
    lda player + PLAYER_FLAGS
    and #%00000001
    beq @right

    @left:
        lda #%01000000 ; player body evert time uses the palette 00 and 
                        ;then we just update flipping based on the facign direction
        jmp @store
    @right:
        lda #%00000000

    @store:
        ;body attributes
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+2
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+6
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+14
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+10

        pha ;storing because we need to apply the same flipping for hair as for body
            ;would not really i think if palette is not zero because we wouldn't able to simply ora the body attribute

        lda physics_flags ; i can probably move it out to set up some global variable 
                                ;with this index for the pallete but not for now
        and #%00000010 ;just checking if dash is ready or not
        beq @blue

        @normal:
            pla
            ora #%00000001 ; storing index 1 for pallete for hair tiles
            jmp :+
        @blue:
            pla
            ora #%00000010 ;storing index 2 for pallete for hair tiles
        :

        ;hair attributes
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+18
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+22
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+26
        sta OAM_BUFFER_RAM+OAM_PLAYER_POS+30

        rts



update_player_oam_tiles:
; indices for facing right are these
; [0] [1]
; [2] [3]
; and indices for facing left are these
; [1] [0]
; [3] [2]
; with horizontal flipping in attributes
; attribute flipping happens in update_player_oam_attributes
; and here we swap tiles
    lda player + PLAYER_FRAME
                    ;as one frame is 4 bytes of info, our offset per one anim frame 
                    ;should be frame counter * 4
    asl             ; A *= 2
    asl             ; A *= 2 
    tay             ; X = frame * 4 

    lda player + PLAYER_FLAGS
    and #%00000001 ; because last bit of flags is responsible for flipping
    bne @facing_left


    @facing_right:
        lda (selected_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 1; Top-left tile index

        iny
        lda (selected_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 5; Top-right tile index

        iny
        lda (selected_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 9; Bottom-left tile index

        iny
        lda (selected_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 13; Bottom-right tile index

        rts

    @facing_left:
        ; Start from tile 1 instead of tile 0
        iny 
        lda (selected_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 1

        dey
        lda (selected_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 5

        iny 
        iny
        iny
        lda (selected_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 9

        dey
        lda (selected_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 13

        rts



update_hair_oam_tiles:
;same as for regular player tiles but without
; animation frame processing as no animation for hair
    ldy #$00

    lda player + PLAYER_FLAGS
    and #%00000001
    bne @left

    @right:
        lda (selected_hair_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 17

        iny 
        lda (selected_hair_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 21

        iny
        lda (selected_hair_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 25

        iny 
        lda (selected_hair_animation), y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 29

        rts
    @left:
        iny
        lda (selected_hair_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 17

        dey
        lda (selected_hair_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 21

        iny 
        iny
        iny
        lda (selected_hair_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 25

        dey
        lda (selected_hair_animation),y
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 29

        rts



update_player_hair_oam_positions:
    lda player + PLAYER_FRAME ; same as i choose offsets for sprite animation but here offset is 2
    asl                       ; so we just multiply by 2
    tay
    
    ;hair x with inverse offset if facing left
    lda (selected_hair_offsets), y
    tax ;preserving sampled value in x register to use a register to check flags

    lda player + PLAYER_FLAGS
    and #%00000001
    beq @right


    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;inverse x offset via two's complement
    txa ;restoring the offset value

    eor #$FF ;inversing all the bits
    clc
    adc #1 ;adding one

    jmp @apply

    @right:
        txa ;restoring the offset value

    @apply:
        clc
        adc player + PLAYER_LOW_X
        sec
        sbc scroll + SCROLL_X_COPY

        ;left column
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 19
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 27

        ;right column
        clc
        adc #$8

        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 23
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 31


    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


    ;top row

    iny
    lda (selected_hair_offsets), y
    clc
    adc player + PLAYER_Y

    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 16
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 20

    ;bottom row
    clc
    adc #8

    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 24
    sta OAM_BUFFER_RAM + OAM_PLAYER_POS + 28

    rts




hide_player_oam:
    ldy #$0
    @loop:
        lda #$ff
        sta OAM_BUFFER_RAM + OAM_PLAYER_POS, y

        tya
        clc
        adc #4
        tay

        cpy #32
        bne @loop
    
    rts
