;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;               LEVELS               ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

change_level:
    lda player + PLAYER_HIGH_X
    beq @skip_go_to_next_level
        lda player + PLAYER_LOW_X
        cmp #250
        bne @skip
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
            jmp @skip
    @skip_go_to_next_level:
    lda player + PLAYER_LOW_X
    bne @skip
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