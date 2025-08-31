INCLUDE Irvine32.inc
; I have implemented this for playing sounds
PlaySoundA PROTO :DWORD, :DWORD, :DWORD

SND_FILENAME    equ 00020000h
SND_ASYNC       equ 00000001h

.MODEL flat, stdcall           
.STACK 4096
.data
bulletSoundFile     db "bullet.wav",0
explosionSoundFile  db "explosion.wav",0

grid db '                                                                                                                        ',0
playerX db 28
playerY db 10
gridX db 20
gridY db 0
player db  '<^>',0
clp db '   ',0
bullet db '|',0
enemy db 'V',0
clear db ' ',0

; Game state
currentLevel db 1
enemiesKilled db 0
enemiesNeeded db 5       ; Level 1: 5, Level 2: 10, Level 3: 15
gameWon db 0
gameOver db 0
levelCompleteFlag db 0
gamePaused db 0
gameStarted db 0
currentScore dw 0
playerLives db 3

; Player info
playerName db 50 dup(0)
nameLength db 0

; High Score System
HIGH_SCORE_COUNT equ 10
highScoreFile db "highscores.dat",0
highScoreNames db HIGH_SCORE_COUNT*50 dup(0)
highScoreValues dw HIGH_SCORE_COUNT dup(0)
highScoreLevels db HIGH_SCORE_COUNT dup(0)
fileHandle dd ?
bytesRead dd ?
bytesWritten dd ?
tempScore dw 0
tempLevel db 0
tempName db 50 dup(0)

; Player bullet system
MAX_BULLETS equ 12       ; More bullets for level 3
bulletCount db 0
bulletX db MAX_BULLETS dup(0)
bulletY db MAX_BULLETS dup(0)
bulletActive db MAX_BULLETS dup(0)

; Enemy system
MAX_ENEMIES equ 10       ; More enemies for level 3
enemyCount db 0
enemyX db MAX_ENEMIES dup(0)
enemyY db MAX_ENEMIES dup(0)
enemyActive db MAX_ENEMIES dup(0)
enemyDirection db MAX_ENEMIES dup(1)    ; For side movement
enemyVertDirection db MAX_ENEMIES dup(1) ; For random vertical movement (Level 3)
enemyMovePattern db MAX_ENEMIES dup(0)   ; 0=normal, 1=diagonal, 2=erratic (Level 3)
enemyMoveCounter db 0
enemySpawnCounter db 0

; Enemy bullets
MAX_ENEMY_BULLETS equ 12 ; More enemy bullets for level 3
enemyBulletCount db 0
enemyBulletX db MAX_ENEMY_BULLETS dup(0)
enemyBulletY db MAX_ENEMY_BULLETS dup(0)
enemyBulletActive db MAX_ENEMY_BULLETS dup(0)
enemyShootCounter db 0

; Messages
welcomeMsg1 db "========================================",0
welcomeMsg2 db "      SPACE SHOOTER ULTIMATE",0
welcomeMsg3 db "========================================",0
namePrompt db "Enter your name: ",0
welcomePlayerMsg db "Welcome, ",0
menuMsg1 db "========================================",0
menuMsg2 db "            MAIN MENU",0
menuMsg3 db "========================================",0
menuOption1 db "1. Start Game",0
menuOption2 db "2. Instructions",0
menuOption3 db "3. High Scores",0
menuOption4 db "4. Exit",0
menuPrompt db "Enter your choice (1-4): ",0

; End Screen Messages
endScreenMsg1 db "========================================",0
endScreenMsg2 db "         GAME STATISTICS",0
endScreenMsg3 db "========================================",0
finalScoreMsg db "Final Score: ",0
levelReachedMsg db "Level Reached: ",0
enemiesKilledMsg db "Enemies Destroyed: ",0
accuracyMsg db "Shots Fired: ",0
gameTimeMsg db "Performance: ",0
newHighScoreMsg db "*** NEW HIGH SCORE! ***",0
rankMsg db "Your Rank: #",0
continueMsg db "Press any key to continue...",0

; High Score Messages
highScoreTitle1 db "========================================",0
highScoreTitle2 db "         HIGH SCORES",0
highScoreTitle3 db "========================================",0
highScoreHeader db "Rank  Name                Score  Level",0
highScoreLine db "----  ----                -----  -----",0
noScoresMsg db "No high scores yet!",0
backToMenuMsg db "Press any key to return to menu...",0

; Game Statistics
shotsFired dw 0
gameCompleted db 0

instructMsg1 db "========================================",0
instructMsg2 db "          GAME INSTRUCTIONS",0
instructMsg3 db "========================================",0
instructMsg4 db "CONTROLS:",0
instructMsg5 db "A/D or arrows - Move Left/Right",0
instructMsg6 db "W or Space - Shoot",0
instructMsg7 db "P - Pause/Resume",0
instructMsg8 db "Q or ESC - Quit Game",0
instructMsg9 db " ",0
instructMsg10 db "OBJECTIVE:",0
instructMsg11 db "Level 1: Destroy 5 enemies",0
instructMsg12 db "Level 2: Destroy 10 enemies",0
instructMsg13 db "Level 3: Destroy 15 enemies",0
instructMsg14 db " ",0
instructMsg15 db "SCORING:",0
instructMsg16 db "Enemy Kill: 10 points",0
instructMsg17 db "Level Complete Bonus: 100 points",0
instructMsg18 db " ",0
instructMsg19 db "Press any key to return to menu...",0

pausedMsg1 db "========================================",0
pausedMsg2 db "           GAME PAUSED",0
pausedMsg3 db "========================================",0
pausedMsg4 db "Press P to resume...",0

level1Msg db "LEVEL 1 - BEGINNER",0
level2Msg db "LEVEL 2 - INTERMEDIATE",0
level3Msg db "LEVEL 3 - ADVANCED",0
enemyCountMsg db "Enemies Left: ",0
scoreMsg db "Score: ",0
livesMsg db "Lives: ",0
playerNameDisplay db "Player: ",0
gameWinMsg db "CONGRATULATIONS! ALL LEVELS COMPLETE! Final Score: ",0
levelCompleteMsg db "LEVEL COMPLETE! Bonus: +100 points! Press SPACE to continue...",0
gameOverMsg db "GAME OVER! Final Score: ",0

; Performance messages
beginnerPerf db "Novice",0
averagePerfMsg db "Decent",0
goodPerfMsg db "Impressive",0
excellentPerfMsg db "Outstanding!",0

.code
; Welcome screen with name input
showWelcomeScreen PROC
    call clrscr
    
    ; Display welcome message
    mov dl, 0
    mov dh, 8
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset welcomeMsg1
    call WriteString
    
    mov dl, 0
    mov dh, 9
    call Gotoxy
    mov edx, offset welcomeMsg2
    call WriteString
    
    mov dl, 0
    mov dh, 10
    call Gotoxy
    mov edx, offset welcomeMsg1
    call WriteString
    
    ; Get player name
    mov dl, 0
    mov dh, 12
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset namePrompt
    call WriteString
    
    ; Read name input
    mov edx, offset playerName
    mov ecx, 49
    call ReadString
    mov nameLength, al
    
    ; Display welcome message with name
    mov dl, 0
    mov dh, 14
    call Gotoxy
    mov eax, green+(black*16)
    call SetTextColor
    mov edx, offset welcomePlayerMsg
    call WriteString
    mov edx, offset playerName
    call WriteString
    
    mov dl, 0
    mov dh, 16
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset menuPrompt
    call WriteString
    call ReadChar
    
    ret
