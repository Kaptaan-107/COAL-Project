
.model small
.stack 100h

.data

MAX_RULES EQU 20

; SERVICE IDs

FTP_ID      EQU 1
SSH_ID      EQU 2
TELNET_ID   EQU 3
SMTP_ID     EQU 4
DNS_ID      EQU 5
HTTP_ID     EQU 6
POP3_ID     EQU 7
IMAP_ID     EQU 8
HTTPS_ID    EQU 9
MYSQL_ID    EQU 10
RDP_ID      EQU 11
HTTPALT_ID  EQU 12
CUSTOM_ID   EQU 13

; FIREWALL ARRAYS
; 0 = BLOCKED
; 1 = ALLOWED

ports       DW 21,22,23,25,80,443
            DW 14 DUP(0)

serviceIds  DB 1,2,3,4,6,9
            DB 14 DUP(0)

statuses    DB 0,1,0,1,0,1
            DB 14 DUP(0)

ruleCount   DB 6

; VARIABLES

portInput   DW 0
tempService DB 0
tempStatus  DB 0
found       DB 0
inputValid  DB 0
inputDigit  DB 0

; INPUT BUFFERS

numBuffer   DB 5,0,6 DUP(0)
ipBuffer    DB 15,0,16 DUP(0)

; OTHER VARIABLES

divisor     DW 0
digitCount  DB 0
started     DB 0
tempWord    DW 0

; MENU

menuTitle DB 13,10
          DB '====================================',13,10
          DB '          MINI FIREWALL SYSTEM',13,10
          DB '====================================',13,10,'$'

menuText DB 13,10
         DB '1. View Firewall Rules',13,10
         DB '2. Add New Firewall Rule',13,10
         DB '3. Block a Port',13,10
         DB '4. Unblock a Port',13,10
         DB '5. Check Traffic Route',13,10
         DB '6. Exit',13,10,13,10
         DB 'Enter your choice: $'

; DISPLAY TEXT

rulesTitle DB 13,10
           DB 'PORT    SERVICE    STATUS',13,10
           DB '-----------------------------',13,10,'$'

spaces DB '     $'
blockedText DB 'BLOCKED$'
allowedText DB 'ALLOWED$'

; PROMPTS
portPrompt DB 13,10,'Enter port number: $'
statusPrompt DB 13,10
              DB '1. BLOCKED',13,10
              DB '2. ALLOWED',13,10
              DB 'Select status: $'

blockPrompt DB 13,10,'Enter port to BLOCK: $'
unblockPrompt DB 13,10,'Enter port to UNBLOCK: $'
ipPrompt DB 13,10,'Enter destination IP address: $'
trafficPortPrompt DB 13,10,'Enter destination port: $'

destinationLabel DB 13,10,'DESTINATION IP: $'
portLabel DB 13,10,'PORT: $'
serviceLabel DB 13,10,'SERVICE: $'
statusLabel DB 13,10,'STATUS: $'

; MESSAGES

invalidInput DB 13,10,'Invalid numeric input!',13,10,'$'
invalidMenu DB 13,10,'Invalid menu choice!',13,10,'$'
invalidStatus DB 13,10,'Select 1 or 2 only!',13,10,'$'
duplicateMsg DB 13,10,'This port already exists!',13,10,'$'
capacityMsg DB 13,10,'Firewall rule capacity is full!',13,10,'$'
addedMsg DB 13,10,'Firewall rule added successfully!',13,10,'$'
blockedMsg DB 13,10,'Port is now BLOCKED!',13,10,'$'
unblockedMsg DB 13,10,'Port is now ALLOWED!',13,10,'$'
alreadyBlocked DB 13,10,'Port is already BLOCKED!',13,10,'$'
alreadyAllowed DB 13,10,'Port is already ALLOWED!',13,10,'$'
notFoundMsg DB 13,10,'Port rule does not exist!',13,10,'$'
emptyRules DB 13,10,'No firewall rules available!',13,10,'$'
defaultMsg DB 13,10,'No rule found. Default policy: ALLOWED.',13,10,'$'
requestBlocked DB 13,10,'REQUEST BLOCKED!',13,10,'$'
requestAllowed DB 13,10,'REQUEST ALLOWED!',13,10,'$'
exitMsg DB 13,10,'Firewall system terminated.',13,10,'$'

newline DB 13,10,'$'

; SERVICE NAMES

svcFTP DB 'FTP$'
svcSSH DB 'SSH$'
svcTELNET DB 'TELNET$'
svcSMTP DB 'SMTP$'
svcDNS DB 'DNS$'
svcHTTP DB 'HTTP$'
svcPOP3 DB 'POP3$'
svcIMAP DB 'IMAP$'
svcHTTPS DB 'HTTPS$'
svcMYSQL DB 'MYSQL$'
svcRDP DB 'RDP$'
svcHTTPALT DB 'HTTP-ALT$'
svcCUSTOM DB 'CUSTOM$'

