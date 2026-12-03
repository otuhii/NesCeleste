pause_menu_update:
    lda current_frame_controller ; loads all of the current controller inputs
    sta pause_menu_temp_controller ; stores the first copy
    tax ; stores another copy in x
    and #%00100000 ; check if select is pressed
    beq @io_already_checked_statement ; if it was alredy pressed, it goes to already_pressed to change state
        lda pause_menu + ALREADY_PRESSED_SELECT  ; loads the already checked controller
        and #$01
        bne @io_already_checked_statement ; if it already checked if the select is pressed, skip, so that the pause menu does not flicker on and of every frame
            lda pause_menu + PAUSE_MENU_IO 
            eor #%00000001 ; if bit 0 of pause_menu_io = 1, it becomes 0, and if = 0, becomes 1. Turns the pause menu on or off
            sta pause_menu + PAUSE_MENU_IO   ; turns already checked controller into true
            lda #01
            sta pause_menu + ALREADY_PRESSED_SELECT 
    @io_already_checked_statement:
        txa ; brings copy from x to a
        and #%00100000 ; checks if the select button is still being pressed
        bne @end ; if yes goes to end, if no, resets the already checked controller latch/boolian to 0 so that it can detect input again
            lda #0 
            sta pause_menu + ALREADY_PRESSED_SELECT ; resets the already_checked_state to 0 so that it can check again
    @end:
    lda pause_menu_temp_controller ; loads the copy
    sta current_frame_controller  ; stores copy into the main current_frame_controller
        rts 


main_pause_menu:
    lda current_frame_controller ; gets current controller input data
    sta pause_menu_temp_controller ; copies the current frame controller 
    tax ; loads copy of a to x
    and #%00001100 ; checks if the controller is either pressing up or down, else goes to end
    beq @is_released
        lda pause_menu + ALREADY_PRESSED 
        and #$01 ; checkS if the up or down buttons were already pressed
        bne @end ; if no go up or down in the main menu
            lda pause_menu + RETURN_TO_TITLE_IO 
            eor #%00000001 
            sta pause_menu + RETURN_TO_TITLE_IO 
            lda #$01
            sta pause_menu + ALREADY_PRESSED ; update latch so that it says true
    @is_released: ; checks if the up or down buttons are released
    txa ; loads copy of x to a
    and #%00001100
    bne @end ; if yes, latch = 0, if no, skip to end
        lda #0
        sta pause_menu + ALREADY_PRESSED 
    @end:
        lda pause_menu_temp_controller 
        sta current_frame_controller 
rts 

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
    ldx #OAM_PAUSE_MENU_START ; loads the x offset from oam buffer ram start where things can be draw that is still open
    
    lda #< resume_str ; loads the low byte of resume_str
    sta text_ptr ; stores the low byte of resume str to the text ptr
    lda #> resume_str ; loads the high byte of resume_str
    sta text_ptr + 1 ; loads the high byte of resume_str to the location of text_ptr + 1
    lda #RETURN_TEXT_X_POS ; loads predetermined x pos
    sta text_x ; stores it in text_x
    lda pause_menu + RETURN_TO_TITLE_IO ; loads to check if the option to return to tile was selected
    and #01
    beq:+
        lda #NOT_SELECTED_OPTION_ATTRIBUTE 
        jmp @skip_selected_color
    :
    lda #SELECTED_OPTION_ATTRIBUTE ; takes color
    @skip_selected_color:
    sta text_attribute ; store it in text_attribute
    lda #RETURN_TEXT_Y_POS ; loads predetermined y pos
    jsr @set_text_y_pos ; checks if text_y should be offscreen and if it should, stores offscreen_Y_pos in text_y
    jsr draw_text ; draws the text

    lda #< title_str ; loads the low byte of title_str
    sta text_ptr ; stores the low byte in text_ptr
    lda #> title_str ; loads the high byte of title_str
    sta text_ptr + 1 ; stores it in text_ptr + 1
    lda #TITLE_TEXT_X_POS ; takes predetermined x pos
    sta text_x ; stores it
    lda pause_menu + RETURN_TO_TITLE_IO ; loads to check if the option to return to tile was selected
    and #01
    beq:+
        lda #SELECTED_OPTION_ATTRIBUTE 
        jmp @skip_selected_color2
    :
    lda #NOT_SELECTED_OPTION_ATTRIBUTE ; takes color
    @skip_selected_color2:
    sta text_attribute ; predetermined
    lda #TITLE_TEXT_Y_POS ; loads predetermined y pos
    jsr @set_text_y_pos ; checks if text_y should be offscreen and if it should, stores offscreen_Y_pos in text_y
    jsr draw_text ; draws the text

    @set_text_y_pos:
    sta text_y 
    lda pause_menu + PAUSE_MENU_IO 
    and #01
    bne @done
        lda #OFFSCREEN_Y_POS ; loads y pos that puts the sprites off screen
        sta text_y ; stores it in text_y

    @done:
        rts 
    
check_if_same_scanline: ; not used yet
    lda PLAYER_Y
        cmp RETURN_TEXT_Y_POS
        bpl :+
            lda PLAYER_Y
            cmp TITLE_TEXT_Y_POS
            bmi @skip_next_part
                lda#$01
                sta same_scan_line 
            
        :
        lda#0
        sta same_scan_line 
        @skip_next_part:    
    rts 
        