showWelcomeScreen ENDP

; Main menu
showMainMenu PROC
    call clrscr
    
    ; Display menu
    mov dl, 0
    mov dh, 5
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset menuMsg1
    call WriteString
    
    mov dl, 0
    mov dh, 6
    call Gotoxy
    mov edx, offset menuMsg2
    call WriteString
    
    mov dl, 0
    mov dh, 7
    call Gotoxy
    mov edx, offset menuMsg1
    call WriteString
    
    mov dl, 0
    mov dh, 9
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset menuOption1
    call WriteString
    
    mov dl, 0
    mov dh, 10
    call Gotoxy
    mov edx, offset menuOption2
    call WriteString
    
    mov dl, 0
    mov dh, 11
    call Gotoxy
    mov edx, offset menuOption3
    call WriteString
    
    mov dl, 0
    mov dh, 13
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset menuPrompt
    call WriteString
    
    ret
showMainMenu ENDP

; Fixed Load high scores from file
loadHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Try to open high scores file for reading
    mov edx, offset highScoreFile
    call OpenInputFile
    mov fileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je createNewFile
    
    ; Read high score names (HIGH_SCORE_COUNT * 50 bytes)
    mov eax, fileHandle
    mov edx, offset highScoreNames
    mov ecx, HIGH_SCORE_COUNT*50
    call ReadFromFile
    mov bytesRead, eax
    
    ; Check if read was successful
    cmp eax, 0
    je closeAndCreateNew
    
    ; Read high score values (HIGH_SCORE_COUNT * 2 bytes for words)
    mov eax, fileHandle
    mov edx, offset highScoreValues
    mov ecx, HIGH_SCORE_COUNT*2
    call ReadFromFile
    cmp eax, 0
    je closeAndCreateNew
    
    ; Read high score levels (HIGH_SCORE_COUNT bytes)
    mov eax, fileHandle
    mov edx, offset highScoreLevels
    mov ecx, HIGH_SCORE_COUNT
    call ReadFromFile
    cmp eax, 0
    je closeAndCreateNew
    
    ; Close file successfully
    mov eax, fileHandle
    call CloseFile
    jmp loadComplete
    
closeAndCreateNew:
    ; Close the file first
    mov eax, fileHandle
    call CloseFile
    
createNewFile:
    ; Initialize empty high scores when file doesn't exist or is corrupted
    mov ecx, HIGH_SCORE_COUNT
    mov ebx, 0
    
clearScoreLoop:
    ; Clear score value
    mov eax, ebx
    shl eax, 1          ; multiply by 2 for word array indexing
    mov highScoreValues[eax], 0
    
    ; Clear level
    mov highScoreLevels[ebx], 0
    
    ; Clear name (50 bytes per name)
    push ecx
    push ebx
    
    mov eax, ebx
    mov edx, 50
    mul edx             ; eax = ebx * 50 (offset for this name)
    mov edx, eax        ; edx = offset into names array
    mov ecx, 50         ; 50 characters per name
    
clearNameLoop:
    mov highScoreNames[edx], 0
    inc edx
    dec ecx
    jnz clearNameLoop
    
    pop ebx
    pop ecx
    
    inc ebx
    dec ecx
    jnz clearScoreLoop
    
loadComplete:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
loadHighScores ENDP

; Fixed Save high scores to file
saveHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Create/open file for writing
    mov edx, offset highScoreFile
    call CreateOutputFile
    mov fileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je saveError
    
    ; Write high score names (HIGH_SCORE_COUNT * 50 bytes)
    mov eax, fileHandle
    mov edx, offset highScoreNames
    mov ecx, HIGH_SCORE_COUNT*50
    call WriteToFile
    mov bytesWritten, eax
    
    ; Check if write was successful
    cmp eax, 0
    je saveError
    
    ; Write high score values (HIGH_SCORE_COUNT * 2 bytes for words)
    mov eax, fileHandle
    mov edx, offset highScoreValues
    mov ecx, HIGH_SCORE_COUNT*2
    call WriteToFile
    cmp eax, 0
    je saveError
    
    ; Write high score levels (HIGH_SCORE_COUNT bytes)
    mov eax, fileHandle
    mov edx, offset highScoreLevels
    mov ecx, HIGH_SCORE_COUNT
    call WriteToFile
    cmp eax, 0
    je saveError
    
    ; Close file successfully
    mov eax, fileHandle
    call CloseFile
    jmp saveDone
    
saveError:
    ; Close file even on error
    mov eax, fileHandle
    cmp eax, INVALID_HANDLE_VALUE
    je saveDone
    call CloseFile
    
saveDone:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
saveHighScores ENDP

; Fixed Check if current score is a high score and insert it
checkAndInsertHighScore PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    ; Find position to insert score (scores should be in descending order)
    mov ecx, HIGH_SCORE_COUNT
    mov ebx, 0
    mov dx, currentScore    ; Load current score into dx
    
findPosition:
    cmp ecx, 0
    je notHighScore
    
    ; Get the high score at position ebx
    mov eax, ebx
    shl eax, 1              ; multiply by 2 for word array
    mov ax, highScoreValues[eax]    ; Load existing high score
    
    cmp dx, ax              ; Compare current score with existing score
    jg foundPosition        ; If current score > existing score, insert here
    
    inc ebx
    dec ecx
    jmp findPosition
    
foundPosition:
    ; We need to shift all scores from position ebx down by one position
    ; Start from the bottom and work up to avoid overwriting data
    
    mov ecx, HIGH_SCORE_COUNT
    dec ecx                 ; ecx = 9 (last valid index)
    
shiftLoop:
    cmp ecx, ebx            ; If we've reached the insertion point, stop
    jle insertAtPosition
    
    ; Calculate source index (ecx - 1)
    mov esi, ecx
    dec esi
    
    ; Shift score value
    mov eax, esi
    shl eax, 1              ; multiply by 2 for word array
    mov dx, highScoreValues[eax]
    mov eax, ecx
    shl eax, 1              ; multiply by 2 for word array  
    mov highScoreValues[eax], dx
    
    ; Shift level
    mov al, highScoreLevels[esi]
    mov highScoreLevels[ecx], al
    
    ; Shift name (50 bytes per name)
    push ecx
    push esi
    push edi
    
    ; Calculate destination offset (ecx * 50)
    mov eax, ecx
    mov edx, 50
    mul edx
    mov edi, eax            ; edi = destination offset
    
    ; Calculate source offset (esi * 50)  
    mov eax, esi
    mov edx, 50
    mul edx
    mov esi, eax            ; esi = source offset
    
    ; Copy name (50 bytes)
    mov ecx, 50
copyNameShift:
    mov al, highScoreNames[esi]
    mov highScoreNames[edi], al
    inc esi
    inc edi
    dec ecx
    jnz copyNameShift
    
    pop edi
    pop esi
    pop ecx
    
    dec ecx
    jmp shiftLoop
    
