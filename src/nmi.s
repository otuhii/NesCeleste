nmi:
    pha 
    txa 
    pha 
    tya 
    pha 

    lda #$01
    sta new_frame_starts

    lda #OAM_PAGE
    sta $4014

    lda score_dirty ; Check if score_dirty is equal to 0 to see if it needs to be redrawn
    beq @skip_score
    lda #0
    sta score_dirty ; reset dirty
@skip_score:
    jsr write_scroll
    
    lda ppuctrl_copy
    sta PPUCTRL

    pla 
    tay 
    pla 
    tax 
    pla 

    rti