title_snow_frame:
    lda #SHOW_SNOW
    beq @done

    jsr update_snow
    jsr draw_snow

    @wait_vblank: ; not correct but nmis are disabled during title screen sooo...
        bit $2002
        bpl @wait_vblank

    lda #OAM_PAGE
    sta $4014

@done:
    rts

load_palettes:
    bit $2002 ; reset latch
    lda #$3f  ; load high byte of #$3f00
    sta PPUADDR ; $2006 PPUADDR sets the Vram address for when $2007 will be used
    lda #$00  ; load low byte of #$3f00
    sta PPUADDR 
        
    ;loading palette data onto ppu
    ldx #$00
    @loop:
    lda palette_data, x
    sta PPUDATA ; data register for ppu writes
                ;every time we read/write from/into the ppu address that we specified
                ;this address gets increased by one byte so second write cycle we will write into 3f01
    inx ; x is an index, like i in for loop
    cpx #$20 ; 32 possible palettes
    bne @loop
    rts 

title_screen:
    jsr load_palettes

    bit $2002 ; reset latch
    lda #$20 ; load high byte of #$2000
    sta PPUADDR ; in $2006 you lode new Vram adress that you will write to using $2007
    lda #$00 ; load low byte of #$2000
    sta PPUADDR 

    lda #<title_screen_nametable_info ; < means low byte or lower 8 bits that will make up the nametable_ptr
    sta nametable_read_ptr ; pointer to tile data in ROM, 16 bits, or 2 bytes
    lda #>title_screen_nametable_info ; > means high byte the upper 8 bits or thje last byte that will make up the nametable_ptr
    sta nametable_read_ptr + 1 ; stores the next 8 bits into the address 1 after the nametable_read_ptr

    ldx #$04 ; how many times you have to wrap around y until you copy the whole nametable (1024/256 = 4)
    ldy #$00 ; current byte of part of the current nametable thats being copied
@name_table_loop:
    lda (nametable_read_ptr), y ; reads byte at pointer + y
    sta PPUDATA ; write the data into the vram
    iny ; increase the offset
    bne @name_table_loop ; if y = 255 and after the iny it wraps around becomes 0. Z = 1, zero flag gets triggered and bne does not branch
    inc nametable_read_ptr+1 ; adds 1 to high byte of pointer which makes the pointer move 256 bytes
    dex ; decreses the amount of times y has to wrap around until the nametable is finished being copied to vram
    bne @name_table_loop ; if the x reaches 0, z=1 bne does not branch


;;;;;;;;;;;;;;;;;;;
;;;     SNOW    ;;;
;;;;;;;;;;;;;;;;;;;
lda #SHOW_SNOW ; if this macro is not set, we are not initializing and later drawing the snow
beq :+
    jsr initialize_snow
    jsr draw_snow
:


bit $2002 ; reset latch
lda #$00 ; default pos 0
sta PPUSCROLL ; reset x pos to 0, do this because writing to $2006 and $2007 scrambles up ppu scroll pos
sta PPUSCROLL ; reset y pos to 0
lda #%00010000 ; make it so that the tiles are being selected from the second pattern table(bit 4 in ppuctrl)
                ;bit 3 - tiles for snow are selected from the nametable 0
sta PPUCTRL 
lda #%00011110 ; bit 3 of PPUMASK turns on background rendering, so that you can see the title screen, bit 1 makes it so that first 8 pixels from left are shown
                ; bit 4 - enable sprite rendering
                ; bit 2 - enable sprites in leftmost 8 pixels to be drawn
sta PPUMASK 
sta ppumask_copy
@wait_press:
    jsr title_snow_frame

    lda #1
    sta $4016
    lda #0
    sta $4016 ; this sequence basically tels the controller to latch all current buttons in the shift register

    lda $4016 ; loads the bits from shift register 1 by 1. start button A comes fourth, so we load from $4016 4 times
    lda $4016
    lda $4016
    lda $4016
    and #%00000001 ; check if the A is pressed
    beq @wait_press ; if A = 00000001, if A not pressed, controller returns #0, so the and fails, and Z=1 so it branches, when A pressed, %00000001 returns, with and Z = 0, so it doesnt branches

@wait_release: ; i don't understand why but for some reason it does not work, maybe just on my laptop, need to check on NES
    jsr title_snow_frame

    lda #1
    sta $4016
    lda #0
    sta $4016 ; forces the controller to latch all buttons to shift register
    lda $4016 
    lda $4016
    lda $4016
    lda $4016 ; takes the fourth button from shift register which is a which is what we need
    and #%00000001 ; checks if its being pressed
    bne @wait_release ; if is pressed, the loop and wait until it is not

lda #00
sta PPUMASK 
sta ppumask_copy

rts


load_rom_data:
    ;loading initial game info from rom to zero page ram game_info, why do that? idk
    lda #LVL_0_SPAWN_POS_X
    sta game_info + SPAWN_POSITION_X
    lda #LVL_0_SPAWN_POS_Y
    sta game_info + SPAWN_POSITION_Y
    jsr load_nametable
    rts 