insertAtPosition:
    ; Insert current score at position ebx
    mov dx, currentScore
    mov eax, ebx
    shl eax, 1              ; multiply by 2 for word array
    mov highScoreValues[eax], dx
    
    ; Insert current level
    mov al, currentLevel
    mov highScoreLevels[ebx], al
    
    ; Insert player name
    push ecx
    push esi
    push edi
    
    ; Calculate destination offset (ebx * 50)
    mov eax, ebx
    mov edx, 50
    mul edx
    mov edi, eax            ; edi = destination offset
    
    ; Copy player name
    mov esi, 0              ; esi = source offset in playerName
    mov ecx, 49             ; Copy up to 49 chars (leave room for null terminator)
    
copyPlayerName:
    mov al, playerName[esi]
    mov highScoreNames[edi], al
    cmp al, 0               ; If we hit null terminator, we're done
    je nameCopyComplete
    inc esi
    inc edi
    dec ecx
    jnz copyPlayerName
    
    ; Null terminate if we copied all 49 characters
    mov highScoreNames[edi], 0
    
nameCopyComplete:
    pop edi
    pop esi
    pop ecx
    
    ; Save high scores to file
    call saveHighScores
    
    ; Return 1 to indicate new high score
    mov eax, 1
    jmp checkComplete
    
notHighScore:
    mov eax, 0
    
checkComplete:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    add esp, 4              ; Remove the pushed eax
    push eax                ; Put return value on stack
    pop eax                 ; Get return value back
    ret
checkAndInsertHighScore ENDP

; Display end screen with statistics
showEndScreen PROC
    push eax
    push ebx
    push ecx
    push edx
    
    call clrscr
    
    ; Check if it's a high score
    call checkAndInsertHighScore
    mov ebx, eax    ; Save high score flag
    
    ; Display header
    mov dl, 0
    mov dh, 3
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset endScreenMsg1
    call WriteString
    
    mov dl, 0
    mov dh, 4
    call Gotoxy
    mov edx, offset endScreenMsg2
    call WriteString
    
    mov dl, 0
    mov dh, 5
    call Gotoxy
    mov edx, offset endScreenMsg1
    call WriteString
    
    ; Display player name
    mov dl, 0
    mov dh, 7
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset playerNameDisplay
    call WriteString
    mov edx, offset playerName
    call WriteString
    
    ; Display final score
    mov dl, 0
    mov dh, 9
    call Gotoxy
    mov eax, green+(black*16)
    call SetTextColor
    mov edx, offset finalScoreMsg
    call WriteString
    mov ax, currentScore
    call WriteDec
    
    ; Display level reached
    mov dl, 0
    mov dh, 10
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset levelReachedMsg
    call WriteString
    mov al, currentLevel
    call WriteDec
    
    ; Display enemies killed
    mov dl, 0
    mov dh, 11
    call Gotoxy
    mov eax, magenta+(black*16)
    call SetTextColor
    mov edx, offset enemiesKilledMsg
    call WriteString
    mov al, enemiesKilled
    call WriteDec
    
    ; Display shots fired
    mov dl, 0
    mov dh, 12
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset accuracyMsg
    call WriteString
    mov ax, shotsFired
    call WriteDec
    
    ; Display performance rating
    mov dl, 0
    mov dh, 13
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset gameTimeMsg
    call WriteString
    
    ; Calculate performance based on score and level
    mov ax, currentScore
    cmp ax, 500
    jge excellentPerf
    cmp ax, 300
    jge goodPerf
    cmp ax, 150
    jge averagePerf
    
    mov edx, offset beginnerPerf
    jmp showPerf
    
averagePerf:
    mov edx, offset averagePerfMsg
    jmp showPerf
    
goodPerf:
    mov edx, offset goodPerfMsg
    jmp showPerf
    
excellentPerf:
    mov edx, offset excellentPerfMsg
    
showPerf:
    call WriteString
    
    ; Show new high score message if applicable
    cmp ebx, 1
    jne skipHighScoreMsg
    
    mov dl, 0
    mov dh, 15
    call Gotoxy
    mov eax, red+(yellow*16)
    call SetTextColor
    mov edx, offset newHighScoreMsg
    call WriteString
    
    ; Show rank
    mov dl, 0
    mov dh, 16
    call Gotoxy
    mov eax, green+(black*16)
    call SetTextColor
    mov edx, offset rankMsg
    call WriteString
    
    ; Find player's rank
    call findPlayerRank
    call WriteDec
    
skipHighScoreMsg:
    ; Show continue message
    mov dl, 0
    mov dh, 18
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset continueMsg
    call WriteString
    
    call ReadChar
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
showEndScreen ENDP

; Find player's rank in high scores
findPlayerRank PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    mov ecx, HIGH_SCORE_COUNT
    mov ebx, 0
    mov ax, currentScore
    
findRankLoop:
    cmp ecx, 0
    je rankNotFound
    
    mov eax, ebx
    shl eax, 1      ; multiply by 2 for word array
    mov dx, highScoreValues[eax]
    cmp ax, dx
    je checkName
    
    inc ebx
    dec ecx
    jmp findRankLoop
    
checkName:
    ; Compare names to find exact match
    push ecx
    push edi
    push esi
    
    mov eax, ebx
    mov ecx, 50
    mul ecx
    mov esi, eax
    mov edi, 0
    mov ecx, 50
    
compareNameLoop:
    mov al, playerName[edi]
    cmp al, highScoreNames[esi]
    jne namesDifferent
    cmp al, 0
    je namesMatch
    inc edi
    inc esi
    dec ecx
    jnz compareNameLoop
    
namesDifferent:
    pop esi
    pop edi
    pop ecx
    inc ebx
    dec ecx
    jmp findRankLoop
    
namesMatch:
    pop esi
    pop edi
    pop ecx
    inc ebx          ; Convert to 1-based ranking
    mov eax, ebx
    jmp rankFound
    
rankNotFound:
    mov eax, 0
    
rankFound:
    pop esi
    pop edx
    pop ecx
    pop ebx
    push eax         ; Save rank
    pop eax          ; Restore rank
    ret
findPlayerRank ENDP

; Display high scores screen
showHighScores PROC
    push eax
    push ebx
    push ecx
    push edx
    
    call clrscr
    call loadHighScores
    
    ; Display header
    mov dl, 0
    mov dh, 2
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset highScoreTitle1
    call WriteString
    
    mov dl, 0
    mov dh, 3
    call Gotoxy
    mov edx, offset highScoreTitle2
    call WriteString
    
    mov dl, 0
    mov dh, 4
    call Gotoxy
    mov edx, offset highScoreTitle1
    call WriteString
    
    ; Display column headers
    mov dl, 0
    mov dh, 6
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset highScoreHeader
    call WriteString
    
    mov dl, 0
    mov dh, 7
    call Gotoxy
    mov edx, offset highScoreLine
    call WriteString
    
    ; Display high scores
    mov ecx, HIGH_SCORE_COUNT
    mov ebx, 0
    mov dh, 8
    
