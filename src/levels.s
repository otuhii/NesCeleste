;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;               LEVELS               ;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

change_level:
    lda player + PLAYER_HIGH_X ; lda the high byte pf player x
    bmi @skip_go_to_next_level ; check if player_high_x = #$FF(nametable -1/ went past 0 and wraped around)
    beq @skip ;check if its 0(nametable 1), 1(nametable 2), if 0, skip         
        lda player + PLAYER_LOW_X ; loads low byte of player_X
        cmp #247 ; 255 - 8 so that the player doesnt wrap around the other side, since it is 2 tiles wide
        bcc @skip ; if carry clear, a < m, player_low_x < #247, hasnt gone past the spot to switch levels
            lda #0
            sta game_info + SPAWN_POSITION_HIGH_X ; stores 0 in spawn_pos_high byte, so that when entering next level, it shows nametable 1
            lda current_level
            bne:+ ; check if the current level is 0
                inc current_level ; increases the current level to 1
                jsr construct_level_1 ; loads level 1
                jmp @skip
            :
            cmp #1
            bne :+ ; check if the current level is 1
                inc current_level ; add 1 to current level
                jsr construct_level_2 ; load level 2
                jmp @skip
            :
            cmp #2
            bne :+ ; check if the current level is 2
                inc current_level ; add 1 to current level
                jsr construct_level_3 ; load level 3
                jmp @skip
            :
            cmp #3
            bne :+ ; check if the current level is 3
                inc current_level ; add 1 to current level
                lda #0
                sta $4015 ; turns off music
                jmp construct_endScreen ; load endScreen
            :
            jmp @skip
    @skip_go_to_next_level: ; if the code gets here, that means that the player went past 0, so it has to load the previous level
    lda #1
    sta game_info + SPAWN_POSITION_HIGH_X ; store 1 in the spawn_position_high byte, so that it draws the second nametable when it laods the level
    lda current_level 
    cmp #1
    bne:+ ; check if the current level is 1
        dec current_level ; subtract 1 from current level
        jsr construct_level_0_return ; load level 0 with new spawn position
        jmp @skip
    :
    cmp #2
    bne:+ ; check if the current level is 2
        dec current_level ; subtract 1 from current level
        jsr construct_level_1_return ; load level 1 with new spawn pos
        jmp @skip
    :
    cmp #3
    bne:+ ; check if the current level is 3
        dec current_level ;  subtract 1 from current level
        jsr construct_level_2_return ; load level 2 with new spawn pos
        jmp @skip
    :
    @skip:
        rts 
construct_level_1:
    lda #0
    sta PPUMASK ; turn off rendering for bacground and sprites (basically a forced vblank)(use forced vblank because actual vblank doesnt have enough cycles to load a new nametable)
    sta PPUCTRL ; turn off the nmi
    jsr load_rom_data ; loads level
    lda #0
    sta scroll + SCROLL_X_COPY ; stores 0 as camera_x pos
    sta player + PLAYER_HIGH_X ; stores 0 in the current player high_x byte
    lda #LVL_1_SPAWN_POS_X ; loads predetermined spawn pos x
    sta game_info + SPAWN_POSITION_X ; stores the pos
    sta player + PLAYER_LOW_X ; stores the pos
    lda #LVL_1_SPAWN_POS_Y ; load predetermined spawn y pos
    sta game_info + SPAWN_POSITION_Y ; stores the pos
    sta player + PLAYER_Y ; stores the pos
    lda #%00011110 ; bit 1(show background left 8 pixels), bit 2(show sprite left 8 pixels), bit 3(enable background rendering), bit 4(enable sprite rendering)
    sta PPUMASK ; store it in ppumask
    lda ppuctrl_copy ; load the ppuctrl copy
    sta PPUCTRL ; store it so that it basically does not change and enables nmi
    rts 

construct_level_2: ; same as level 1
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

construct_level_3: ; same as level 1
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

construct_endScreen: ; same as level 1
    lda #0
    sta PPUMASK ; rendering of
    sta PPUCTRL 
    jsr load_rom_data
    lda #0
    sta scroll + SCROLL_X_COPY
    lda #%00011110
    sta PPUMASK
    lda ppuctrl_copy
    sta PPUCTRL 
    jmp endScreen_restart

construct_level_0_return:
    lda #0
    sta PPUMASK ; rendering off
    sta PPUCTRL ;nmi off
    jsr load_rom_data
    lda #255
    sta scroll + SCROLL_X_COPY ; load 255 in the camera_x pos, the camera never actually enters the second nametable
    lda #1
    sta player + PLAYER_HIGH_X ; stores 1 in the current player_high_x byte, so that it draws the player in the second nametable
    lda #LVL_0_RETURN_POS_X
    sta game_info + SPAWN_POSITION_X ; stores predetermined x value
    sta player + PLAYER_LOW_X ; stores predetermined x value
    lda #LVL_0_RETURN_POS_Y 
    sta game_info + SPAWN_POSITION_Y ; stores predetermined y value
    sta player + PLAYER_Y ; stores predetermined y value
    lda #%00011110 ; turns on the first left pixles of background and sprites, and turns on both background and sprite rendering
    sta PPUMASK ; stores it in ppumask
    lda ppuctrl_copy
    sta PPUCTRL ;nmi on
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


endScreen_restart:
    jsr hide_player_oam ; hides the player
    jsr update_pickups ; update pickups checks every frame checks which level is loaded, and loads the pickups accordingly, if now pickups in level, nothing is drawn

    jsr title_snow_frame ; draws and updates the snow on the end screen

    jsr draw_pickups ; draws the pickups like strawberries or dash crystals, but in this case it actually does the opposite and cleans up the last screens pickups
    jsr draw_score_sprites ; draws the score, within the function there is a check to see if it is the end of the game, and if so, change the score position

    jsr read_controller ; read the controller, reads it here because when the game reaches the end screen, it keeps looping here
    lda current_frame_controller
    and #BUTTON_A_MASK ; check if A is pressed
    beq @done ; if A not pressed, loops around

    lda previous_frame_controller ; if A is pressed loads last frames A to check if it is also pressed
    and #BUTTON_A_MASK 
    bne @done ; if the A last frame was pressed as well, then it loops again, that is so that the player does not instantly go back to title screen
              ; if he was pressing A during transition between the last level and the end screen

    jmp reset ; if all conditions fullfilled, reset the game

    @done:
    jmp endScreen_restart ; loop this function again