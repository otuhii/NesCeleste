; helpes to address different fields in player - player part in zero page
;       index via player + PLAYER_LOW_X to get access to x position e.g
;memory offsets for zero page player
PLAYER_LOW_X            = 0 ; because of scrolling i need to store world player position(0-511)
PLAYER_HIGH_X           = 1    
PLAYER_Y                = 2
;bautiful two's complement - https://www.youtube.com/watch?v=mEsAsRjeqto
PLAYER_VELOCITY_X       = 3 ;signed integer - need to move later to fixed point numbers 
                                                ;that would be stored in two bytes i guess: one for frac and one for int 
PLAYER_VELOCITY_Y       = 4 ;signed integer
PLAYER_PREVIOUS_STATE   = 5
PLAYER_CURRENT_STATE    = 6
PLAYER_FRAME            = 7
PLAYER_MAX_FRAME_COUNT  = 8
PLAYER_ANIM_TIMER       = 9
PLAYER_ANIM_DURATION    = 10
PLAYER_FLAGS            = 11

;;player aabb values stored which define local offset from player position
PLAYER_AABB_MIN_X       = 12 
PLAYER_AABB_MIN_Y       = 13
PLAYER_AABB_MAX_X       = 14
PLAYER_AABB_MAX_Y       = 15
PLAYER_LOW_X_LAST_FRAME = 16
;0      0       0       0       0       0       0       0
;                                     dead   grounded   facing dir: 
;                                     flag     flag        1 - facing left 
;                                                          0 - facing right


STATE_IDLE      = 0
STATE_RUNNING   = 1
STATE_JUMPING   = 2
STATE_FALLING   = 3
STATE_DASHING   = 4
STATE_CROUCHING = 5




;;;;crouching
WALL_NONE = 0
WALL_RIGHT = 1
WALL_LEFT = 2

SPIKE_INSET = 2



PLAYER_AABB_LOCAL_OFFSET_X = 4
PLAYER_AABB_LOCAL_OFFSET_Y = 4
PLAYER_AABB_WIDTH = 8
PLAYER_AABB_HEIGHT = 12



;;; AABB parameter offsets for zero page collision_a and collision_b
; AABB structure offsets
AABB_MIN_X_LOW  = 0
AABB_MIN_X_HIGH = 1
AABB_MAX_X_LOW  = 2
AABB_MAX_X_HIGH = 3
AABB_MIN_Y      = 4
AABB_MAX_Y      = 5

AABB_SIZE = 6




;;;;SOME PHYSICS CONSTANTS
GRAVITY = 1
MAX_FALL_SPEED = 2
WALL_JUMP_LOCK_DUR = 8
WALL_MEMORY_DURATION = 30
JUMP_VELOCITY = 255
JUMP_ACCELARATION = 254
MAX_JUMP_ACC_FRAME = 4
MAX_STARTING_WALK_FRAMES = 10



;constant memory for player in oam
OAM_PLAYER_POS = 0

;game_info part in zero page
;           index via game_info + SPAWN_POSITION_X to get access to x spawn positoon e.g
SPAWN_POSITION_X = 0
SPAWN_POSITION_Y = 1
SPAWN_POSITION_HIGH_X = 2

;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;level 0;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;
LVL_0_SPAWN_POS_X = 20
LVL_0_SPAWN_POS_Y = 210
LVL_0_RETURN_POS_X = 230
LVL_0_RETURN_POS_Y = 194
;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;level 1;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;
LVL_1_SPAWN_POS_X = 5
LVL_1_SPAWN_POS_Y = 194
LVL_1_RETURN_POS_X = 230
LVL_1_RETURN_POS_Y = 125
;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;level 2;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;
LVL_2_SPAWN_POS_X = 5
LVL_2_SPAWN_POS_Y = 125
LVL_2_RETURN_POS_X = 230
LVL_2_RETURN_POS_Y = 20
;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;;;level 3;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;
LVL_3_SPAWN_POS_X = 5
LVL_3_SPAWN_POS_Y = 20


OAM_PAGE = $02
OAM_BUFFER_RAM = $0200

;PPU registers
PPUCTRL = $2000
PPUMASK = $2001
PPUSCROLL = $2005
PPUADDR = $2006
PPUDATA = $2007

;scrolling
SCROLL_X_COPY = 0
SCROLL_Y_COPY = 1
SCROLL_THRESHOLD = 128

;score
SCORE_X_POS = 2
SCORE_Y_POS = 2

OAM_SCORE_START =  OAM_SHARD_POSITION + SHARDS_MAX_VISIBLE * 16

;pause menu
PAUSE_MENU_IO = 0
RETURN_TO_TITLE_IO = 1
ALREADY_PRESSED_SELECT = 2
ALREADY_PRESSED = 3
ALREADY_PRESSED_A = 4

RESUME_TEXT_X_POS = 96
RESUME_TEXT_Y_POS = 100
TITLE_TEXT_X_POS = 96
TITLE_TEXT_Y_POS = 116
OFFSCREEN_Y_POS = 255
EXTRA_TEXT_BUFFER = 16
SELECTED_OPTION_ATTRIBUTE = %00000010
NOT_SELECTED_OPTION_ATTRIBUTE = %00000011 
OAM_PAUSE_MENU_START = OAM_SNOW_PARTICLES_START + SNOW_PARTICLE_COUNT * 4

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    PARTICLES         ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;     DEATH ORBS 
DEATH_ORB_COUNT = 8
DEATH_ORB_DURATION = 40