displayScoreLoop:
    cmp ecx, 0
    je scoresDisplayed
    
    ; Check if score exists
    mov eax, ebx
    shl eax, 1      ; multiply by 2 for word array
    mov dx, highScoreValues[eax]
    cmp dx, 0
    je scoresDisplayed
    
    mov dl, 0
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    
    ; Display rank
    inc ebx
    mov eax, ebx
    call WriteDec
    dec ebx
    
    ; Move to name position
    mov dl, 6
    call Gotoxy
    
    ; Display name (truncated to 16 chars)
    push ecx
    push esi
    push edi
    
    mov eax, ebx
    mov ecx, 50
    mul ecx
    mov esi, eax
    mov ecx, 16
    
displayNameLoop:
    mov al, highScoreNames[esi]
    cmp al, 0
    je namePadding
    call WriteChar
    inc esi
    dec ecx
    jnz displayNameLoop
    jmp nameDisplayed
    
namePadding:
    cmp ecx, 0
    je nameDisplayed
    mov al, ' '
    call WriteChar
    dec ecx
    jmp namePadding
    
nameDisplayed:
    pop edi
    pop esi
    pop ecx
    
    ; Display score
    mov dl, 22
    call Gotoxy
    mov eax, ebx
    shl eax, 1      ; multiply by 2 for word array
    mov ax, highScoreValues[eax]
    call WriteDec
    
    ; Display level
    mov dl, 28
    call Gotoxy
    mov eax, ebx
    mov al, highScoreLevels[eax]
    call WriteDec
    
    inc ebx
    inc dh
    dec ecx
    jmp displayScoreLoop
    
scoresDisplayed:
    ; Check if no scores exist
    cmp ebx, 0
    jne showBackMsg
    
    mov dl, 0
    mov dh, 10
    call Gotoxy
    mov eax, red+(black*16)
    call SetTextColor
    mov edx, offset noScoresMsg
    call WriteString
    
showBackMsg:
    mov dl, 0
    mov dh, 20
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    mov edx, offset backToMenuMsg
    call WriteString
    
    call ReadChar
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
showHighScores ENDP

; Instructions screen
showInstructions PROC
    call clrscr
    
    mov eax, cyan+(black*16)
    call SetTextColor
    
    mov dl, 0
    mov dh, 2
    call Gotoxy
    mov edx, offset instructMsg1
    call WriteString
    
    mov dl, 0
    mov dh, 3
    call Gotoxy
    mov edx, offset instructMsg2
    call WriteString
    
    mov dl, 0
    mov dh, 4
    call Gotoxy
    mov edx, offset instructMsg1
    call WriteString
    
    mov eax, white+(black*16)
    call SetTextColor
    
    mov dl, 0
    mov dh, 6
    call Gotoxy
    mov edx, offset instructMsg4
    call WriteString
    
    mov dl, 0
    mov dh, 7
    call Gotoxy
    mov edx, offset instructMsg5
    call WriteString
    
    mov dl, 0
    mov dh, 8
    call Gotoxy
    mov edx, offset instructMsg6
    call WriteString
    
    mov dl, 0
    mov dh, 9
    call Gotoxy
    mov edx, offset instructMsg7
    call WriteString
    
    mov dl, 0
    mov dh, 10
    call Gotoxy
    mov edx, offset instructMsg8
    call WriteString
    
    mov dl, 0
    mov dh, 12
    call Gotoxy
    mov edx, offset instructMsg10
    call WriteString
    
    mov dl, 0
    mov dh, 13
    call Gotoxy
    mov edx, offset instructMsg11
    call WriteString
    
    mov dl, 0
    mov dh, 14
    call Gotoxy
    mov edx, offset instructMsg12
    call WriteString
    
    mov dl, 0
    mov dh, 15
    call Gotoxy
    mov edx, offset instructMsg13
    call WriteString
    
    mov dl, 0
    mov dh, 17
    call Gotoxy
    mov eax, green+(black*16)
    call SetTextColor
    mov edx, offset instructMsg15
    call WriteString
    
    mov dl, 0
    mov dh, 18
    call Gotoxy
    mov edx, offset instructMsg16
    call WriteString
    
    mov dl, 0
    mov dh, 19
    call Gotoxy
    mov edx, offset instructMsg17
    call WriteString
    
    mov dl, 0
    mov dh, 21
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset instructMsg19
    call WriteString
    
    call ReadChar
    ret
showInstructions ENDP

; Pause screen
showPauseScreen PROC
    ; Save current cursor position
    push eax
    push edx
    
    ; Display pause message in center
    mov dl, 10
    mov dh, 8
    call Gotoxy
    mov eax, yellow+(red*16)
    call SetTextColor
    mov edx, offset pausedMsg1
    call WriteString
    
    mov dl, 10
    mov dh, 9
    call Gotoxy
    mov edx, offset pausedMsg2
    call WriteString
    
    mov dl, 10
    mov dh, 10
    call Gotoxy
    mov edx, offset pausedMsg1
    call WriteString
    
    mov dl, 10
    mov dh, 12
    call Gotoxy
    mov eax, white+(red*16)
    call SetTextColor
    mov edx, offset pausedMsg4
    call WriteString
    
    ; Restore cursor position
    pop edx
    pop eax
    ret
showPauseScreen ENDP

moveShip PROC
ret
moveShip ENDP

createPlayer PROC
    mov dl, playerY
    mov dh, playerX
    call gotoxy
    mov eax, black+(red*16)
    call SetTextColor
    mov edx, offset player
    call WriteString
ret
createPlayer ENDP

updatePlayer PROC
    mov dl, playerY
    mov dh, playerX
    call Gotoxy
    mov eax, black+(black*16)
    call SetTextColor
    mov edx, offset clp
    call WriteString
ret
updatePlayer ENDP

; Display comprehensive game UI
displayUI PROC
    push eax
    push edx
    
    ; Display player name
    mov dl, 0
    mov dh, 0
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset playerNameDisplay
    call WriteString
    mov edx, offset playerName
    call WriteString
    
    ; Display level
    mov dl, 25
    mov dh, 0
    call Gotoxy
    mov eax, white+(black*16)
    call SetTextColor
    
    mov al, currentLevel
    cmp al, 1
    je showLevel1
    cmp al, 2
    je showLevel2
    mov edx, offset level3Msg
    jmp showLevelMsg
showLevel2:
    mov edx, offset level2Msg
    jmp showLevelMsg
showLevel1:
    mov edx, offset level1Msg
showLevelMsg:
    call WriteString
    
    ; Display score
    mov dl, 55
    mov dh, 0
    call Gotoxy
    mov eax, green+(black*16)
    call SetTextColor
    mov edx, offset scoreMsg
    call WriteString
    mov ax, currentScore
    call WriteDec
    
    ; Display lives
    mov dl, 0
    mov dh, 1
    call Gotoxy
    mov eax, red+(black*16)
    call SetTextColor
    mov edx, offset livesMsg
    call WriteString
    mov al, playerLives
    call WriteDec
    
    ; Display enemies remaining
    mov dl, 25
    mov dh, 1
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset enemyCountMsg
    call WriteString
    
    mov al, enemiesNeeded
    sub al, enemiesKilled
    call WriteDec
    
    pop edx
    pop eax
    ret
displayUI ENDP

; Add score with bonus calculation
addScore PROC
    push eax
    push ebx
    
    ; Base score for enemy kill: 10 points
    mov ax, currentScore
    add ax, 10
    mov currentScore, ax
    
    ; Level multiplier bonus
    mov bl, currentLevel
    cmp bl, 2
    je level2Bonus
    cmp bl, 3
    je level3Bonus
    jmp scoreAdded
    
