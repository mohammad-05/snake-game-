

.stack 100h
.data
str db "SCORE:", '$'

snaker db 100 dup(0)
snakec db  100 dup(0)
length db 2           
direction db 1 
tailr db 0
tailc  db 0
oldc db 0
oldr db 0 
eat db 0 
foodx db  9 , 22 
foody db 7 , 77
score db 0 
over db "game over" , '$'

.code

mov ax, @data
mov ds, ax       


mov dx, offset str
mov ah, 9
int 21h


done:

left_corner :
inc dh      
mov dl, 0     
mov ah, 02h
int 10h 

mov al , 218
mov ah , 0eh
int 10h

             

mov cx , 23
l1:
inc dh      
mov dl, 0     
mov ah, 02h
int 10h 

mov al , '|'
mov ah , 0eh
int 10h
loop l1
inc dl      
mov dl,0     
mov ah, 02h
int 10h 

mov al ,192 
mov ah , 0eh
int 10h

mov cx , 78   
l2:
mov dl , 1
mov dh , 23
mov al , '-'
mov ah , 0eh
int 10h
loop l2

mov al , 217 
mov ah , 0eh 
int 10h

mov dh , 1
mov dl , 1
mov ah , 02h
int 10h  

mov cx , 78
l3:
mov al , '-'
mov ah , 0eh 
int 10h 
dec dh
loop l3      

mov al , 191 
mov ah , 0eh 
int 10h
       
mov dl , 79
mov dh , 2 
mov cx , 22
l4:              
mov ah, 02h
int 10h    
mov al , '|'
mov ah , 0eh
int 10h
inc dh
loop l4
             

restart:
mov length , 2
mov score , 0 
mov eat, 0


mov dh, 0      
mov dl, 14      
mov cx, 9       
mov ah, 2      
clear_over:
int 10h         
mov al, ' '     
mov ah, 0eh
int 10h
inc dl
loop clear_over



mov dh , 12 
mov dl , 40 
mov ah , 2
int 10h
mov al , '@'
mov ah , 0eh
int 10h
              
              
mov dh , 12 
mov dl , 39 
mov ah , 2
int 10h
mov al , 'O'
mov ah , 0eh
int 10h


mov snaker[0] , 12 
mov snakec[0] , 40


mov snaker[1] , 12
mov snakec[1] , 39 

game:

mov ah,1
int 16h            
jz moving_prep


mov ah,0
int 16h            
cmp al,'s'
je right      
cmp al,'a'
je left       
jmp moving_prep

right:
inc direction
cmp direction,4
jne no_change_r
mov direction,0
no_change_r:
jmp moving_prep

left:
dec direction
cmp direction,-1
jne no_change_l
mov direction,3
no_change_l:
jmp moving_prep


moving_prep:
mov al,snaker[0]
mov oldr,al
mov al,snakec[0]
mov oldc,al

mov bh,0
mov bl,length
dec bl
mov cx,bx
mov si,bx

mov al,snaker[bx]
mov tailr,al
mov al,snakec[bx]
mov tailc,al


moving:
mov al,snakec[si-1]
mov snakec[si],al
mov al,snaker[si-1]
mov snaker[si],al
dec si
cmp si , 0
jne moving 


cmp direction,1
je move_right
cmp direction,0
je move_up
cmp direction,2
je move_down
cmp direction,3
je move_left

move_right:
inc snakec[0]
jmp check_bcoli
move_up:
dec snaker[0]
jmp check_bcoli
move_left:
dec snakec[0]
jmp check_bcoli
move_down:
inc snaker[0]
jmp check_bcoli

check_bcoli:
    
mov al, snaker[0]
cmp al, 0
je game_over
cmp al, 24
je game_over
    
mov al, snakec[0]
cmp al, 0
je game_over
cmp al, 79
je game_over
jmp body_coliprep

body_coliprep:
mov bh, 0
mov bl, length
dec bl
mov cx, bx
mov si, 1

body_col:
mov al, snaker[0]     
cmp al, snaker[si]
jne next_part
mov al, snakec[0]
cmp al, snakec[si]
jne next_part

   
jmp game_over

next_part:    
inc si
loop body_col

 
mov si, 0
mov cx, 2
mov eat , 0

head_check:
mov al, foodx[si]
cmp al, snaker[0]
jne next_food
mov al, foody[si]
cmp al, snakec[0]
jne next_food
              
mov eat, 1
inc score
inc length
mov dl,7
mov dh,0
mov ah,2
int 10h
mov al, score
add al , 30h
mov ah,0eh
int 10h
jmp draw_prep

next_food:
mov eat , 0 
inc si
loop head_check


draw_prep:
cmp eat , 1 
je tailx  

tail_delete:
mov dl,tailc
mov dh,tailr
mov ah,2
int 10h
mov al,' '
mov ah,0eh
int 10h
       
       
       
tailx:
   
mov dl,snakec[0]
mov dh,snaker[0]
mov ah,2
int 10h
mov al,'@'
mov ah,0eh
int 10h

mov bh,0
mov bl,length
dec bl
mov cx,bx
mov si,1
draw:
mov dl,snakec[si]
mov dh,snaker[si]
mov ah,2
int 10h
mov al,'O'
mov ah,0eh
int 10h
inc si 
loop draw



mov si , 0
mov bh , 0 
mov bl , length  
mov cx , bx 
checks:
push cx 
mov al , snaker[si]
mov ah , snakec[si]
mov cx , 2
mov di , -1
l5:
cmp al , foodx[di] 
jne dont 
cmp ah , foody[di]
jne dont 
inc di
jmp draw_food
dont:
inc di
loop l5
pop cx
inc si

new:
cmp di , 1 
je decc
inc di
jmp draw_food

decc:
dec di 
jmp draw_food
 


draw_food:       
mov dl, foody[di]
mov dh, foodx[di]
mov ah,2
int 10h
mov al,'*'
mov ah,0eh
int 10h    
loop checks

 
jmp game


game_over:
mov dl,14
mov dh,0
mov ah,2
int 10h
mov di, offset over
printg:
mov al,[di]
cmp al, '$'
je after_over

mov ah, 0Eh
int 10h

inc di
jmp printg






after_over:
mov bh,0
mov bl,length
mov cx,bx
mov si,0
clear:
mov dl,snakec[si]
mov dh,snaker[si]
mov ah,2
int 10h
mov al,' '
mov ah,0eh
int 10h
inc si         
loop clear


mov si , 0
mov cx , 1
food_delete:
mov dl,foody[si]
mov dh,foodx[si]
mov ah,2
int 10h
mov al,' '
mov ah,0eh
int 10h
inc si         
loop clear


pause:
mov ah, 0
int 16h
cmp al, 'r'
je restart
jmp pause
