pause_menu_update:
    lda previous_frame_controller ; load last frame controller state
    cmp current_frame_controller ; check with this frame controller state
    beq @end ; if they are the same = no new inputs = skip to end
        lda pause_menu + PAUSE_MENU_IO  ; loads the pause menu state
        bne @menu_on ; if menu is on, branch
            lda current_frame_controller ; loads all of the current controller inputs
            and #BUTTON_SELECT_MASK ; check if select is pressed
            beq @end ; if select is not pressed, skip to end
                lda #1 
                sta pause_menu + PAUSE_MENU_IO   ; turns on the menu
        @menu_on:
        lda current_frame_controller ; load the current controller
        and #BUTTON_A_MASK ; check if A is pressed
        beq @end ; if a is not pressed, goes to end
            lda #0
            sta pause_menu + PAUSE_MENU_IO ; turn off the menu
            lda previous_frame_controller ; load the previous frame controller
            eor #BUTTON_A_MASK 
            sta previous_frame_controller ; store the previous frame controller but with a being pressed(fixes jumping immediatly after pressing resume bug)
    @end:
        rts 

main_pause_menu:
    jsr draw_player ; draw the player while in pause menu(so that if needed the player can flicker)
    lda current_frame_controller ; gets current controller input data
    tax ; loads copy of a to x
    and #%00001100 ; checks if the controller is either pressing up or down, else goes to end
    beq @is_released ; if neither button is pressed, branch to is released
        lda pause_menu + ALREADY_PRESSED ; load a flag to check if the button is already pressed
        bne @end ; if yes, skip to end
            lda pause_menu + RETURN_TO_TITLE_IO 
            eor #%00000001 ; if the return to title was selected, becomes unselected and the other way around, works because menu only has 2 options
            sta pause_menu + RETURN_TO_TITLE_IO 
            lda #$01
            sta pause_menu + ALREADY_PRESSED ; update flag so that the already pressed is true
            jmp @is_released ; for clarity
    @is_released: ; checks if the up or down buttons are released
    txa ; loads copy of x to a
    and #%00001100
    bne @end ; if yes, flag = 0, if no, skip to end
        lda #0
        sta pause_menu + ALREADY_PRESSED ; load 0 into already pressed
    @end:
rts 

;.charmap makes it so that whenever is reads a text and sees a certain letter, it will output a certain byte, like seeing I will output $91
.charmap 'I', $91 ; the tile id of I = $91 in the pattern table tile id
.charmap 'S', $94 ; same for the rest of the letters
.charmap 'T', $90
.charmap 'R', $95
.charmap 'E', $93
.charmap 'L', $92
.charmap 'M', $97
.charmap 'U', $96

resume_str: 
    .byte "RESUME", 0
title_str:
    .byte "TITLE", 0 ; when detect 0 terminate basically 0 terminator    
    


draw_text:
    ldy #0 ; y = which letter of the word/ which letter
    @next_letter_loop:
        lda (text_ptr), y ; get tile id
        beq @done ; if the tile id = 0, then end of word reached
        pha ; push a on to stack to save it for later

        lda text_y ; load the y position of the sprite
        sta OAM_BUFFER_RAM, x ; store it in the oam position $0200 + x
        inx ; inc x by 1

        pla ; pull the tile id from stack
        sta OAM_BUFFER_RAM, x ; store it in oam
        inx ; inc x by 1

        lda text_attribute  ; load the attributes of the text, will be used for color
        sta OAM_BUFFER_RAM, x ; store the attribute in the oam
        inx ; inc x by 1

        lda text_x ; load the x position of the sprite
        sta OAM_BUFFER_RAM, x ; store it within the oam
        inx ; inc x by 1

        lda text_x ; load the x position
        clc 
        adc #8 ; add 8 to x position, because it needs to move 1 tile to the right, and 1 tile is 8 pixels
        sta text_x ; store the new x position withing text_x
        iny ; inc y by 1, making it go to the next tile
        jmp @next_letter_loop ;restart the loop
    @done:
        rts 