level2Bonus:
    mov ax, currentScore
    add ax, 5  ; Extra 5 points for level 2
    mov currentScore, ax
    jmp scoreAdded
    
level3Bonus:
    mov ax, currentScore
    add ax, 10  ; Extra 10 points for level 3
    mov currentScore, ax
    
scoreAdded:
    pop ebx
    pop eax
    ret
addScore ENDP

; Add level completion bonus
addLevelBonus PROC
    push eax
    
    mov ax, currentScore
    add ax, 100  ; 100 point bonus for completing level
    mov currentScore, ax
    
    pop eax
    ret
addLevelBonus ENDP

; Check player collision with enemy or enemy bullet
checkPlayerCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Check collision with enemies
    mov ecx, 0
checkEnemyCollisionLoop:
    cmp ecx, MAX_ENEMIES
    jge checkEnemyBulletCollision
    
    mov bl, enemyActive[ecx]
    cmp bl, 0
    je nextEnemyCollision
    
    ; Check if enemy reached player position
    mov al, enemyX[ecx]
    cmp al, playerX
    jne nextEnemyCollision
    
    mov al, enemyY[ecx]
    mov bl, playerY
    dec bl
    cmp al, bl
    jl nextEnemyCollision
    add bl, 3
    cmp al, bl
    jg nextEnemyCollision
    
    ; Collision detected - lose a life
    dec playerLives
    mov enemyActive[ecx], 0
    dec enemyCount
    
    ; Check if game over
    mov al, playerLives
    cmp al, 0
    jle playerDead
    jmp collisionHandled
    
playerDead:
    mov gameOver, 1
    jmp collisionHandled
    
nextEnemyCollision:
    inc ecx
    jmp checkEnemyCollisionLoop
    
checkEnemyBulletCollision:
    ; This is already handled in updateEnemyBullets procedure
    
collisionHandled:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
checkPlayerCollision ENDP

; Create a new bullet at player position
createBullet PROC
    push eax
    push ebx
    push ecx
    
    ; Increment shots fired counter
    inc shotsFired
    
    mov ecx, 0
findSlot:
    cmp ecx, MAX_BULLETS
    jge bulletsFull
    
    mov bl, bulletActive[ecx]
    cmp bl, 0
    je foundSlot
    
    inc ecx
    jmp findSlot
    
foundSlot:
    mov bulletActive[ecx], 1
    mov al, playerX
    dec al
    mov bulletX[ecx], al
    mov al, playerY
    inc al
    mov bulletY[ecx], al
    inc bulletCount
    
bulletsFull:
    pop ecx
    pop ebx
    pop eax
    ret
createBullet ENDP

; Enhanced enemy spawn with better randomization
spawnEnemy PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Check if we can spawn more enemies
    mov al, enemyCount
    cmp al, MAX_ENEMIES
    jge spawnDone
    
    ; Random chance to spawn (makes spawning more varied)
    call Randomize
    mov eax, 100
    call RandomRange
    
    ; Level-based spawn probability
    mov bl, currentLevel
    cmp bl, 1
    je level1SpawnChance
    cmp bl, 2
    je level2SpawnChance
    ; Level 3: 80% chance
    cmp eax, 80
    jg spawnDone
    jmp findEnemySlot
    
level2SpawnChance:
    ; Level 2: 70% chance
    cmp eax, 70
    jg spawnDone
    jmp findEnemySlot
    
level1SpawnChance:
    ; Level 1: 60% chance
    cmp eax, 60
    jg spawnDone
    
findEnemySlot:
    ; Find empty slot
    mov ecx, 0
findEnemySlotLoop:
    cmp ecx, MAX_ENEMIES
    jge spawnDone
    
    mov bl, enemyActive[ecx]
    cmp bl, 0
    je foundEnemySlot
    
    inc ecx
    jmp findEnemySlotLoop
    
foundEnemySlot:
    ; Activate enemy
    mov enemyActive[ecx], 1
    mov enemyX[ecx], 2        ; Start near top
    
    ; Random Y position with better distribution
    call Randomize
    mov eax, 22
    call RandomRange
    add eax, 2
    mov enemyY[ecx], al
    
    ; Set movement pattern based on level with randomization
    mov al, currentLevel
    cmp al, 3
    je setLevel3Pattern
    cmp al, 2
    je setLevel2Pattern
    ; Level 1: Simple downward movement
    mov enemyDirection[ecx], 1
    mov enemyVertDirection[ecx], 1
    mov enemyMovePattern[ecx], 0
    jmp enemyPatternSet
    
setLevel2Pattern:
    ; Level 2: Enhanced side-to-side movement with random direction
    call Randomize
    mov eax, 2
    call RandomRange
    cmp eax, 0
    je setLeftDirection2
    mov enemyDirection[ecx], 1
    jmp level2PatternDone
setLeftDirection2:
    mov enemyDirection[ecx], -1
level2PatternDone:
    mov enemyVertDirection[ecx], 1
    mov enemyMovePattern[ecx], 0
    jmp enemyPatternSet
    
setLevel3Pattern:
    ; Level 3: Random movement patterns with better distribution
    call Randomize
    mov eax, 3
    call RandomRange
    mov enemyMovePattern[ecx], al
    
    ; Random horizontal direction
    call Randomize
    mov eax, 2
    call RandomRange
    cmp eax, 0
    je setLeftDirection3
    mov enemyDirection[ecx], 1
    jmp setVertDirection3
setLeftDirection3:
    mov enemyDirection[ecx], -1
setVertDirection3:
    ; Random vertical speed
    call Randomize
    mov eax, 3
    call RandomRange
    cmp eax, 0
    je normalVert
    mov enemyVertDirection[ecx], 2
    jmp enemyPatternSet
normalVert:
    mov enemyVertDirection[ecx], 1
    
enemyPatternSet:
    inc enemyCount
    
spawnDone:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
spawnEnemy ENDP

; Update all enemies with advanced movement patterns
updateEnemies PROC
    push eax
    push ebx
    push ecx
    push edx
    
    mov ecx, 0
updateEnemyLoop:
    cmp ecx, MAX_ENEMIES
    jge enemyUpdateDone
    
    mov bl, enemyActive[ecx]
    cmp bl, 0
    je nextEnemy
    
    ; Clear old position
    mov dl, enemyY[ecx]
    mov dh, enemyX[ecx]
    call Gotoxy
    mov eax, black+(black*16)
    call SetTextColor
    mov edx, offset clear
    call WriteString
    
    ; Move enemy based on level and pattern
    mov al, currentLevel
    cmp al, 1
    je level1Movement
    cmp al, 2
    je level2Movement
    jmp level3Movement
    
level1Movement:
    ; Level 1: Simple downward movement
    mov al, enemyMoveCounter
    and al, 9
    cmp al, 0
    jne drawEnemy
    mov al, enemyX[ecx]
    inc al
    mov enemyX[ecx], al
    jmp drawEnemy
    
level2Movement:
    ; Level 2: Enhanced side-to-side movement
    mov al, enemyMoveCounter
    and al, 7
    cmp al, 0
    jne level2SideMovement
    mov al, enemyX[ecx]
    inc al
    mov enemyX[ecx], al
    