load_nametable:
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;loading nametables and attibute tables onto ppu;;
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ;maybe rewrite because i am not sure if writing this way is the best way
    lda $2002 ; read resets write pair for $2005/$2006
    lda #$20 ;high byte of address
    sta PPUADDR 
    lda #$00 ;low byte of address
    sta PPUADDR 
    ldx #$00

    ;setting up zero page pointer to current write page
    lda current_level
    bne:+
        lda #<level_nametable_info_0
        sta nametable_read_ptr
        lda #>level_nametable_info_0
        sta nametable_read_ptr+1
    :
    lda current_level
    cmp #1
    bne:+
        lda #<level_nametable_info_1
        sta nametable_read_ptr
        lda #>level_nametable_info_1
        sta nametable_read_ptr+1
    :
    lda current_level
    cmp #2
    bne:+
        lda #<level_nametable_info_2
        sta nametable_read_ptr
        lda #>level_nametable_info_2
        sta nametable_read_ptr+1
    :
    lda current_level
    cmp #3
    bne:+
        lda #<level_nametable_info_3
        sta nametable_read_ptr
        lda #>level_nametable_info_3
        sta nametable_read_ptr+1
    :
    lda current_level
    cmp #4
    bne:+
        lda #<endScreen_nametable_info
        sta nametable_read_ptr
        lda #>endScreen_nametable_info
        sta nametable_read_ptr+1
    :
    ldy #$00
    ldx #$00
    @load_background_loop:
        lda (nametable_read_ptr), y
        sta PPUDATA 
    
        iny
        bne @load_background_loop

        inc nametable_read_ptr+1
        inx
        ldy #$00
        
        cpx #$8
        bne @load_background_loop

    @end:
         rts

reset:
    sei
    cld
    
    ldx #$40
    stx $4017 ; disbling sound irq
    ldx #$00
    stx $4010

    ldx #$ff
    txs ;;making sure stack pointer is defined
    
    ;clearing ppu registers, tells ppu 'to hide' everything
    ldx #$00
    stx $2000 ;disabling nmi
    stx $2001 ;disabling rendering

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      WAITING FOR VBLANK         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
:
    ;reading vblank flag into a register, if it is one it gets stored in 7 bit
                    ; accumulator which then is interpreted as negative value
                    ;so we are checking if there is no vblank thus bpl    
    bit $2002
    bpl :- 

;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;we need to wait for the PPU to finish warming up anyway for 30000 cycles or something, so we use some of that waiting time to do useful work 
;that is why we clear zero our memory between two first blanks
lda #$00
clear_memory: ;0000 - 07ff
    sta $0000, x
    sta $0100, x
    sta $0300, x
    sta $0400, x
    sta $0500, x
    sta $0600, x
    sta $0700, x
    
    ;zeroing with ff because when y is bigger\
    ; than 240 in dec it hides the sprite from the screen
    lda #$ff
    sta $0200, x
    lda #$00


    inx 
    cpx #$00
    bne clear_memory


;The first VBlank alone isn't a sufficient guarantee that the PPU is fully initialized
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      WAITING FOR VBLANK         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
:
    bit $2002
    bpl :- 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;      TITLE SCREEN STUFF         ;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

jsr title_screen ; do title screen stuff

; Initialize audio hardware
ldx #<music_data_ch1
ldy #>music_data_ch1
lda #1                         ; 1 = NTSC
jsr famistudio_init

; Initialize sfx
ldx #<game_sfx
ldy #>game_sfx
jsr famistudio_sfx_init

lda #0                         ; song index
jsr famistudio_music_play
; setting up sprite range
;4014 - highest byte of the oam ram address, which tells the ppu that
;starting from that address, copy next 256 bytes, which in this case is $0200 - $02ff
lda #OAM_PAGE
sta $4014


; setting up color pallete info
lda #$3f ;$3f00 - starting address of pallete ppu memory region
sta PPUADDR ;2006 - ppu read/write address - it requires two writes
lda #$00                                  ; order - most and then least
sta PPUADDR 

lda #0
sta current_level
jsr load_rom_data


lda #SHOW_SNOW ; if this macro is not set, we are not initializing and later drawing the snow
    beq :+
        jsr initialize_snow
        jsr draw_snow
    :

lda #0
sta PPUSCROLL ; stores x
sta PPUSCROLL ; stores y
sta scroll + SCROLL_X_COPY
sta scroll + SCROLL_Y_COPY

jsr score_to_digits

jsr initialize_player

jsr initialize_screen_shake

jsr initialize_pickups

lda #$00
sta new_frame_starts

; proceed with setting up some other values for ppu
cli

lda #%10010000
sta PPUCTRL 
sta ppuctrl_copy

lda #%00011110
sta PPUMASK 
sta ppumask_copy 
