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

.include "screen_shake.s"
.include "pickups.s"
.include "snow_particles.s"
.include "player.s"
.include "physics.s"
.include "input_handling.s"
.include "score.s"
.include "scrolling.s"
.include "pause_menu.s"
.include "levels.s"
.include "startup.s"

main_loop:
    jsr wait_for_frame ; uppdating everything once per frame
    
    jsr change_level
    jsr famistudio_update
    jsr update_shake

    lda current_level
    cmp #1 ; checks if current level is level 1
    bne :+
        jsr hide_snow
        jmp @skip_snow_draw
    :
    lda current_level
    cmp #2 ; checks if current level is level 2
    bne :+
        jsr hide_snow
        jmp @skip_snow_draw
    :

    lda #SHOW_SNOW ; if the level is not 1 or 2, draw snow
    beq :+
        jsr update_snow
        jsr draw_snow
    : 
    
    @skip_snow_draw:

    jsr update_pickups
    jsr draw_pickups
    jsr draw_score_sprites

    lda player + PLAYER_FLAGS
    and #%00000100
    bne @dead

    @alive:
        jsr read_controller

        jsr pause_menu_update
        
        jsr is_on_same_scanline ; checks if player and the pause text are near or on the same scanline

        jsr draw_pause_menu

        lda pause_menu + PAUSE_MENU_IO ; loads current check value
        and #$01 ; checks if the pause button pressed
        beq :+ ; if not pressed continue
            jsr main_pause_menu ; if pressed go into pause menu
            jmp @skip ; skip the rest and restart the frame
        :
        
        jsr update_player

        jsr draw_player ;drawing and updating player before update_physics 
                        ;because physics can call player_dead and hides player oam
                        ;if draw_player is after, we just overdraw that hide_player_oam function and player is visible
                        ;on animation for player death which is not intended
                        ;can be fixed with restructure but we are running out of time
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


.include "nmi.s"
.include "sync.s"

.include "rom_data.s"
.include "audio_data/song.s"

.segment "CHARS"
.incbin "visual_data/celeste.chr"