level2SideMovement:
    ; More frequent side movement
    mov al, enemyMoveCounter
    and al, 5
    cmp al, 0
    jne drawEnemy
    
    mov al, enemyY[ecx]
    mov bl, enemyDirection[ecx]
    add al, bl
    
    cmp al, 1
    jle reverseDirection
    cmp al, 25
    jge reverseDirection
    
    mov enemyY[ecx], al
    jmp drawEnemy
    
reverseDirection:
    mov bl, enemyDirection[ecx]
    neg bl
    mov enemyDirection[ecx], bl
    jmp drawEnemy
    
level3Movement:
    ; Level 3: Advanced movement patterns (same as original)
    mov bl, enemyMovePattern[ecx]
    cmp bl, 0
    je pattern0Movement
    cmp bl, 1
    je pattern1Movement
    jmp pattern2Movement
    
pattern0Movement:
    mov al, enemyMoveCounter
    and al, 5
    cmp al, 0
    jne pattern0Side
    mov al, enemyX[ecx]
    mov bl, enemyVertDirection[ecx]
    add al, bl
    mov enemyX[ecx], al
    
pattern0Side:
    mov al, enemyMoveCounter
    and al, 5
    cmp al, 0
    jne drawEnemy
    jmp doSideMovement
    
pattern1Movement:
    mov al, enemyMoveCounter
    and al, 5
    cmp al, 0
    jne drawEnemy
    
    mov al, enemyX[ecx]
    inc al
    mov enemyX[ecx], al
    
    mov al, enemyY[ecx]
    mov bl, enemyDirection[ecx]
    add al, bl
    
    cmp al, 1
    jle reverseDiagonal
    cmp al, 25
    jge reverseDiagonal
    
    mov enemyY[ecx], al
    jmp drawEnemy
    
reverseDiagonal:
    mov bl, enemyDirection[ecx]
    neg bl
    mov enemyDirection[ecx], bl
    jmp drawEnemy
    
pattern2Movement:
    mov al, enemyMoveCounter
    and al, 3
    cmp al, 0
    jne drawEnemy
    
    push ecx
    mov eax, 4
    call RandomRange
    pop ecx
    
    cmp eax, 0
    je erraticDown
    cmp eax, 1
    je erraticLeft
    cmp eax, 2
    je erraticRight
    jmp drawEnemy
    
erraticDown:
    mov al, enemyX[ecx]
    add al, enemyVertDirection[ecx]
    mov enemyX[ecx], al
    jmp drawEnemy
    
erraticLeft:
    mov al, enemyY[ecx]
    dec al
    cmp al, 1
    jl drawEnemy
    mov enemyY[ecx], al
    jmp drawEnemy
    
erraticRight:
    mov al, enemyY[ecx]
    inc al
    cmp al, 25
    jg drawEnemy
    mov enemyY[ecx], al
    jmp drawEnemy
    
doSideMovement:
    mov al, enemyY[ecx]
    mov bl, enemyDirection[ecx]
    add al, bl
    
    cmp al, 1
    jle reverseDirection3
    cmp al, 25
    jge reverseDirection3
    
    mov enemyY[ecx], al
    jmp drawEnemy
    
reverseDirection3:
    mov bl, enemyDirection[ecx]
    neg bl
    mov enemyDirection[ecx], bl
    
drawEnemy:
    ; Check if enemy reached bottom (lose a life)
    mov al, enemyX[ecx]
    cmp al, 21
    jge enemyReachedBottom
    
    ; Draw enemy with level-specific colors
    mov dl, enemyY[ecx]
    mov dh, enemyX[ecx]
    call Gotoxy
    
    mov al, currentLevel
    cmp al, 1
    je level1Color
    cmp al, 2
    je level2Color
    mov eax, red+(black*16)
    jmp drawEnemySprite
level2Color:
    mov eax, magenta+(black*16)
    jmp drawEnemySprite
level1Color:
    mov eax, green+(black*16)
drawEnemySprite:
    call SetTextColor
    mov edx, offset enemy
    call WriteString
    
    jmp nextEnemy
    
enemyReachedBottom:
    ; Enemy reached bottom - lose a life
    dec playerLives
    mov enemyActive[ecx], 0
    dec enemyCount
    
    ; Check if game over
    mov al, playerLives
    cmp al, 0
    jle setGameOver
    jmp nextEnemy
    
setGameOver:
    mov gameOver, 1
    
nextEnemy:
    inc ecx
    jmp updateEnemyLoop
    
enemyUpdateDone:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
updateEnemies ENDP

; Create enemy bullet with level-based frequency
createEnemyBullet PROC
    push eax
    push ebx
    push ecx
    push edx
    
    ; Find active enemy to shoot from
    mov ecx, 0
findShootingEnemy:
    cmp ecx, MAX_ENEMIES
    jge noEnemyToShoot
    
    mov bl, enemyActive[ecx]
    cmp bl, 0
    je nextShootingEnemy
    
    ; Enhanced level-based shooting frequency with randomization
    call Randomize
    mov eax, 100
    call RandomRange
    mov bl, currentLevel
    cmp bl, 1
    je level1Shooting
    cmp bl, 2
    je level2Shooting
    ; Level 3: 25% chance (more frequent)
    cmp eax, 25
    jg nextShootingEnemy
    jmp tryCreateBullet
level2Shooting:
    ; Level 2: 15% chance
    cmp eax, 15
    jg nextShootingEnemy
    jmp tryCreateBullet
level1Shooting:
    ; Level 1: 8% chance (slightly increased)
    cmp eax, 8
    jg nextShootingEnemy
    
tryCreateBullet:
    ; Find bullet slot
    push ecx
    mov ecx, 0
findEnemyBulletSlot:
    cmp ecx, MAX_ENEMY_BULLETS
    jge noSlotAvailable
    
    mov bl, enemyBulletActive[ecx]
    cmp bl, 0
    je foundEnemyBulletSlot
    
    inc ecx
    jmp findEnemyBulletSlot
    
foundEnemyBulletSlot:
    mov enemyBulletActive[ecx], 1
    pop ebx
    
    mov al, enemyX[ebx]
    inc al
    mov enemyBulletX[ecx], al
    mov al, enemyY[ebx]
    mov enemyBulletY[ecx], al
    inc enemyBulletCount
    jmp noEnemyToShoot
    
noSlotAvailable:
    pop ecx
    
nextShootingEnemy:
    inc ecx
    jmp findShootingEnemy
    
noEnemyToShoot:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
createEnemyBullet ENDP

; Update enemy bullets with player collision
updateEnemyBullets PROC
    push eax
    push ebx
    push ecx
    push edx
    
    mov ecx, 0
updateEnemyBulletLoop:
    cmp ecx, MAX_ENEMY_BULLETS
    jge enemyBulletUpdateDone
    
    mov bl, enemyBulletActive[ecx]
    cmp bl, 0
    je nextEnemyBullet
    
    ; Clear old position
    mov dl, enemyBulletY[ecx]
    mov dh, enemyBulletX[ecx]
    call Gotoxy
    mov eax, black+(black*16)
    call SetTextColor
    mov edx, offset clear
    call WriteString
    
    ; Move bullet down (faster in level 3)
    mov al, enemyBulletX[ecx]
    mov bl, currentLevel
    cmp bl, 3
    je fastBullet
    inc al                   ; Normal speed
    jmp setBulletPos