.code

; MACRO FOR DISPLAYING STRINGS
PRINT_MSG MACRO message

    lea dx,message
    mov ah,09h
    int 21h

ENDM

; MAIN PROGRAM
MAIN PROC

    mov ax,@data
    mov ds,ax

MAIN_LOOP:

    call DISPLAY_MENU
    call READ_NUM

    cmp inputValid, 0
    je INVALID_MENU

    cmp ax,1
    je OPTION_VIEW

    cmp ax,2
    je OPTION_ADD

    cmp ax,3
    je OPTION_BLOCK

    cmp ax,4
    je OPTION_UNBLOCK

    cmp ax,5
    je OPTION_TRAFFIC

    cmp ax,6
    je OPTION_EXIT

    jmp INVALID_MENU

OPTION_VIEW:
    call VIEW_RULES
    jmp MAIN_LOOP

OPTION_ADD:
    call ADD_RULE
    jmp MAIN_LOOP

OPTION_BLOCK:
    call BLOCK_PORT
    jmp MAIN_LOOP

OPTION_UNBLOCK:
    call UNBLOCK_PORT
    jmp MAIN_LOOP

OPTION_TRAFFIC:
    call CHECK_TRAFFIC
    jmp MAIN_LOOP

INVALID_MENU:
    PRINT_MSG invalidMenu
    jmp MAIN_LOOP


OPTION_EXIT:
    call EXIT_PROGRAM

MAIN ENDP

; DISPLAY MENU
DISPLAY_MENU PROC
    PRINT_MSG menuTitle
    PRINT_MSG menuText
    RET

DISPLAY_MENU ENDP

; VIEW FIREWALL RULES
VIEW_RULES PROC
    PRINT_MSG rulesTitle
    cmp ruleCount,0
    je VIEW_EMPTY

    mov si,0
    mov bx,0

    mov cl,ruleCount
    mov ch,0

VIEW_LOOP:
    mov ax,ports[si]
    call PRINT_NUM

    PRINT_MSG spaces

    mov al,serviceIds[bx]
    call PRINT_SERVICE

    PRINT_MSG spaces

    cmp statuses[bx],0
    je SHOW_BLOCKED

    PRINT_MSG allowedText
    jmp VIEW_NEXT


SHOW_BLOCKED:
    PRINT_MSG blockedText

VIEW_NEXT:
    PRINT_MSG newline
    add si,2
    inc bx

    loop VIEW_LOOP
    RET

VIEW_EMPTY:
    PRINT_MSG emptyRules
    RET

VIEW_RULES ENDP

; ADD NEW FIREWALL RULE
ADD_RULE PROC
    PRINT_MSG portPrompt
    call READ_NUM

    cmp inputValid,0
    je ADD_INVALID

    mov portInput,ax

    mov ax,portInput
    call FIND_PORT

    cmp found,1
    je ADD_DUPLICATE

    cmp ruleCount,MAX_RULES
    je ADD_FULL

    mov ax,portInput
    call GET_SERVICE

    mov tempService,al

    PRINT_MSG statusPrompt

    call READ_NUM

    cmp inputValid,0
    je ADD_INVALID

    cmp ax,1
    je ADD_BLOCKED

    cmp ax,2
    je ADD_ALLOWED

    PRINT_MSG invalidStatus
    RET

ADD_BLOCKED:
    mov tempStatus,0
    jmp ADD_SAVE

ADD_ALLOWED:
    mov tempStatus,1

ADD_SAVE:
    mov al,ruleCount
    mov ah,0

    mov di,ax
    add di,di

    mov ax,portInput
    mov ports[di],ax

    mov bx,0
    mov bl,ruleCount

    mov al,tempService
    mov serviceIds[bx],al

    mov al,tempStatus
    mov statuses[bx],al

    inc ruleCount

    PRINT_MSG addedMsg
    RET

ADD_DUPLICATE:
    PRINT_MSG duplicateMsg
    RET

ADD_FULL:
    PRINT_MSG capacityMsg
    RET

ADD_INVALID:
    PRINT_MSG invalidInput
    RET

ADD_RULE ENDP

; BLOCK A PORT
BLOCK_PORT PROC
    PRINT_MSG blockPrompt
    call READ_NUM

    cmp inputValid,0
    je BLOCK_INVALID

    mov portInput,ax

    mov ax,portInput
    call FIND_PORT

    cmp found,0
    je BLOCK_NOT_FOUND

    cmp statuses[bx],0
    je BLOCK_ALREADY

    mov statuses[bx],0

    PRINT_MSG blockedMsg
    RET

