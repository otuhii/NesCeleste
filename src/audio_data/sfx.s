game_sfx:
	.word @ntsc
	.word @ntsc
@ntsc:
	.word @sfx_ntsc_jump        ; 0 - jump

@sfx_ntsc_jump:
	.byte $8a,$0b,$89,$3f,$01,$89,$35,$00


jump_sfx:
	lda #0 ; loads correct sfx index
	ldx #FAMISTUDIO_SFX_CH0 ; loads sfx to channel 0
	jmp famistudio_sfx_play ; plays the sfx