fastBullet:
    add al, 2                ; Level 3: bullets move 2 positions per frame
setBulletPos:
    mov enemyBulletX[ecx], al
    
    ; Check if bullet is off screen
    cmp al, 22
    jge deactivateEnemyBullet
    
    ; Check collision with player (enhanced detection)
    mov bl, playerX
    cmp al, bl
    jne drawEnemyBullet
    mov bl, playerY
    dec bl
    cmp bl, enemyBulletY[ecx]
    jg drawEnemyBullet
    add bl, 3                ; Check 3-position player width
    cmp bl, enemyBulletY[ecx]
    jl drawEnemyBullet
    
    ; Player hit by enemy bullet - lose a life
    dec playerLives
    mov enemyBulletActive[ecx], 0
    dec enemyBulletCount
    
    ; Check if game over
    mov al, playerLives
    cmp al, 0
    jle playerKilled
    jmp nextEnemyBullet
    
playerKilled:
    mov gameOver, 1
    jmp nextEnemyBullet
    
drawEnemyBullet:
    ; Draw bullet
    mov dl, enemyBulletY[ecx]
    mov dh, enemyBulletX[ecx]
    call Gotoxy
    mov eax, red+(black*16)
    call SetTextColor
    mov edx, offset bullet
    call WriteString
    jmp nextEnemyBullet
    
deactivateEnemyBullet:
    mov enemyBulletActive[ecx], 0
    dec enemyBulletCount
    
nextEnemyBullet:
    inc ecx
    jmp updateEnemyBulletLoop
    
enemyBulletUpdateDone:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
updateEnemyBullets ENDP

; Update player bullets and check collisions
updateBullets PROC
    push eax
    push ebx
    push ecx
    push edx
    
    mov ecx, 0
updateLoop:
    cmp ecx, MAX_BULLETS
    jge updateDone
    
    mov bl, bulletActive[ecx]
    cmp bl, 0
    je nextBullet
    
    ; Clear old position
    mov dl, bulletY[ecx]
    mov dh, bulletX[ecx]
    call Gotoxy
    mov eax, black+(black*16)
    call SetTextColor
    mov edx, offset clear
    call WriteString
    
    ; Move bullet up
    mov al, bulletX[ecx]
    dec al
    mov bulletX[ecx], al
    
    ; Check if bullet is off screen
    cmp al, 1
    jle deactivateBullet
    
    ; Check collision with enemies
    push ecx
    call checkBulletEnemyCollision
    pop ecx
    
    ; If bullet still active, draw it
    mov bl, bulletActive[ecx]
    cmp bl, 0
    je nextBullet
    
    mov dl, bulletY[ecx]
    mov dh, bulletX[ecx]
    call Gotoxy
    mov eax, yellow+(black*16)
    call SetTextColor
    mov edx, offset bullet
    call WriteString
    jmp nextBullet
    
deactivateBullet:
    mov bulletActive[ecx], 0
    dec bulletCount
    
nextBullet:
    inc ecx
    jmp updateLoop
    
updateDone:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
updateBullets ENDP

; Check bullet collision with enemies
checkBulletEnemyCollision PROC
    push eax
    push ebx
    push edx
    push esi
    push edi
    
    mov esi, ecx
    mov edi, 0
    
checkEnemyLoop:
    cmp edi, MAX_ENEMIES
    jge collisionCheckDone
    
    mov bl, enemyActive[edi]
    cmp bl, 0
    je nextEnemyCheck
    
    ; Check if positions match
    mov al, bulletX[esi]
    cmp al, enemyX[edi]
    jne nextEnemyCheck
    
    mov al, bulletY[esi]
    cmp al, enemyY[edi]
    jne nextEnemyCheck
    
    ; Collision detected!
    call playExplosionSound
    mov bulletActive[esi], 0
    mov enemyActive[edi], 0
    dec bulletCount
    dec enemyCount
    inc enemiesKilled
    
    ; Add score for enemy kill
    call addScore
    
    ; Clear enemy from screen
    mov dl, enemyY[edi]
    mov dh, enemyX[edi]
    call Gotoxy
    mov eax, black+(black*16)
    call SetTextColor
    mov edx, offset clear
    call WriteString
    
    ; Check win condition
    mov al, enemiesKilled
    cmp al, enemiesNeeded
    jge levelCompleteReached
    jmp collisionCheckDone
    
levelCompleteReached:
    call addLevelBonus
    mov levelCompleteFlag, 1
    jmp collisionCheckDone
    
nextEnemyCheck:
    inc edi
    jmp checkEnemyLoop
    
collisionCheckDone:
    pop edi
    pop esi
    pop edx
    pop ebx
    pop eax
    ret
checkBulletEnemyCollision ENDP

;----------------------------------------------------------
; Initialize next level
initializeNextLevel PROC
    push eax
    
    inc currentLevel
    mov enemiesKilled, 0
    mov levelCompleteFlag, 0
    
    ; Set enemies needed based on level
    mov al, currentLevel
    cmp al, 2
    je setLevel2
    cmp al, 3
    je setLevel3
    jmp skipLevelSetup
    
setLevel2:
    mov enemiesNeeded, 10
    jmp skipLevelSetup
    
setLevel3:
    mov enemiesNeeded, 15
    
skipLevelSetup:
    ; Clear all active objects
    mov ecx, 0
clearLoop:
    cmp ecx, MAX_ENEMIES
    jge clearDone
    mov enemyActive[ecx], 0
    inc ecx
    jmp clearLoop
clearDone:

    mov ecx, 0
clearBulletLoop:
    cmp ecx, MAX_ENEMY_BULLETS
    jge clearBulletDone
    mov enemyBulletActive[ecx], 0
    inc ecx
    jmp clearBulletLoop
clearBulletDone:

    mov enemyCount, 0
    mov enemyBulletCount, 0
    mov enemySpawnCounter, 0
    mov enemyMoveCounter, 0
    
    ; Reset player position
    mov playerX, 18
    mov playerY, 10
    
    call clrscr
    call displayUI
    call createPlayer
    
    pop eax
    ret
initializeNextLevel ENDP

;-------------------------------------------------------
; Initialize game state
initializeGame PROC
    push eax
    push ecx
    
    ; Reset all game variables
    mov currentLevel, 1
    mov enemiesKilled, 0
    mov enemiesNeeded, 5
    mov gameWon, 0
    mov gameOver, 0
    mov levelCompleteFlag, 0
    mov gamePaused, 0
    mov currentScore, 0
    mov playerLives, 3
    mov playerX, 18
    mov playerY, 10
    mov shotsFired, 0
    mov gameCompleted, 0
    
    ; Clear all arrays
    mov ecx, 0
clearAllArrays:
    cmp ecx, MAX_BULLETS
    jge arraysClearedBullets
    mov bulletActive[ecx], 0
    inc ecx
    jmp clearAllArrays
arraysClearedBullets:
    
    mov ecx, 0
