; ===========================================================================
; Character_Switch.asm
; Växlar mellan Sonic och Knuckles med C-knappen när som helst
; (Använder alla befintliga Sonic- och Knuckles-filer i skdisasm)
; ===========================================================================

Character_SwitchCheck:
        ; Kontrollera om C-knappen precis trycktes ned
        btst    #button_C,(Ctrl_1_pressed).w
        beq.s   .noSwitch

        ; Nollställ specialtillstånd (glidflygning, klättring, spindash, insta-shield)
        clr.b   double_jump_flag(a0)
        clr.b   spin_dash_flag(a0)
        move.b  #id_Sonic_Control,routine(a0)

        ; Kolla om vi just nu är Knuckles (Player_mode == 3)
        cmpi.w  #3,(Player_mode).w
        beq.s   .switchToSonic

; ---------------------------------------------------------------------------
; Ladda in Knuckles kod, mappings, DPLC och färgpall
; ---------------------------------------------------------------------------
.switchToKnuckles:
        move.w  #3,(Player_mode).w              ; Sätt spelläge till Knuckles
        move.b  #2,character_id(a0)             ; Karaktärs-ID 2 = Knuckles
        move.l  #Obj_Knuckles,(a0)              ; Peka om objektet till Knuckles kod
        move.l  #Map_Knuckles,mappings(a0)      ; Ladda Knuckles sprite-mappings
        move.w  #make_art_tile(ArtTile_Sonic,0,0),art_tile(a0)

        ; Kopiera Knuckles färgpall till Palette Line 0
        lea     (Pal_Knuckles).l,a1
        lea     (Normal_palette).w,a2
        moveq   #7,d0                           ; 8 longwords = 16 färger (32 bytes)
.palLoopK:
        move.l  (a1)+,(a2)+
        dbf     d0,.palLoopK
        bra.s   .finishSwitch

; ---------------------------------------------------------------------------
; Ladda tillbaka Sonics kod, mappings, DPLC och färgpall
; ---------------------------------------------------------------------------
.switchToSonic:
        move.w  #1,(Player_mode).w              ; Sätt spelläge till enbart Sonic
        move.b  #0,character_id(a0)             ; Karaktärs-ID 0 = Sonic
        move.l  #Obj_Sonic,(a0)                 ; Peka om objektet till Sonics kod
        move.l  #Map_Sonic,mappings(a0)         ; Ladda Sonics sprite-mappings
        move.w  #make_art_tile(ArtTile_Sonic,0,0),art_tile(a0)

        ; Kopiera Sonics färgpall till Palette Line 0
        lea     (Pal_Sonic).l,a1
        lea     (Normal_palette).w,a2
        moveq   #7,d0                           ; 8 longwords = 16 färger (32 bytes)
.palLoopS:
        move.l  (a1)+,(a2)+
        dbf     d0,.palLoopS

; ---------------------------------------------------------------------------
; Tvinga omritning av sprites och spela upp ljud
; ---------------------------------------------------------------------------
.finishSwitch:
        move.b  #$FF,mapping_frame(a0)          ; Tvinga DPLC att ladda ny grafik direkt
        move.b  #id_Walk,anim(a0)               ; Återställ animation

        move.w  #sfx_Starpost,d0                ; Byt-ljud
        jsr     (Play_SFX).l

.noSwitch:
        rts
