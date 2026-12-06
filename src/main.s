.include "constants.s"

.segment "HEADER";mesen helper, specifying memory layout and some other stuff

    ; iNES header
    .byte "NES", $1A

    .byte 2          ; 2 × 16 KB PRG = 32 KB
    .byte 1          ; 1 × 8 KB CHR = 8 KB

    .byte $01        ; mapper 0, horizontal mirroring
    .byte $00

    ; remaining bytes of 16-byte header
    .byte $00, $00, $00, $00
    .byte $00, $00, $00, $00



.segment "ZEROPAGE"
.include "zero_page.s"


.segment "VECTORS"

    .addr nmi
    
    .addr reset

    .addr irq

.include "audio_data/famistudio_ca65.s"
.include "audio_data/sfx.s"

.segment "CODE"

.include "snow_particles.s"
.include "player.s"
.include "physics.s"
.include "input_handling.s"
.include "scrolling.s"
.include "pause_menu.s"
.include "startup.s"

main_loop:
    jsr change_level
    jsr wait_for_frame ; uppdating everything once per frame
    jsr famistudio_update

    lda #SHOW_SNOW ; if this macro is not set, we are not initializing and later drawing the snow
    beq :+
        jsr update_snow
        jsr draw_snow
    : 

    lda player + PLAYER_FLAGS
    and #%00000100
    bne @dead

    @alive:
        jsr read_controller

        jsr pause_menu_update
        
        jsr is_on_same_scanline

        jsr draw_pause_menu ; draws the text for the menu

        jsr draw_player ; draws player

        lda pause_menu + PAUSE_MENU_IO ; loads current check value
        and #$01 ; checks if the pause button pressed
        beq :+ ; if not pressed continue
            jsr main_pause_menu ; if pressed go into pause menu
            jmp @skip ; skip the rest and restart the frame
        :

        
        jsr update_player

        jsr update_physics

        lda player + PLAYER_FLAGS
        and #%00000100
        bne @dead

        jsr update_scroll

        jsr reset_loop_from_pause
        jmp @skip
    @dead:
        jsr update_player_dead


    @skip:
        jmp main_loop


irq:
    rti ;nothing to do


change_level:
    lda player + PLAYER_HIGH_X
    beq @skip
        lda player + PLAYER_LOW_X
        cmp #250
        bne @skip
            lda current_level
            tax 
            bne:+
                jsr construct_level_1
            :
    @skip:
    rts 

.include "nmi.s"
.include "sync.s"

.include "rom_data.s"
.include "audio_data/song.s"



.segment "CHARS"
.incbin "visual_data/celeste.chr"