clearAllEnemies:
    cmp ecx, MAX_ENEMIES
    jge arraysClearedEnemies
    mov enemyActive[ecx], 0
    inc ecx
    jmp clearAllEnemies
arraysClearedEnemies:
    
    mov ecx, 0
clearAllEnemyBullets:
    cmp ecx, MAX_ENEMY_BULLETS
    jge arraysClearedEnemyBullets
    mov enemyBulletActive[ecx], 0
    inc ecx
    jmp clearAllEnemyBullets
arraysClearedEnemyBullets:
    
    mov bulletCount, 0
    mov enemyCount, 0
    mov enemyBulletCount, 0
    mov enemySpawnCounter, 0
    mov enemyMoveCounter, 0
    mov enemyShootCounter, 0
    
    mov gameStarted, 1
    
    pop ecx
    pop eax
    ret
initializeGame ENDP

playBulletSound PROC
    push SND_ASYNC or SND_FILENAME
    push 0
    push OFFSET bulletSoundFile
    call PlaySoundA
    ret
playBulletSound ENDP

playExplosionSound PROC
    push SND_ASYNC or SND_FILENAME
    push 0
    push OFFSET explosionSoundFile
    call PlaySoundA
    ret
playExplosionSound ENDP


main PROC
    call Randomize
    call loadHighScores    ; Load high scores at startup
    
    ; Show welcome screen and get player name
    call showWelcomeScreen
    
mainMenuLoop:
    call showMainMenu
    call ReadChar
    
    cmp al, '1'
    je startGame
    cmp al, '2'
    je showInstructionsMenu
    cmp al, '3'
    je showHighScoresMenu
    cmp al, '4'
    je exitProgram
    jmp mainMenuLoop
    
showInstructionsMenu:
    call showInstructions
    jmp mainMenuLoop

showHighScoresMenu:
    call showHighScores
    jmp mainMenuLoop
    
startGame:
    call initializeGame
    call clrscr
    call displayUI
    call createPlayer
     
gameloop:
    ; Check if game is paused
    mov al, gamePaused
    cmp al, 1
    je pausedLoop
    
    ; Check game state
    mov al, levelCompleteFlag
    cmp al, 1
    je checkLevelProgression
    
    mov al, gameOver
    cmp al, 1
    je showGameOverMessage
    
    jmp continueGame
    
pausedLoop:
    call showPauseScreen
    call ReadKey
    jz pausedLoop
    
    cmp al, 'p'
    je resumeGame
    cmp al, 'P'
    je resumeGame
    jmp pausedLoop
    
resumeGame:
    mov gamePaused, 0
    call clrscr
    call displayUI
    call createPlayer
    jmp gameloop
    
checkLevelProgression:
    mov al, currentLevel
    cmp al, 3
    jge showWinMessage      ; Completed all 3 levels
    
    ; Show level complete message
    call clrscr
    mov dl, 5
    mov dh, 8
    call Gotoxy
    mov eax, cyan+(black*16)
    call SetTextColor
    mov edx, offset levelCompleteMsg
    call WriteString
    
    ; Wait for space key
waitForSpace:
    call ReadKey
    cmp al, ' '
    jne waitForSpace
    
    call initializeNextLevel
    jmp gameloop
    
continueGame:
    ; Update game objects
    call updateBullets
    call updateEnemyBullets
    call updateEnemies
    call checkPlayerCollision
    call displayUI
    
    ; Enemy spawning (level-based frequency)
    inc enemySpawnCounter
    mov al, currentLevel
    cmp al, 1
    je level1Spawn
    cmp al, 2
    je level2Spawn
    
    ; Level 3: Spawn every 25 frames (very frequent)
    mov al, enemySpawnCounter
    cmp al, 25
    jl skipSpawn
    jmp doSpawn
    
level2Spawn:
    ; Level 2: Spawn every 35 frames (increased frequency)
    mov al, enemySpawnCounter
    cmp al, 35
    jl skipSpawn
    jmp doSpawn
    
level1Spawn:
    ; Level 1: Spawn every 50 frames (reduced for better gameplay)
    mov al, enemySpawnCounter
    cmp al, 50
    jl skipSpawn
    
doSpawn:
    mov enemySpawnCounter, 0
    call spawnEnemy
    
skipSpawn:
    ; Enemy movement counter
    inc enemyMoveCounter
    
    ; Enemy shooting (level-based frequency)
    inc enemyShootCounter
    mov al, currentLevel
    cmp al, 1
    je level1Shoot
    cmp al, 2
    je level2Shoot
    
    ; Level 3: Try to shoot every 12 frames (very frequent)
    mov al, enemyShootCounter
    cmp al, 12
    jl skipEnemyShoot
    jmp doEnemyShoot
    
level2Shoot:
    ; Level 2: Try to shoot every 18 frames
    mov al, enemyShootCounter
    cmp al, 18
    jl skipEnemyShoot
    jmp doEnemyShoot
    
level1Shoot:
    ; Level 1: Try to shoot every 25 frames
    mov al, enemyShootCounter
    cmp al, 25
    jl skipEnemyShoot
    
doEnemyShoot:
    mov enemyShootCounter, 0
    call createEnemyBullet
    
skipEnemyShoot:
    ; Game speed based on level
    mov al, currentLevel
    cmp al, 1
    je level1Speed
    cmp al, 2
    je level2Speed
    mov eax, 35              ; Level 3: fast (35ms delay)
    jmp setDelay
level2Speed:
    mov eax, 45              ; Level 2: medium (45ms delay)
    jmp setDelay
level1Speed:
    mov eax, 55              ; Level 1: slower for better gameplay (55ms delay)
setDelay:
    call Delay
    
    ; Check for input
    call ReadKey
    jz gameloop

     cmp al, 1Bh        ; ESC key
    je exitGame

    cmp al, ' '        ; Space bar
    je shoot

    cmp ah, 4Bh        ; Left arrow scan code
    je goleft
    cmp ah, 4Dh        ; Right arrow scan code
    je goright
    
    cmp al,'d'
    je goright
    cmp al, 'D'
    je goright
    cmp al, 'a'
    je goleft
    cmp al, 'A'
    je goleft
    cmp al, 'w'
    je shoot
    cmp al, 'W'
    je shoot
    cmp al, 'p'
    je pauseGame
    cmp al, 'P'
    je pauseGame
    cmp al, 'q'
    je exitGame
    cmp al, 'Q'
    je exitGame
    jmp gameloop
    
goright:
    ; Check boundary
    mov al, playerY
    cmp al, 25
    jge gameloop
    call updatePlayer
    inc PlayerY
    call createPlayer
    jmp gameloop
    
goleft:
    ; Check boundary
    mov al, playerY
    cmp al, 1
    jle gameloop
    call updatePlayer
    dec PlayerY
    call createPlayer
    jmp gameloop
    
shoot:
    call playBulletSound 
    call createBullet
    jmp gameloop

pauseGame:
    mov gamePaused, 1
    jmp gameloop

showWinMessage:
    mov gameCompleted, 1     ; Mark game as completed
    call showEndScreen
    jmp mainMenuLoop

showGameOverMessage:
    call showEndScreen
    jmp mainMenuLoop
    
exitGame:
    jmp mainMenuLoop

exitProgram:
    call clrscr
    INVOKE ExitProcess, 0
main ENDP
END main