draw_pause_menu:
    inc flicker ; every frame increase the flicker by 1, so that the last bit, bit 0 is always either 0 or 1, we dont care about other bits
    ldx #OAM_PAUSE_MENU_START ; loads the x offset from oam buffer ram start where things can be draw that is still open
    
    lda #< resume_str ; loads the low byte of resume_str
    sta text_ptr ; stores the low byte of resume str to the text ptr
    lda #> resume_str ; loads the high byte of resume_str
    sta text_ptr + 1 ; loads the high byte of resume_str to the location of text_ptr + 1
    lda #RESUME_TEXT_X_POS ; loads predetermined x pos
    sta text_x ; stores it in text_x
    lda pause_menu + RETURN_TO_TITLE_IO ; loads to check if the option to return to tile was selected
    beq:+
        lda #NOT_SELECTED_OPTION_ATTRIBUTE ; takes premade attribute for the non selected text option
        jmp @skip_selected_color
    :
    lda #SELECTED_OPTION_ATTRIBUTE ; takes premade attribute for the selected text option
    @skip_selected_color:
    sta text_attribute ; store it in text_attribute
    lda #RESUME_TEXT_Y_POS ; loads predetermined y pos
    jsr @set_text_y_pos ; checks if text_y should be offscreen and if it should, stores offscreen_Y_pos in text_y
    jsr draw_text ; draws the text

    lda #< title_str ; loads the low byte of title_str
    sta text_ptr ; stores the low byte in text_ptr
    lda #> title_str ; loads the high byte of title_str
    sta text_ptr + 1 ; stores it in text_ptr + 1
    lda #TITLE_TEXT_X_POS ; takes predetermined x pos
    sta text_x ; stores it
    lda pause_menu + RETURN_TO_TITLE_IO ; loads to check if the option to return to tile was selected
    beq:+
        lda #SELECTED_OPTION_ATTRIBUTE ; takes premade attribute for the selected text option
        jmp @skip_selected_color2 
    :
    lda #NOT_SELECTED_OPTION_ATTRIBUTE ; takes premade attribute for the non selected text option
    @skip_selected_color2:
    sta text_attribute ; loads whatever attribute is in a
    lda #TITLE_TEXT_Y_POS ; loads predetermined y pos
    jsr @set_text_y_pos ; checks if text_y should be offscreen and if it should, stores offscreen_Y_pos in text_y
    jsr draw_text ; draws the text

    @set_text_y_pos:
    sta text_y ; stores whichever predetermined y pos was loaded into a before jsr set_text_y_pos 
    lda same_scanline ; loads latch to check if player and text on the same scanline
    beq @skip_scanline ; if Z = 1 then not on same scanline
        lda flicker ; load flicker latch, its just a basic latch where when its #1, the text flickers, and when #0 madeline flickers
        and #1
        beq @skip_scanline ; if Z = 1 or flicker = #0 then it skips the hide, because the player is hidden, else it hides the text
            jmp @hide ; goes to hide
    @skip_scanline:
    lda pause_menu + PAUSE_MENU_IO ; checks if pause menu is on or off
    bne @done ; if its on, go to rts
        jmp @hide ; else hide the text
    @hide:
        lda #OFFSCREEN_Y_POS ; loads y pos that puts the sprites off screen
        sta text_y ; stores it in text_y
    @done:
        rts 

reset_loop_from_pause:
    lda pause_menu + PAUSE_MENU_IO 
    bne @skip
        lda pause_menu + RETURN_TO_TITLE_IO ;checks if return to title selected
        beq:+ ; if selected
            lda #0
            sta $4015 ; load 2 to apu register to cut the sound, otherwise high pitch when reset
            jmp reset ; reset the game
        :
    @skip: ; if the menu not open or the return to title option not selected
    rts 