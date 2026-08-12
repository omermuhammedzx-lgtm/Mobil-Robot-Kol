$MOD51

; =========================================================================
; REGISTER TANIMLAMALARI
; =========================================================================
I2CCON  DATA 0E8H
SPICON  DATA 0F8H
MDO     BIT  0EFH
MCO     BIT  0EDH

T3CON    EQU 09EH
T3FD     EQU 09DH
PCA_ADDR EQU 80H

; =========================================================================
; DC KOMUT ASCII DEGERLERI (karakter literali yerine sayi kullaniyoruz)
; =========================================================================
CMD_F   EQU 46H   ; 'F' = 70 = 0x46  -> Ileri
CMD_R   EQU 52H   ; 'R' = 82 = 0x52  -> Geri
CMD_L   EQU 4CH   ; 'L' = 76 = 0x4C  -> Sol
CMD_G   EQU 47H   ; 'G' = 71 = 0x47  -> Sag
CMD_S   EQU 53H   ; 'S' = 83 = 0x53  -> Dur

; =========================================================================
; PIN BAGLANTISI (L298N)
; Motor A: P3.3=IN1, P3.2=IN2
; Motor B: P3.7=IN3, P3.6=IN4
; ENA/ENB 5V sabit
;
; Motor A Ileri : P3.3=1, P3.2=0
; Motor A Geri  : P3.3=0, P3.2=1
; Motor B Ileri : P3.7=1, P3.6=0
; Motor B Geri  : P3.7=0, P3.6=1
; Dur           : hepsi 0
; =========================================================================

; RAM
DC_CMD  DATA 40H   ; Son DC komutu

CSEG
ORG 0000H
    SJMP BASLA

ORG 0060H
BASLA:
    MOV SP, #7FH

    ; I2C donanimi baslat
    MOV SPICON, #00H
    MOV I2CCON, #0E8H

    ; DC motor pinlerini sifirla
    CLR  P3.2
    CLR  P3.3
    CLR  P3.6
    CLR  P3.7

    MOV DC_CMD, #CMD_S

    LCALL PCA_KURULUM

    MOV T3FD,  #02DH
    MOV T3CON, #083H
    MOV SCON,  #50H

; =========================================================================
; ANA DONGU
; =========================================================================
SONSUZ_DONGU:

SENKRON_BEKLE:
    JNB RI, SENKRON_BEKLE
    CLR RI
    MOV A, SBUF

    ; --- 255 -> Servo paketi ---
    CJNE A, #0FFH, CHK_DC_SYNC
    LJMP SERVO_PAKET_AL

CHK_DC_SYNC:
    ; --- 254 -> DC komutu ---
    CJNE A, #0FEH, SONSUZ_DONGU

    ; CMD byte'i bekle
DC_CMD_BEKLE:
    JNB RI, DC_CMD_BEKLE
    CLR RI
    MOV A, SBUF
    MOV DC_CMD, A

    ; VAL byte'i oku (tüket)
DC_VAL_BEKLE:
    JNB RI, DC_VAL_BEKLE
    CLR RI
    MOV A, SBUF        ; tüketildi

    ; Komutu uygula
    MOV A, DC_CMD

    CJNE A, #CMD_F, CHK_R
    ; ILERI
    SETB P3.3
    CLR  P3.2
    SETB P3.7
    CLR  P3.6
    SJMP DC_BITTI

CHK_R:
    CJNE A, #CMD_R, CHK_L
    ; GERI
    CLR  P3.3
    SETB P3.2
    CLR  P3.7
    SETB P3.6
    SJMP DC_BITTI

CHK_L:
    CJNE A, #CMD_L, CHK_G
    ; SOL DON: Motor A geri, Motor B ileri
    CLR  P3.3
    SETB P3.2
    SETB P3.7
    CLR  P3.6
    SJMP DC_BITTI

CHK_G:
    CJNE A, #CMD_G, CHK_S
    ; SAG DON: Motor A ileri, Motor B geri
    SETB P3.3
    CLR  P3.2
    CLR  P3.7
    SETB P3.6
    SJMP DC_BITTI

CHK_S:
    ; DUR (CMD_S veya bilinmeyen)
    CLR  P3.2
    CLR  P3.3
    CLR  P3.6
    CLR  P3.7

DC_BITTI:
    LJMP SONSUZ_DONGU

; =========================================================================
; SERVO PAKET ALMA VE I2C YAZMA
; =========================================================================
SERVO_PAKET_AL:
    MOV R0, #30H
    MOV R7, #10

VERI_ALMA_DONGUSU:
    JNB RI, VERI_ALMA_DONGUSU
    CLR RI
    MOV @R0, SBUF
    INC R0
    DJNZ R7, VERI_ALMA_DONGUSU

    ; 1. MOTOR -> KANAL 0 (06H)
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #06H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, 31H
    LCALL I2C_YAZ
    MOV A, 30H
    LCALL I2C_YAZ
    LCALL I2C_STOP

    ; 2. MOTOR -> KANAL 1 (0AH)
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #0AH
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, 33H
    LCALL I2C_YAZ
    MOV A, 32H
    LCALL I2C_YAZ
    LCALL I2C_STOP

    ; 3. MOTOR -> KANAL 2 (0EH)
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #0EH
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, 35H
    LCALL I2C_YAZ
    MOV A, 34H
    LCALL I2C_YAZ
    LCALL I2C_STOP

    ; 4. MOTOR -> KANAL 3 (12H)
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #12H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, 37H
    LCALL I2C_YAZ
    MOV A, 36H
    LCALL I2C_YAZ
    LCALL I2C_STOP

    ; 5. MOTOR -> KANAL 4 (16H)
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #16H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, 39H
    LCALL I2C_YAZ
    MOV A, 38H
    LCALL I2C_YAZ
    LCALL I2C_STOP

    LJMP SONSUZ_DONGU

; =========================================================================
; PCA9685 KURULUM
; =========================================================================
PCA_KURULUM:
    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #10H
    LCALL I2C_YAZ
    LCALL I2C_STOP
    LCALL KISA_GECIKME

    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #0FEH
    LCALL I2C_YAZ
    MOV A, #79H
    LCALL I2C_YAZ
    LCALL I2C_STOP
    LCALL KISA_GECIKME

    LCALL I2C_START
    MOV A, #PCA_ADDR
    LCALL I2C_YAZ
    MOV A, #00H
    LCALL I2C_YAZ
    MOV A, #0A1H
    LCALL I2C_YAZ
    LCALL I2C_STOP
    LCALL KISA_GECIKME
    RET

; =========================================================================
; I2C ALT PROGRAMLARI
; =========================================================================
I2C_START:
    SETB MDO
    SETB MCO
    NOP
    CLR MDO
    NOP
    CLR MCO
    RET

I2C_STOP:
    CLR MDO
    NOP
    SETB MCO
    NOP
    SETB MDO
    RET

I2C_YAZ:
    MOV R7, #8
I2C_DONGU:
    RLC A
    MOV MDO, C
    NOP
    SETB MCO
    NOP
    NOP
    CLR MCO
    DJNZ R7, I2C_DONGU
    SETB MDO
    NOP
    SETB MCO
    NOP
    NOP
    CLR MCO
    RET

; =========================================================================
; GECIKME ALT PROGRAMLARI
; =========================================================================
KISA_GECIKME:
    MOV R6, #255
G1: DJNZ R6, G1
    RET

UZUN_GECIKME:
    MOV R5, #10
U1: MOV R6, #255
U2: MOV R7, #255
U3: DJNZ R7, U3
    DJNZ R6, U2
    DJNZ R5, U1
    RET

END
