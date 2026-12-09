;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;               LEVELS               ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

change_level:
    lda player + PLAYER_HIGH_X ; if 0, then in nametable 1, if 1, then in nametable 2, if #$FF, then the value went past 0, and it wraped around past 0, basically -1 nametable
    bmi @skip_go_to_next_level ; if the player went below 0 and it wraped around, the high_byte will be #$FF, the highest byte will be 1, bmi will branch
    beq @skip                           ; the high byte becomes $FF because, to do value - 1, you have to value #$FF, because FF = 255; 100 + 255 = 99
        lda player + PLAYER_LOW_X
        cmp #239 ; 255 - 16
        bcc @skip
            lda #0
            sta game_info + SPAWN_POSITION_HIGH_X 
            lda current_level
            bne:+
                inc current_level
                jsr construct_level_1
                jmp @skip
            :
            lda current_level
            cmp #1
            bne :+
                inc current_level
                jsr construct_level_2
                jmp @skip
            :
            lda current_level
            cmp #2
            bne :+
                inc current_level
                jsr construct_level_3
                jmp @skip
            :
            jmp @skip
    @skip_go_to_next_level:
    lda #1
    sta game_info + SPAWN_POSITION_HIGH_X 
    lda current_level
    cmp #1
    bne:+
        dec current_level
        jsr construct_level_0_return
        jmp @skip
    :
    cmp #2
    bne:+
        dec current_level
        jsr construct_level_1_return
        jmp @skip
    :
    cmp #3
    bne:+
        dec current_level
        jsr construct_level_2_return
        jmp @skip
    :
    @skip:
        rts 

construct_level_1:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #0
    sta scroll + SCROLL_X_COPY
    sta player + PLAYER_HIGH_X
    lda #LVL_1_SPAWN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_1_SPAWN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts 

construct_level_2:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #0
    sta scroll + SCROLL_X_COPY
    sta player + PLAYER_HIGH_X
    lda #LVL_2_SPAWN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_2_SPAWN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts 

construct_level_3:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #0
    sta scroll + SCROLL_X_COPY
    sta player + PLAYER_HIGH_X
    lda #LVL_3_SPAWN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_3_SPAWN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts 

construct_level_0_return:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #255
    sta scroll + SCROLL_X_COPY
    lda #1
    sta player + PLAYER_HIGH_X
    lda #LVL_0_RETURN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_0_RETURN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts 



construct_level_1_return:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #255
    sta scroll + SCROLL_X_COPY
    lda #1
    sta player + PLAYER_HIGH_X
    lda #LVL_1_RETURN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_1_RETURN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts 


construct_level_2_return:
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #255
    sta scroll + SCROLL_X_COPY
    lda #1
    sta player + PLAYER_HIGH_X
    lda #LVL_2_RETURN_POS_X
    sta game_info + SPAWN_POSITION_X
    sta player + PLAYER_LOW_X
    lda #LVL_2_RETURN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    sta player + PLAYER_Y
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    rts  