;8 player(general 4 + 4 hair) occupy 32 oam bytes
OAM_DEATH_ORB_START = OAM_PLAYER_POS + 32
DEATH_ORB_TILE = $60
DEATH_ORB_ANIMATION_FRAME_COUNT = $10
DEATH_ORB_FRAME_DURATION = 4
FRAME_COUNT_MOVE_TO_ORBIT = 8 ;how many frames we are allowing orbs to move to the orbit
                                ; > frame_count_move_to_orbit - start iterating over positions on the circle orbit


;;;   SNOW PARTICLES
SNOW_PARTICLE_COUNT = 10
SNOW_SMALL_PARTICLE_VELOCITY_X = 3
SNOW_BIG_PARTICLE_VELOCITY_X = 1
OAM_SNOW_PARTICLES_START = OAM_DEATH_ORB_START + DEATH_ORB_COUNT * 4
BIG_SNOW_TILE = $70
SMALL_SNOW_TILE = $71
SNOW_TYPE_SMALL = 0
SNOW_TYPE_BIG = 1
SHOW_SNOW = 1 ; if it is one we show snow on title and level


;;;;; will be storing environment map per nametable tile
; on collisions for environment we just check the index input of that tile to find out 
;                       if it is a solid or we die(spikes) or we just can continue moving
TILE_EMPTY       = 0
TILE_SOLID       = 1
TILE_SPIKE_UP    = 2
TILE_SPIKE_DOWN  = 3
TILE_SPIKE_LEFT  = 4
TILE_SPIKE_RIGHT = 5
TILE_UNUSED      = 6
TILE_UNUSED1     = 7
TILE_UNUSED2     = 8
TILE_UNUSED3     = 9
TILE_UNUSED4     = 10
TILE_UNUSED5     = 11
TILE_UNUSED6     = 12
TILE_UNUSED7     = 13
TILE_UNUSED8     = 14
TILE_DEATH_HIT   = 15

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;   STRAWBERRIES          ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
STRAWBERRY_AABB_OFFSET_X = 2
STRAWBERRY_AABB_OFFSET_Y = 2

STRAWBERRY_AABB_WIDTH  = 12
STRAWBERRY_AABB_HEIGHT = 12

STRAWBERRY_COUNT = 4
OAM_STRAWBERRY_POSITION = OAM_PAUSE_MENU_START + 16 * 4

STRAWBERRY_OAM_ATTRIBUTE = %00000001

STRAWBERRY_FRAME_COUNT = 4
STRAWBERRY_MAX_VISIBLE = 2

STRAWBERRY_ANIM_DURATION = 10

STRAWBERRY_MIN_Y_OFFSET = $FC  ; -4
STRAWBERRY_MAX_Y_OFFSET = $04  ; +4

STRAWBERRY_MOVEMENT_INTERVAL = 5


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;        DASH SHARDS       ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
SHARDS_COUNT = 9
OAM_SHARD_POSITION = OAM_STRAWBERRY_POSITION + STRAWBERRY_MAX_VISIBLE * 16

SHARDS_ANIM_DURATION = 10
SHARDS_FRAME_COUNT = 4
SHARDS_MAX_VISIBLE = 2

SHARD_OAM_ATTRIBUTE = %00000011

SHARD_AABB_OFFSET_X = 2
SHARD_AABB_OFFSET_Y = 2

SHARD_AABB_WIDTH  = 12
SHARD_AABB_HEIGHT = 12

SHARD_RENEWAL_DURATION = 300



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    SCREEN SHAKE       ;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
NO_SHAKE = 0
SHAKE_HORIZONTAL = 1
SHAKE_GENERAL = 2

SHAKE_FREQUENCY = 2
SHAKE_OFFSET_COUNT = 9





;;;;;;;;;;;;;;;;;;;;;
;       SYSTEM      ;
;;;;;;;;;;;;;;;;;;;;;
CONTROLLER1 = $4016

BUTTON_A_MASK       = %10000000
BUTTON_B_MASK       = %01000000
BUTTON_SELECT_MASK  = %00100000
BUTTON_START_MASK   = %00010000
BUTTON_UP_MASK      = %00001000
BUTTON_DOWN_MASK    = %00000100
BUTTON_LEFT_MASK    = %00000010
BUTTON_RIGHT_MASK   = %00000001






;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;       FAMISTUDIO     ;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
FAMISTUDIO_CFG_EXTERNAL          = 1
FAMISTUDIO_CFG_NTSC_SUPPORT      = 1
FAMISTUDIO_CFG_SFX_SUPPORT       = 1
FAMISTUDIO_CFG_SFX_STREAMS       = 2
FAMISTUDIO_CFG_DPCM_SUPPORT      = 0

FAMISTUDIO_USE_PITCH_TRACK       = 1
FAMISTUDIO_USE_FAMITRACKER_TEMPO = 1
FAMISTUDIO_USE_FAMITRACKER_DELAYED_NOTES_OR_CUTS = 1
FAMISTUDIO_USE_VOLUME_TRACK = 1
FAMISTUDIO_USE_VOLUME_SLIDES = 1
FAMISTUDIO_USE_SLIDE_NOTES = 1
FAMISTUDIO_USE_NOISE_SLIDE_NOTES = 1
FAMISTUDIO_USE_VIBRATO = 1
FAMISTUDIO_USE_DUTYCYCLE_EFFECT = 1

.define FAMISTUDIO_CA65_ZP_SEGMENT   ZEROPAGE ; famistudio's zero-page variables
.define FAMISTUDIO_CA65_RAM_SEGMENT  BSS      ; famistudio's regular ram variables
.define FAMISTUDIO_CA65_CODE_SEGMENT CODE     ; famistudio's engine code in prg-rom