BLOCK_ALREADY:
    PRINT_MSG alreadyBlocked
    RET

BLOCK_NOT_FOUND:
    PRINT_MSG notFoundMsg
    RET

BLOCK_INVALID:
    PRINT_MSG invalidInput
    RET

BLOCK_PORT ENDP

; UNBLOCK A PORT
UNBLOCK_PORT PROC
    PRINT_MSG unblockPrompt

    call READ_NUM

    cmp inputValid,0
    je UNBLOCK_INVALID

    mov portInput,ax

    mov ax,portInput
    call FIND_PORT

    cmp found,0
    je UNBLOCK_NOT_FOUND

    cmp statuses[bx],1
    je UNBLOCK_ALREADY

    mov statuses[bx],1

    PRINT_MSG unblockedMsg
    RET


UNBLOCK_ALREADY:
    PRINT_MSG alreadyAllowed
    RET

UNBLOCK_NOT_FOUND:
    PRINT_MSG notFoundMsg
    RET

UNBLOCK_INVALID:
    PRINT_MSG invalidInput
    RET

UNBLOCK_PORT ENDP

; CHECK TRAFFIC
CHECK_TRAFFIC PROC
    PRINT_MSG ipPrompt

    call READ_IP

    PRINT_MSG trafficPortPrompt

    call READ_NUM

    cmp inputValid,0
    je TRAFFIC_INVALID

    mov portInput,ax

    mov ax,portInput
    call FIND_PORT

    cmp found,0
    je TRAFFIC_DEFAULT

    mov al,serviceIds[bx]
    mov tempService,al

    mov al,statuses[bx]
    mov tempStatus,al

    jmp TRAFFIC_DISPLAY

TRAFFIC_DEFAULT:
    mov ax,portInput
    call GET_SERVICE

    mov tempService,al
    mov tempStatus,1

    PRINT_MSG defaultMsg

TRAFFIC_DISPLAY:
    PRINT_MSG destinationLabel

    lea si,ipBuffer+2

    mov cl,ipBuffer[1]
    mov ch,0

IP_LOOP:
    cmp cx,0
    je IP_DONE

    mov dl,[si]

    mov ah,02h
    int 21h

    inc si

    loop IP_LOOP

IP_DONE:
    PRINT_MSG portLabel

    mov ax,portInput
    call PRINT_NUM

    PRINT_MSG serviceLabel

    mov al,tempService
    call PRINT_SERVICE

    PRINT_MSG statusLabel

    cmp tempStatus,0
    je TRAFFIC_BLOCKED

    PRINT_MSG allowedText
    PRINT_MSG requestAllowed
    RET

TRAFFIC_BLOCKED:
    PRINT_MSG blockedText
    PRINT_MSG requestBlocked
    RET

TRAFFIC_INVALID:
    PRINT_MSG invalidInput
    RET

CHECK_TRAFFIC ENDP

; FIND PORT IN ARRAY
; AX = PORT NUMBER
; BX = ARRAY INDEX
; found = 1 IF FOUND

FIND_PORT PROC
    mov found,0

    mov si,0
    mov bx,0

    mov dx,ax

    mov cl,ruleCount
    mov ch,0

FIND_LOOP:
    cmp cx,0
    je FIND_DONE

    cmp ports[si],dx
    je FIND_SUCCESS

    add si,2
    inc bx

    loop FIND_LOOP
    jmp FIND_DONE

FIND_SUCCESS:
    mov found,1

FIND_DONE:
    RET

FIND_PORT ENDP

; IDENTIFY SERVICE USING PORT NUMBER
GET_SERVICE PROC

    cmp ax,20
    je GET_FTP

    cmp ax,21
    je GET_FTP

    cmp ax,22
    je GET_SSH

    cmp ax,23
    je GET_TELNET

    cmp ax,25
    je GET_SMTP

    cmp ax,53
    je GET_DNS

    cmp ax,80
    je GET_HTTP

    cmp ax,110
    je GET_POP3

    cmp ax,143
    je GET_IMAP

    cmp ax,443
    je GET_HTTPS

    cmp ax,3306
    je GET_MYSQL

    cmp ax,3389
    je GET_RDP

    cmp ax,8080
    je GET_HTTPALT

    mov al,CUSTOM_ID
    RET


GET_FTP:
    mov al,FTP_ID
    RET

GET_SSH:
    mov al,SSH_ID
    RET

GET_TELNET:
    mov al,TELNET_ID
    RET

GET_SMTP:
    mov al,SMTP_ID
    RET

GET_DNS:
    mov al,DNS_ID
    RET

GET_HTTP:
    mov al,HTTP_ID
    RET

GET_POP3:
    mov al,POP3_ID
    RET

GET_IMAP:
    mov al,IMAP_ID
    RET

GET_HTTPS:
    mov al,HTTPS_ID
    RET

GET_MYSQL:
    mov al,MYSQL_ID
    RET

GET_RDP:
    mov al,RDP_ID
    RET

GET_HTTPALT:
    mov al,HTTPALT_ID
    RET

GET_SERVICE ENDP

; DISPLAY SERVICE NAME
PRINT_SERVICE PROC

    cmp al,FTP_ID
    je PRINT_FTP

    cmp al,SSH_ID
    je PRINT_SSH

    cmp al,TELNET_ID
    je PRINT_TELNET

    cmp al,SMTP_ID
    je PRINT_SMTP

    cmp al,DNS_ID
    je PRINT_DNS

    cmp al,HTTP_ID
    je PRINT_HTTP

    cmp al,POP3_ID
    je PRINT_POP3

    cmp al,IMAP_ID
    je PRINT_IMAP

    cmp al,HTTPS_ID
    je PRINT_HTTPS

    cmp al,MYSQL_ID
    je PRINT_MYSQL

    cmp al,RDP_ID
    je PRINT_RDP

    cmp al,HTTPALT_ID
    je PRINT_HTTPALT

    jmp PRINT_CUSTOM


PRINT_FTP:
    PRINT_MSG svcFTP
    RET

PRINT_SSH:
    PRINT_MSG svcSSH
    RET

PRINT_TELNET:
    PRINT_MSG svcTELNET
    RET

PRINT_SMTP:
    PRINT_MSG svcSMTP
    RET

PRINT_DNS:
    PRINT_MSG svcDNS
    RET

PRINT_HTTP:
    PRINT_MSG svcHTTP
    RET

PRINT_POP3:
    PRINT_MSG svcPOP3
    RET

PRINT_IMAP:
    PRINT_MSG svcIMAP
    RET

PRINT_HTTPS:
    PRINT_MSG svcHTTPS
    RET

PRINT_MYSQL:
    PRINT_MSG svcMYSQL
    RET

PRINT_RDP:
    PRINT_MSG svcRDP
    RET

PRINT_HTTPALT:
    PRINT_MSG svcHTTPALT
    RET

PRINT_CUSTOM:
    PRINT_MSG svcCUSTOM
    RET

PRINT_SERVICE ENDP

; READ NUMBER USING DOS BUFFER INPUT
; RESULT IN AX
; inputValid = 1 IF VALID

READ_NUM PROC
    lea dx,numBuffer

    mov ah,0Ah
    int 21h

    mov inputValid,0

    xor ax,ax
    xor cx,cx

    mov cl,numBuffer[1]

    cmp cx,0
    je READ_DONE

    lea si,numBuffer+2

READ_LOOP:

    mov dl,[si]

    cmp dl,'0'
    jl READ_DONE

    cmp dl,'9'
    jg READ_DONE

    sub dl,'0'

    mov inputDigit,dl

    ; CHECK 16-BIT OVERFLOW

    cmp ax,6553
    ja READ_DONE

    cmp ax,6553
    jl READ_CALCULATE

    cmp inputDigit,5
    jg READ_DONE


READ_CALCULATE:

    ; MULTIPLY NUMBER BY 10

    mov bx,10
    mul bx

    ; ADD NEW DIGIT

    xor dx,dx
    mov dl,inputDigit

    add ax,dx

    inc si

    loop READ_LOOP

    mov inputValid,1


READ_DONE:

    RET

READ_NUM ENDP


; PRINT DECIMAL NUMBER
; INPUT AX = NUMBER

PRINT_NUM PROC

    push bx
    push cx
    push dx

    mov bx,10
    xor cx,cx

    cmp ax,0
    jne DIVIDE_LOOP

    mov dl,'0'
    mov ah,02h
    int 21h

    jmp PRINT_END


DIVIDE_LOOP:

    xor dx,dx

    div bx

    push dx

    inc cx

    cmp ax,0
    jne DIVIDE_LOOP


OUTPUT_LOOP:

    pop dx

    add dl,'0'

    mov ah,02h
    int 21h

    loop OUTPUT_LOOP


PRINT_END:

    pop dx
    pop cx
    pop bx

    RET

PRINT_NUM ENDP


; READ IP ADDRESS USING DOS BUFFER INPUT

READ_IP PROC

    lea dx,ipBuffer

    mov ah,0Ah
    int 21h

    RET

READ_IP ENDP


; EXIT PROGRAM

EXIT_PROGRAM PROC

    PRINT_MSG exitMsg

    mov ah,4Ch
    int 21h

EXIT_PROGRAM ENDP


END MAIN
